#include "amiga_emulator.h"
#include <godot_cpp/variant/utility_functions.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/classes/file_access.hpp>
#include <godot_cpp/classes/input.hpp>
#include <godot_cpp/classes/input_event.hpp>
#include <godot_cpp/classes/input_event_key.hpp>
#include <godot_cpp/classes/input_event_mouse_motion.hpp>
#include <godot_cpp/classes/project_settings.hpp>
#include <godot_cpp/classes/viewport.hpp>
#include <godot_cpp/classes/os.hpp>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#define DYLIB_HANDLE void*
#define DYLIB_OPEN(path) ((void*)LoadLibraryA(path))
#define DYLIB_SYM(handle, name) ((void*)GetProcAddress((HMODULE)(handle), name))
#define DYLIB_CLOSE(handle) FreeLibrary((HMODULE)(handle))
#define DYLIB_ERROR() ("Win32 Error " + String::num_int64(GetLastError()))
#else
#include <dlfcn.h>
#define DYLIB_HANDLE void*
#define DYLIB_OPEN(path) dlopen(path, RTLD_NOW)
#define DYLIB_SYM(handle, name) dlsym(handle, name)
#define DYLIB_CLOSE(handle) dlclose(handle)
#define DYLIB_ERROR() String(dlerror())
#endif
#include <cstring>
#include <cstdarg>
#include <cstdio>
#include <map>
#include <string>
#include <vector>
#include <godot_cpp/classes/input_event_joypad_button.hpp>
#include <godot_cpp/classes/input_event_joypad_motion.hpp>

// ---------------------------------------------------------------------------
// libretro-Konstanten (entsprechen libretro.h)
// ---------------------------------------------------------------------------
#define RETRO_ENVIRONMENT_GET_CAN_DUPE                    3
#define RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY            9
#define RETRO_ENVIRONMENT_SET_PIXEL_FORMAT               10
#define RETRO_ENVIRONMENT_SET_KEYBOARD_CALLBACK          12
#define RETRO_ENVIRONMENT_SET_DISK_CONTROL_INTERFACE     13
#define RETRO_ENVIRONMENT_GET_VARIABLE                   15
#define RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE            17
#define RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME            18
#define RETRO_ENVIRONMENT_GET_INPUT_DEVICE_CAPABILITIES  24
#define RETRO_ENVIRONMENT_GET_LOG_INTERFACE              27
#define RETRO_ENVIRONMENT_GET_CORE_ASSETS_DIRECTORY      30
#define RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY             31
#define RETRO_ENVIRONMENT_SET_CONTROLLER_INFO            35
#define RETRO_ENVIRONMENT_SET_DISK_CONTROL_EXT_INTERFACE 58

#define RETRO_DEVICE_JOYPAD             1
#define RETRO_DEVICE_MOUSE              2
#define RETRO_DEVICE_KEYBOARD           3

#define RETRO_DEVICE_ID_JOYPAD_B        0
#define RETRO_DEVICE_ID_JOYPAD_UP       4
#define RETRO_DEVICE_ID_JOYPAD_DOWN     5
#define RETRO_DEVICE_ID_JOYPAD_LEFT     6
#define RETRO_DEVICE_ID_JOYPAD_RIGHT    7
#define RETRO_DEVICE_ID_JOYPAD_A        8

#define RETRO_DEVICE_ID_MOUSE_X         0
#define RETRO_DEVICE_ID_MOUSE_Y         1
#define RETRO_DEVICE_ID_MOUSE_LEFT      2
#define RETRO_DEVICE_ID_MOUSE_RIGHT     3

#define RETROKMOD_SHIFT 0x01
#define RETROKMOD_CTRL  0x40
#define RETROKMOD_ALT   0x100

enum retro_log_level { RETRO_LOG_DEBUG = 0, RETRO_LOG_INFO, RETRO_LOG_WARN, RETRO_LOG_ERROR };
struct retro_game_info { const char *path; const void *data; size_t size; const char *meta; };
struct retro_variable { const char *key; const char *value; };

typedef void (*retro_log_printf_t)(enum retro_log_level level, const char *fmt, ...);
struct retro_log_callback { retro_log_printf_t log; };
typedef void (*retro_keyboard_event_t)(bool down, unsigned keycode, uint32_t character, uint16_t key_modifiers);
struct retro_keyboard_callback { retro_keyboard_event_t callback; };

// Disk-Control: die ersten 7 Funktionen sind bei der alten und der EXT-Variante identisch
struct retro_disk_control_callback {
    bool     (*set_eject_state)(bool ejected);
    bool     (*get_eject_state)(void);
    unsigned (*get_image_index)(void);
    bool     (*set_image_index)(unsigned index);
    unsigned (*get_num_images)(void);
    bool     (*replace_image_index)(unsigned index, const struct retro_game_info *info);
    bool     (*add_image_index)(void);
};

// ---------------------------------------------------------------------------
// Globaler Zustand
// ---------------------------------------------------------------------------
static void*        core_handle = nullptr;
static void         (*core_init)(void) = nullptr;
static void         (*core_deinit)(void) = nullptr;
static void         (*core_run)(void) = nullptr;
static void         (*core_reset)(void) = nullptr;
static void         (*core_unload_game)(void) = nullptr;
static void         (*core_set_environment)(bool (*)(unsigned, void*)) = nullptr;
static void         (*core_set_video_refresh)(void (*)(const void*, unsigned, unsigned, size_t)) = nullptr;
static void         (*core_set_audio_sample)(void (*)(int16_t, int16_t)) = nullptr;
static void         (*core_set_audio_sample_batch)(size_t (*)(const int16_t*, size_t)) = nullptr;
static void         (*core_set_input_poll)(void (*)(void)) = nullptr;
static void         (*core_set_input_state)(int16_t (*)(unsigned, unsigned, unsigned, unsigned)) = nullptr;
static bool         (*core_load_game)(const struct retro_game_info*) = nullptr;
static void         (*core_set_controller_port_device)(unsigned port, unsigned device) = nullptr;

static int current_width = 640;
static int current_height = 480;
static std::vector<uint8_t> global_frame_buffer;
static std::vector<int16_t> global_audio_buffer;
#include <mutex>
static std::mutex audio_mutex;
static retro_keyboard_event_t puae_keyboard_callback = nullptr;

static bool retro_key_states[512] = { false };   // interner Zustand (fuer Joystick-Emulation)
static bool kbd_key_states[512] = { false };     // Zustand, der dem Core als Tastatur gemeldet wird
static bool keys_as_keyboard = false;            // Pfeile/Ziffernblock zusaetzlich als Tastatur senden
static bool port0_is_joystick = true;            // Port 0: true = Joystick (Spieler 2), false = Maus

static float mouse_dx = 0.0f;
static float mouse_dy = 0.0f;

struct QueuedKey { bool down; unsigned id; uint32_t character; uint16_t mods; };
static std::vector<QueuedKey> key_queue;

static retro_disk_control_callback disk_ctrl = {};
static bool disk_ctrl_valid = false;

static std::string system_dir_c;   // muss waehrend der Laufzeit gueltig bleiben
static bool debug_log = false;
static bool options_dirty = false;

#define DBG(...) do { if (debug_log) godot::UtilityFunctions::print(__VA_ARGS__); } while (0)

// Core-Optionen: Standardwerte, koennen per set_core_option() aus GDScript ueberschrieben werden
static std::map<std::string, std::string>& core_options() {
    static std::map<std::string, std::string> m = {
        {"puae_key_to_joy", "disabled"},
        {"puae_key_map", "raw"},
        {"puae_keyboard_type", "standard"},
        {"puae_function_keys", "amiga"},
        {"puae_overscan", "none"},
        {"puae_video_standard", "640x480"},
        {"puae_horiz_center", "horiz"},
        {"puae_aros_bootstrap", "disabled"},
        {"puae_kickstart", "kick13"},
        {"puae_model", "A500"},
        {"puae_physical_keyboard_pass_through", "enabled"},
        {"puae_keyrah_keypad_mappings", "disabled"},
    };
    return m;
}

// ---------------------------------------------------------------------------
// libretro-Callbacks
// ---------------------------------------------------------------------------
extern "C" {
    void core_log_printf(enum retro_log_level level, const char *fmt, ...) {
        char buffer[1024];
        va_list args; va_start(args, fmt); vsnprintf(buffer, sizeof(buffer), fmt, args); va_end(args);
        godot::String log_msg = godot::String("[PUAE Core] ") + buffer;
        godot::UtilityFunctions::print(log_msg.strip_edges());
    }

    void core_video_refresh(const void *data, unsigned width, unsigned height, size_t pitch) {
        if (!data) return;
        current_width = width; current_height = height;
        global_frame_buffer.resize(width * height * 4);
        uint32_t *dest = (uint32_t*)global_frame_buffer.data();
        const uint16_t *src = (const uint16_t*)data;
        for (unsigned y = 0; y < height; y++) {
            for (unsigned x = 0; x < width; x++) {
                uint16_t pixel = src[y * (pitch / 2) + x];
                uint8_t r = ((pixel >> 11) & 0x1F) << 3;
                uint8_t g = ((pixel >> 5) & 0x3F) << 2;
                uint8_t b = (pixel & 0x1F) << 3;
                dest[y * width + x] = (255u << 24) | (b << 16) | (g << 8) | r;
            }
        }
    }

    void core_audio_sample(int16_t left, int16_t right) {
        std::lock_guard<std::mutex> lock(audio_mutex);
        global_audio_buffer.push_back(left);
        global_audio_buffer.push_back(right);
    }

    size_t core_audio_sample_batch(const int16_t *data, size_t frames) {
        std::lock_guard<std::mutex> lock(audio_mutex);
        const int16_t *ptr = data;
        for (size_t i = 0; i < frames * 2; ++i) {
            global_audio_buffer.push_back(*ptr++);
        }
        return frames;
    }
    void core_input_poll() {}
   
        static bool mouse_enabled = false;
        static bool virtual_mouse_left = false;
        static bool virtual_mouse_right = false;

    int16_t core_input_state(unsigned port, unsigned device, unsigned index, unsigned id) {
        // Tastatur
        if (device == RETRO_DEVICE_KEYBOARD) {
            if (id < 512) return kbd_key_states[id] ? 1 : 0;
            return 0;
        }

        // Maus (Port 0, wenn Port 0 als Maus konfiguriert ist UND mouse_enabled aktiv ist)
        if (device == RETRO_DEVICE_MOUSE && port == 0) {
            if (!mouse_enabled) {
                return 0;
            }
            godot::Input* input_singleton = godot::Input::get_singleton();
            bool is_android = godot::OS::get_singleton() && godot::OS::get_singleton()->has_feature("android");
            switch (id) {
                case RETRO_DEVICE_ID_MOUSE_X: return (int16_t)mouse_dx;
                case RETRO_DEVICE_ID_MOUSE_Y: return (int16_t)mouse_dy;
                case RETRO_DEVICE_ID_MOUSE_LEFT:
                    return (virtual_mouse_left || (!is_android && input_singleton && input_singleton->is_mouse_button_pressed(godot::MOUSE_BUTTON_LEFT))) ? 1 : 0;
                case RETRO_DEVICE_ID_MOUSE_RIGHT:
                    return (virtual_mouse_right || (input_singleton && input_singleton->is_mouse_button_pressed(godot::MOUSE_BUTTON_RIGHT))) ? 1 : 0;
                default: return 0;
            }
        }


        // Joystick-Abfrage für den aktuell gewählten Port (Port 0 oder Port 1)
        unsigned active_joy_port = port0_is_joystick ? 0 : 1;
        if (device == RETRO_DEVICE_JOYPAD && port == active_joy_port) {
            switch (id) {
                case RETRO_DEVICE_ID_JOYPAD_UP:    return (retro_key_states[273] || retro_key_states[264]) ? 1 : 0;
                case RETRO_DEVICE_ID_JOYPAD_DOWN:  return (retro_key_states[274] || retro_key_states[258]) ? 1 : 0;
                case RETRO_DEVICE_ID_JOYPAD_LEFT:  return (retro_key_states[276] || retro_key_states[260]) ? 1 : 0;
                case RETRO_DEVICE_ID_JOYPAD_RIGHT: return (retro_key_states[275] || retro_key_states[262]) ? 1 : 0;
                case RETRO_DEVICE_ID_JOYPAD_B:
                    return (virtual_mouse_left || retro_key_states[32] || retro_key_states[256]) ? 1 : 0;
                case RETRO_DEVICE_ID_JOYPAD_A:
                case 11: // RETRO_DEVICE_ID_JOYPAD_R -> Feuer 2 / Rechtsklick
                    return (virtual_mouse_right || retro_key_states[13] || retro_key_states[261]) ? 1 : 0;
                default: return 0;
            }
        }
        return 0;
    }

    bool core_environment(unsigned cmd, void *data) {
        switch (cmd) {
            case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
            case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY:
            case RETRO_ENVIRONMENT_GET_CORE_ASSETS_DIRECTORY: {
                if (!data) return false;
                *(const char**)data = system_dir_c.c_str();
                return true;
            }
            case RETRO_ENVIRONMENT_GET_CAN_DUPE: {
                if (!data) return false;
                *(bool*)data = true;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
                return true;
            case RETRO_ENVIRONMENT_GET_LOG_INTERFACE: {
                if (!data) return false;
                ((struct retro_log_callback*)data)->log = core_log_printf;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_KEYBOARD_CALLBACK: {
                if (data) puae_keyboard_callback = ((const struct retro_keyboard_callback*)data)->callback;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_DISK_CONTROL_INTERFACE:
            case RETRO_ENVIRONMENT_SET_DISK_CONTROL_EXT_INTERFACE: {
                if (!data) return false;
                memcpy(&disk_ctrl, data, sizeof(retro_disk_control_callback));
                disk_ctrl_valid = true;
                return true;
            }
            case RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME:
                return true;
            case RETRO_ENVIRONMENT_GET_INPUT_DEVICE_CAPABILITIES: {
                if (!data) return false;
                *(uint64_t*)data = (1ULL << RETRO_DEVICE_JOYPAD) | (1ULL << RETRO_DEVICE_MOUSE) | (1ULL << RETRO_DEVICE_KEYBOARD);
                return true;
            }
            case RETRO_ENVIRONMENT_SET_CONTROLLER_INFO:
                return true; // nichts in data schreiben!
            case RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE: {
                if (!data) return false;
                *(bool*)data = options_dirty;
                options_dirty = false;
                return true;
            }
            case RETRO_ENVIRONMENT_GET_VARIABLE: {
                struct retro_variable *var = (struct retro_variable*)data;
                if (!var || !var->key) return false;
                auto &opts = core_options();
                auto it = opts.find(var->key);
                if (it == opts.end()) {
                    DBG(godot::String("[AmigaEmulator] Core fragt unbekannte Option: ") + godot::String(var->key));
                    return false;
                }
                var->value = it->second.c_str();
                return true;
            }
        }
        return false;
    }
} // Ende extern "C"

namespace godot {

// Godot-Key -> RETROK_* (entspricht SDL1-artigen Werten)
static unsigned godot_key_to_retro(godot::Key gkey) {
    uint32_t raw = (uint32_t)gkey;
    if (raw >= (uint32_t)godot::KEY_A && raw <= (uint32_t)godot::KEY_Z) return raw + 32; // a-z
    if (raw >= (uint32_t)godot::KEY_0 && raw <= (uint32_t)godot::KEY_9) return raw;      // 0-9
    switch (raw) {
        case godot::KEY_KP_0:      return 256;
        case godot::KEY_KP_1:      return 257;
        case godot::KEY_KP_2:      return 258;
        case godot::KEY_KP_3:      return 259;
        case godot::KEY_KP_4:      return 260;
        case godot::KEY_KP_5:      return 261;
        case godot::KEY_KP_6:      return 262;
        case godot::KEY_KP_7:      return 263;
        case godot::KEY_KP_8:      return 264;
        case godot::KEY_KP_9:      return 265;
        case godot::KEY_SPACE:     return 32;
        case godot::KEY_ENTER:     return 13;
        case godot::KEY_KP_ENTER:  return 271;
        case godot::KEY_KP_ADD:      return 270;
        case godot::KEY_KP_SUBTRACT: return 269;
        case godot::KEY_KP_MULTIPLY: return 268;
        case godot::KEY_KP_DIVIDE:   return 267;
        case godot::KEY_PLUS:        return 43;

        // Satzzeichen / Sondertasten (RETROK_*)
        case godot::KEY_APOSTROPHE:  return 39;
        case godot::KEY_BRACKETLEFT: return 91;
        case godot::KEY_BACKSLASH:   return 92;
        case godot::KEY_BRACKETRIGHT:return 93;
        case godot::KEY_QUOTELEFT:   return 96;
        case godot::KEY_LESS:        return 60;
        case godot::KEY_ASTERISK:    return 42;
        case godot::KEY_CAPSLOCK:    return 301;
        case godot::KEY_NUMLOCK:     return 300;
        case godot::KEY_SCROLLLOCK:  return 302;
        case godot::KEY_PAUSE:       return 19;
        case godot::KEY_META:        return 311;   // Windows-/Super-Taste = linke Amiga-Taste
        case godot::KEY_MENU:        return 312;   // Menue-Taste = rechte Amiga-Taste
        case godot::KEY_HELP:        return 315;   // Help-Taste des Amiga
        case godot::KEY_PRINT:       return 316;   // Druck-Taste -> Help-Ersatz

        // Deutsche Tasten auf die gleiche Position der US-Belegung (die der Amiga erwartet)
        case 196:        return 39;    // ae -> '
        case 214:        return 59;    // oe -> ;
        case 220:        return 91;    // ue -> [
        case 223:        return 45;    // sz -> -
        case godot::KEY_ASCIICIRCUM: return 96;    // ^  -> `
        case godot::KEY_NUMBERSIGN:  return 92;    // #  -> \
        case godot::KEY_KP_PERIOD: return 266;
        case godot::KEY_BACKSPACE: return 8;
        case godot::KEY_TAB:       return 9;
        case godot::KEY_ESCAPE:    return 27;
        case godot::KEY_DELETE:    return 127;
        case godot::KEY_COMMA:     return 44;
        case godot::KEY_MINUS:     return 45;
        case godot::KEY_PERIOD:    return 46;
        case godot::KEY_SLASH:     return 47;
        case godot::KEY_SEMICOLON: return 59;
        case godot::KEY_EQUAL:     return 61;
        case godot::KEY_UP:        return 273;
        case godot::KEY_DOWN:      return 274;
        case godot::KEY_RIGHT:     return 275;
        case godot::KEY_LEFT:      return 276;
        case godot::KEY_INSERT:    return 277;
        case godot::KEY_HOME:      return 278;
        case godot::KEY_END:       return 279;
        case godot::KEY_PAGEUP:    return 280;
        case godot::KEY_PAGEDOWN:  return 281;
        case godot::KEY_F1:        return 282;
        case godot::KEY_F2:        return 283;
        case godot::KEY_F3:        return 284;
        case godot::KEY_F4:        return 285;
        case godot::KEY_F5:        return 286;
        case godot::KEY_F6:        return 287;
        case godot::KEY_F7:        return 288;
        case godot::KEY_F8:        return 289;
        case godot::KEY_F9:        return 290;
        case godot::KEY_F10:       return 291;
        case godot::KEY_SHIFT:     return 304;
        case godot::KEY_CTRL:      return 306;
        case godot::KEY_ALT:       return 308;
        default:
            // Auffangnetz: jedes druckbare ASCII-Zeichen (32-126) wird als RETROK-Zeichen durchgereicht
            if (raw >= 32 && raw < 127) return raw;
            return 0;
    }
}

void AmigaEmulator::_bind_methods() {
    // Konfiguration
    ClassDB::bind_method(D_METHOD("set_core_path", "path"), &AmigaEmulator::set_core_path);
    ClassDB::bind_method(D_METHOD("set_system_dir", "dir"), &AmigaEmulator::set_system_dir);
    ClassDB::bind_method(D_METHOD("set_core_option", "key", "value"), &AmigaEmulator::set_core_option);
    ClassDB::bind_method(D_METHOD("set_debug", "enabled"), &AmigaEmulator::set_debug);

    // Start / Stop
    ClassDB::bind_method(D_METHOD("start_emulator", "disk_path"), &AmigaEmulator::start_emulator, DEFVAL(String()));
    ClassDB::bind_method(D_METHOD("stop_emulator"), &AmigaEmulator::stop_emulator);
    ClassDB::bind_method(D_METHOD("reset_emulator"), &AmigaEmulator::reset_emulator);
    ClassDB::bind_method(D_METHOD("is_emulator_running"), &AmigaEmulator::is_emulator_running);

    // Disketten
    ClassDB::bind_method(D_METHOD("insert_disk", "drive_index", "path"), &AmigaEmulator::insert_disk);
    ClassDB::bind_method(D_METHOD("eject_disk", "drive_index"), &AmigaEmulator::eject_disk);

    // Eingabe
    ClassDB::bind_method(D_METHOD("parse_input", "event"), &AmigaEmulator::parse_input);
    ClassDB::bind_method(D_METHOD("set_port0_joystick", "joystick"), &AmigaEmulator::set_port0_joystick);
    ClassDB::bind_method(D_METHOD("is_port0_joystick"), &AmigaEmulator::is_port0_joystick);
    ClassDB::bind_method(D_METHOD("set_keys_as_keyboard", "enabled"), &AmigaEmulator::set_keys_as_keyboard);
    ClassDB::bind_method(D_METHOD("set_mouse_enabled", "enabled"), &AmigaEmulator::set_mouse_enabled);
    
    // Save / Load
    ClassDB::bind_method(D_METHOD("save_state"), &AmigaEmulator::save_state);
    ClassDB::bind_method(D_METHOD("load_state", "state_data"), &AmigaEmulator::load_state);

    // Frame
    ClassDB::bind_method(D_METHOD("update_emulator"), &AmigaEmulator::update_emulator);
    ClassDB::bind_method(D_METHOD("step_emulator", "delta"), &AmigaEmulator::step_emulator);
    ClassDB::bind_method(D_METHOD("get_frame_buffer"), &AmigaEmulator::get_frame_buffer);
    ClassDB::bind_method(D_METHOD("get_emulator_width"), &AmigaEmulator::get_emulator_width);
    ClassDB::bind_method(D_METHOD("get_emulator_height"), &AmigaEmulator::get_emulator_height);

    // Audio
    ClassDB::bind_method(D_METHOD("get_audio_buffer"), &AmigaEmulator::get_audio_buffer);
    ClassDB::bind_method(D_METHOD("set_target_fps", "fps"), &AmigaEmulator::set_target_fps);
    ClassDB::bind_method(D_METHOD("pop_audio_frames", "max_frames"), &AmigaEmulator::pop_audio_frames);
}

AmigaEmulator::AmigaEmulator() { is_running = false; }
AmigaEmulator::~AmigaEmulator() { stop_emulator(); }

// ----- Konfiguration -------------------------------------------------------
void AmigaEmulator::set_core_path(const String &path) { core_path = path; }
void AmigaEmulator::set_system_dir(const String &dir) { system_dir = dir; }
void AmigaEmulator::set_debug(bool enabled) { debug_log = enabled; }

void AmigaEmulator::set_core_option(const String &key, const String &value) {
    core_options()[std::string(key.utf8().get_data())] = std::string(value.utf8().get_data());
    options_dirty = true;
}

// ----- Eingabe -------------------------------------------------------------
void AmigaEmulator::set_port0_joystick(bool joystick) {
    port0_is_joystick = joystick;
    if (is_running && core_set_controller_port_device)
        core_set_controller_port_device(0, port0_is_joystick ? RETRO_DEVICE_JOYPAD : RETRO_DEVICE_MOUSE);
}
bool AmigaEmulator::is_port0_joystick() const { return port0_is_joystick; }
void AmigaEmulator::set_keys_as_keyboard(bool enabled) { keys_as_keyboard = enabled; }
void AmigaEmulator::set_mouse_enabled(bool enabled) {
    mouse_enabled = enabled;
    if (!mouse_enabled) {
        mouse_dx = 0.0f;
        mouse_dy = 0.0f;
        virtual_mouse_left = false;
        virtual_mouse_right = false;
    }
    if (is_running && core_set_controller_port_device) {
        core_set_controller_port_device(0, port0_is_joystick ? RETRO_DEVICE_JOYPAD : RETRO_DEVICE_MOUSE);
    }
}

void AmigaEmulator::set_mouse_button(int button, bool pressed) {
    if (button == 1) virtual_mouse_left = pressed;
    else if (button == 2) virtual_mouse_right = pressed;
}

PackedByteArray AmigaEmulator::save_state() {
    PackedByteArray buffer;
    if (!is_running || !core_serialize_size || !core_serialize) {
        return buffer;
    }
    size_t sz = core_serialize_size();
    if (sz == 0) {
        return buffer;
    }
    buffer.resize((int64_t)sz);
    if (!core_serialize(buffer.ptrw(), sz)) {
        buffer.clear();
    }
    return buffer;
}

bool AmigaEmulator::load_state(const PackedByteArray &state_data) {
    if (!is_running || !core_unserialize || state_data.is_empty()) {
        return false;
    }
    return core_unserialize(state_data.ptr(), (size_t)state_data.size());
}

void AmigaEmulator::parse_input(const Ref<InputEvent> &event) {
    if (!is_running) return;

    // Maus-Bewegung aufsummieren (Delta pro Frame)
    Ref<InputEventMouseMotion> motion_event = event;
    if (motion_event.is_valid()) {
        Vector2 rel = motion_event->get_relative();
        mouse_dx += rel.x;
        mouse_dy += rel.y;
        return;
    }

    // Echter Gamecontroller: Tasten (D-Pad Buttons 11-14, A/B, Start/Select)
    Ref<InputEventJoypadButton> joy_btn = event;
    if (joy_btn.is_valid()) {
        bool pressed = joy_btn->is_pressed();
        int btn = joy_btn->get_button_index();

        if (btn == JOY_BUTTON_DPAD_UP)    { retro_key_states[273] = pressed; retro_key_states[264] = pressed; }
        if (btn == JOY_BUTTON_DPAD_DOWN)  { retro_key_states[274] = pressed; retro_key_states[258] = pressed; }
        if (btn == JOY_BUTTON_DPAD_RIGHT) { retro_key_states[275] = pressed; retro_key_states[262] = pressed; }
        if (btn == JOY_BUTTON_DPAD_LEFT)  { retro_key_states[276] = pressed; retro_key_states[260] = pressed; }

        // Feuerknopf 1 (A / X) -> Space (32) fuer Port 1 & KP0 (256) fuer Port 0
        if (btn == JOY_BUTTON_A || btn == JOY_BUTTON_X) {
            retro_key_states[32] = pressed;
            retro_key_states[256] = pressed;
        }
        // Feuerknopf 2 (B / Y) -> Enter (13) fuer Port 1 & KP5 (261) fuer Port 0
        if (btn == JOY_BUTTON_B || btn == JOY_BUTTON_Y) {
            retro_key_states[13] = pressed;
            retro_key_states[261] = pressed;
        }
        if (btn == JOY_BUTTON_START) retro_key_states[32] = pressed;
        if (btn == JOY_BUTTON_BACK)  retro_key_states[27] = pressed;

        godot::Viewport *vp = get_viewport();
        if (vp) vp->set_input_as_handled();
        return;
    }

    // Echter Gamecontroller: Linker Analogstick (Achse 0/1) UND Xbox-D-Pad-Hat (Achse 6/7)
    Ref<InputEventJoypadMotion> joy_axis = event;
    if (joy_axis.is_valid()) {
        int axis = joy_axis->get_axis();
        float val = joy_axis->get_axis_value();
        const float deadzone = 0.45f;

        if (axis == 0 || axis == 6) {
            bool left  = (val < -deadzone);
            bool right = (val > deadzone);
            retro_key_states[276] = left;  retro_key_states[260] = left;
            retro_key_states[275] = right; retro_key_states[262] = right;
        } else if (axis == 1 || axis == 7) {
            bool up   = (val < -deadzone);
            bool down = (val > deadzone);
            retro_key_states[273] = up;   retro_key_states[264] = up;
            retro_key_states[274] = down; retro_key_states[258] = down;
        }

        godot::Viewport *vp = get_viewport();
        if (vp) vp->set_input_as_handled();
        return;
    }

    Ref<InputEventKey> key_event = event;
    if (!key_event.is_valid()) return;
    if (key_event->is_echo()) return;

    godot::Key code = key_event->get_keycode();
    if (code == godot::KEY_NONE) code = key_event->get_key_label();
    bool pressed = key_event->is_pressed();

    // F12: Port 0 zwischen Joystick (Spieler 2) und Maus umschalten
    if (code == godot::KEY_F12) {
        if (pressed) set_port0_joystick(!port0_is_joystick);
        return;
    }
    // F11: Pfeile/Ziffernblock zusaetzlich als Tastatur senden (an/aus)
    if (code == godot::KEY_F11) {
        if (pressed) keys_as_keyboard = !keys_as_keyboard;
        return;
    }

    unsigned retro_id = godot_key_to_retro(code);
    if (retro_id == 0 || retro_id >= 512) {
        if (pressed) DBG(String("[AmigaEmulator] Unbekannte Taste, Godot-Code: ") + String::num_int64((int64_t)code));
        return;
    }

    uint16_t retro_mods = 0;
    if (key_event->is_shift_pressed()) retro_mods |= RETROKMOD_SHIFT;
    if (key_event->is_ctrl_pressed())  retro_mods |= RETROKMOD_CTRL;
    if (key_event->is_alt_pressed())   retro_mods |= RETROKMOD_ALT;

    DBG(String("[AmigaEmulator] Taste ") + String::num_int64(retro_id) + (pressed ? " DOWN" : " UP"));

    // Warteschlange: Events werden erst direkt vor retro_run() an den Core gegeben
    key_queue.push_back({ pressed, retro_id, (uint32_t)key_event->get_unicode(), retro_mods });

    // Haupttasten + und - senden zusaetzlich das Ziffernblock-Gegenstueck (fuer Cheat-Menues)
    if (code == godot::KEY_MINUS) {
        key_queue.push_back({ pressed, 269, 0, retro_mods });
    } else if (code == godot::KEY_PLUS) {
        key_queue.push_back({ pressed, 270, 0, retro_mods });
        key_queue.push_back({ pressed, 61, 0, retro_mods });   // US-Position '=' (dort liegt das Plus des Amiga)
    }

    // Physische Tastenposition zusaetzlich senden (deutsche Amiga-Tastatur: + rechts neben Ue, - rechts neben dem Punkt)
    godot::Key phys = key_event->get_physical_keycode();
    unsigned pos_id = 0;
    if (phys == godot::KEY_BRACKETRIGHT) pos_id = 93;
    else if (phys == godot::KEY_SLASH)   pos_id = 47;
    if (pos_id && pos_id != retro_id) key_queue.push_back({ pressed, pos_id, 0, retro_mods });

    godot::Viewport *vp = get_viewport();
    if (vp) vp->set_input_as_handled();
}

// ----- Start / Stop --------------------------------------------------------
void AmigaEmulator::start_emulator(const String &disk_path) {
    if (is_running) {
        UtilityFunctions::printerr("[AmigaEmulator] Emulator laeuft bereits. Erst stop_emulator() aufrufen.");
        return;
    }

    ProjectSettings *ps = ProjectSettings::get_singleton();
#ifdef __ANDROID__
    String core_file = core_path.is_empty()
        ? String("libpuae_libretro_android.so")
        : (core_path.contains("/") ? ps->globalize_path(core_path) : core_path);
#else
    String core_file = core_path.is_empty()
        ? ps->globalize_path("res://bin/puae_libretro.so")
        : ps->globalize_path(core_path);
#endif
    String sys_dir   = system_dir.is_empty() ? ps->globalize_path("res://bin") : ps->globalize_path(system_dir);
    system_dir_c = std::string(sys_dir.utf8().get_data());

    core_handle = DYLIB_OPEN(core_file.utf8().get_data());
    if (!core_handle) {
        UtilityFunctions::printerr(String("[AmigaEmulator] Core konnte nicht geladen werden (") + core_file + "): " + DYLIB_ERROR());
        return;
    }
    *(void**)(&core_init) = DYLIB_SYM(core_handle, "retro_init");
    *(void**)(&core_deinit) = DYLIB_SYM(core_handle, "retro_deinit");
    *(void**)(&core_run) = DYLIB_SYM(core_handle, "retro_run");
    *(void**)(&core_reset) = DYLIB_SYM(core_handle, "retro_reset");
    *(void**)(&core_unload_game) = DYLIB_SYM(core_handle, "retro_unload_game");
    *(void**)(&core_set_environment) = DYLIB_SYM(core_handle, "retro_set_environment");
    *(void**)(&core_set_video_refresh) = DYLIB_SYM(core_handle, "retro_set_video_refresh");
    *(void**)(&core_set_audio_sample) = DYLIB_SYM(core_handle, "retro_set_audio_sample");
    *(void**)(&core_set_audio_sample_batch) = DYLIB_SYM(core_handle, "retro_set_audio_sample_batch");
    *(void**)(&core_set_input_poll) = DYLIB_SYM(core_handle, "retro_set_input_poll");
    *(void**)(&core_set_input_state) = DYLIB_SYM(core_handle, "retro_set_input_state");
    *(void**)(&core_load_game) = DYLIB_SYM(core_handle, "retro_load_game");
    *(void**)(&core_set_controller_port_device) = DYLIB_SYM(core_handle, "retro_set_controller_port_device");
    *(void**)(&core_serialize_size) = DYLIB_SYM(core_handle, "retro_serialize_size");
    *(void**)(&core_serialize) = DYLIB_SYM(core_handle, "retro_serialize");
    *(void**)(&core_unserialize) = DYLIB_SYM(core_handle, "retro_unserialize");

    if (!core_init || !core_run || !core_load_game || !core_set_environment) {
        UtilityFunctions::printerr("[AmigaEmulator] Core ist unvollstaendig (retro_* Funktionen fehlen).");
        DYLIB_CLOSE(core_handle);
        core_handle = nullptr;
        return;
    }

    // Zustand zuruecksetzen
    disk_ctrl_valid = false;
    memset(&disk_ctrl, 0, sizeof(disk_ctrl));
    puae_keyboard_callback = nullptr;
    memset(retro_key_states, 0, sizeof(retro_key_states));
    memset(kbd_key_states, 0, sizeof(kbd_key_states));
    key_queue.clear();
    mouse_dx = mouse_dy = 0.0f;
    global_frame_buffer.clear();

    core_set_environment(core_environment);
    if (core_set_video_refresh) core_set_video_refresh(core_video_refresh);
    if (core_set_audio_sample) core_set_audio_sample(core_audio_sample);
    if (core_set_audio_sample_batch) core_set_audio_sample_batch(core_audio_sample_batch);
    if (core_set_input_poll) core_set_input_poll(core_input_poll);
    if (core_set_input_state) core_set_input_state(core_input_state);

    core_init();
    if (core_set_controller_port_device) {
        core_set_controller_port_device(0, port0_is_joystick ? RETRO_DEVICE_JOYPAD : RETRO_DEVICE_MOUSE);
        core_set_controller_port_device(1, RETRO_DEVICE_JOYPAD);
    }

    // Ohne disk_path: nur Kickstart starten (retro_load_game mit NULL)
    static std::string disk_path_store;
    struct retro_game_info game_info;
    const struct retro_game_info *game_ptr = nullptr;
    if (!disk_path.is_empty()) {
        disk_path_store = std::string(ps->globalize_path(disk_path).utf8().get_data());
        game_info.path = disk_path_store.c_str();
        game_info.data = nullptr; game_info.size = 0; game_info.meta = nullptr;
        game_ptr = &game_info;
    }

    if (core_load_game(game_ptr)) {
        is_running = true;
    } else {
        UtilityFunctions::printerr("[AmigaEmulator] retro_load_game ist fehlgeschlagen. "
                                   "Liegt die Kickstart-ROM im System-Ordner?");
        if (core_deinit) core_deinit();
        DYLIB_CLOSE(core_handle);
        core_handle = nullptr;
    }
}

void AmigaEmulator::stop_emulator() {
    if (!is_running) return;
    is_running = false;
    if (core_unload_game) core_unload_game();
    if (core_deinit) core_deinit();
    if (core_handle) DYLIB_CLOSE(core_handle);
    core_handle = nullptr;
    puae_keyboard_callback = nullptr;
    disk_ctrl_valid = false;
    memset(retro_key_states, 0, sizeof(retro_key_states));
    memset(kbd_key_states, 0, sizeof(kbd_key_states));
    key_queue.clear();
    mouse_dx = mouse_dy = 0.0f;
}

void AmigaEmulator::reset_emulator() {
    if (!is_running || !core_reset) return;
    core_reset();
    memset(retro_key_states, 0, sizeof(retro_key_states));
    memset(kbd_key_states, 0, sizeof(kbd_key_states));
    key_queue.clear();
}

bool AmigaEmulator::is_emulator_running() const { return is_running; }

// ----- Disketten -----------------------------------------------------------
bool AmigaEmulator::insert_disk(int drive_index, const String &path) {
    if (!is_running) {
        UtilityFunctions::printerr("[AmigaEmulator] insert_disk: Emulator laeuft nicht.");
        return false;
    }
    if (!disk_ctrl_valid || !disk_ctrl.replace_image_index || !disk_ctrl.set_eject_state) {
        UtilityFunctions::printerr("[AmigaEmulator] insert_disk: Der Core bietet keine Disk-Steuerung an.");
        return false;
    }

    String abs_path = ProjectSettings::get_singleton()->globalize_path(path);
    if (!FileAccess::file_exists(abs_path)) {
        UtilityFunctions::printerr(String("[AmigaEmulator] insert_disk: Datei nicht gefunden: ") + abs_path);
        return false;
    }

    static std::string path_store;
    path_store = std::string(abs_path.utf8().get_data());
    struct retro_game_info info;
    info.path = path_store.c_str();
    info.data = nullptr; info.size = 0; info.meta = nullptr;

    // Für PUAE / Libretro ist es sicherer und stabiler, neue Disketten per add_image_index
    // an die virtuelle Disk-Liste anzuhängen, anstatt direkt beliebige Indizes zu ersetzen,
    // da der Core Disketten standardmäßig nacheinander (Slot 0, 1, 2...) einreiht.
    disk_ctrl.set_eject_state(true);

    unsigned num_images = disk_ctrl.get_num_images ? disk_ctrl.get_num_images() : 0;
    bool ok = false;

    if ((unsigned)drive_index < num_images) {
        // Bestehenden Slot ersetzen
        ok = disk_ctrl.replace_image_index(drive_index, &info);
    } else if (disk_ctrl.add_image_index) {
        // Neuen Slot hinzufügen und ersetzen
        disk_ctrl.add_image_index();
        unsigned new_idx = (disk_ctrl.get_num_images ? disk_ctrl.get_num_images() : 1) - 1;
        ok = disk_ctrl.replace_image_index(new_idx, &info);
        drive_index = new_idx;
    } else {
        ok = disk_ctrl.replace_image_index(0, &info);
        drive_index = 0;
    }

    if (disk_ctrl.set_image_index)
        disk_ctrl.set_image_index(drive_index);

    disk_ctrl.set_eject_state(false);

    if (!ok) {
        UtilityFunctions::printerr(String("[AmigaEmulator] insert_disk: Core hat die Diskette abgelehnt."));
    } else {
        UtilityFunctions::print(String("[AmigaEmulator] Diskette erfolgreich eingelegt/hinzugefügt: ") + path);
    }
    return ok;
}

bool AmigaEmulator::eject_disk(int drive_index) {
    if (is_running && disk_ctrl_valid && disk_ctrl.set_eject_state && disk_ctrl.replace_image_index) {
        struct retro_game_info info = {nullptr, nullptr, 0, nullptr};
        if (disk_ctrl.replace_image_index(drive_index, &info)) {
            if (disk_ctrl.set_image_index) disk_ctrl.set_image_index(0);
            return true;
        }
    }
    return false;
}

// ----- Frame ---------------------------------------------------------------
void AmigaEmulator::update_emulator() {
    if (!is_running || !core_run) return;

    // Queue ausliefern. Normale Tasten bleiben mind. 4 Frames gedrueckt,
    // Joystick-Tasten (Pfeile/Ziffernblock) mind. 1 Frame (kein Lag).
    static unsigned long frame_no = 0;
    static unsigned long down_frame[512] = { 0 };
    frame_no++;

    size_t consumed = 0;
    for (; consumed < key_queue.size(); consumed++) {
        const QueuedKey &k = key_queue[consumed];

        bool is_joy_key = (k.id >= 273 && k.id <= 276) || (k.id >= 256 && k.id <= 265);
        unsigned long min_hold = is_joy_key ? 1 : 4;
        if (!k.down && k.id < 512 && (frame_no - down_frame[k.id]) < min_hold) break;

        retro_key_states[k.id] = k.down;

        // Joystick-Tasten nur im Tastatur-Modus (F11) zusaetzlich an den Core als Tastatur
        bool forward = keys_as_keyboard || !is_joy_key || (!k.down && kbd_key_states[k.id]);
        if (forward) {
            kbd_key_states[k.id] = k.down;
            if (puae_keyboard_callback) puae_keyboard_callback(k.down, k.id, k.character, k.mods);
            DBG(String("[AmigaEmulator] gesendet: Frame ") + String::num_int64((int64_t)frame_no) + " Code " +
                String::num_int64(k.id) + (k.down ? " DOWN" : " UP"));
        }
        if (k.down && k.id < 512) down_frame[k.id] = frame_no;
    }
    key_queue.erase(key_queue.begin(), key_queue.begin() + consumed);

    core_run();

    mouse_dx = 0.0f;
    mouse_dy = 0.0f;
}
void AmigaEmulator::set_target_fps(double fps) {
    if (fps > 10.0 && fps <= 120.0) {
        target_fps = fps;
        time_accumulator = 0.0;
    }
}

void AmigaEmulator::step_emulator(double delta) {
    if (!is_running || !core_run) return;
    if (delta > 0.05) delta = 0.05;

    time_accumulator += delta;
    const double frame_time = 1.0 / target_fps;

    int safety = 0;
    while (time_accumulator >= frame_time && safety < 3) {
        time_accumulator -= frame_time;
        update_emulator();
        safety++;
    }
}

PackedVector2Array AmigaEmulator::pop_audio_frames(int max_frames) {
    std::lock_guard<std::mutex> lock(audio_mutex);
    int available = (int)(global_audio_buffer.size() / 2);
    int count = (max_frames < available) ? max_frames : available;
    PackedVector2Array out;
    if (count <= 0) return out;

    out.resize(count);
    godot::Vector2 *w = out.ptrw();
    const float inv = 1.0f / 32768.0f;
    for (int i = 0; i < count; ++i) {
        w[i] = godot::Vector2(
            global_audio_buffer[i * 2] * inv,
            global_audio_buffer[i * 2 + 1] * inv
        );
    }
    global_audio_buffer.erase(global_audio_buffer.begin(), global_audio_buffer.begin() + (count * 2));

    if (global_audio_buffer.size() > 44100 * 2 * 0.3) {
        global_audio_buffer.clear();
    }
    return out;
}

PackedByteArray AmigaEmulator::get_frame_buffer() {
    PackedByteArray godot_buffer;
    if (!global_frame_buffer.empty()) {
        godot_buffer.resize(global_frame_buffer.size());
        memcpy(godot_buffer.ptrw(), global_frame_buffer.data(), global_frame_buffer.size());
    }
    return godot_buffer;
}

int AmigaEmulator::get_emulator_width() { return current_width; }
int AmigaEmulator::get_emulator_height() { return current_height; }

PackedByteArray AmigaEmulator::get_audio_buffer() {
    std::lock_guard<std::mutex> lock(audio_mutex);
    PackedByteArray arr;
    if (global_audio_buffer.empty()) {
        return arr;
    }
    arr.resize(global_audio_buffer.size() * sizeof(int16_t));
    std::memcpy(arr.ptrw(), global_audio_buffer.data(), arr.size());
    global_audio_buffer.clear();
    return arr;
}

} // namespace godot
