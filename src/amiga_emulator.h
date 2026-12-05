#ifndef AMIGA_EMULATOR_H
#define AMIGA_EMULATOR_H

#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/classes/input_event.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>

typedef size_t (*retro_serialize_size_t)(void);
typedef bool (*retro_serialize_t)(void *data, size_t size);
typedef bool (*retro_unserialize_t)(const void *data, size_t size);

namespace godot {

class AmigaEmulator : public Node {
    GDCLASS(AmigaEmulator, Node)

private:
    bool is_running;
    String core_path;
    String system_dir;
    retro_serialize_size_t core_serialize_size = nullptr;
    retro_serialize_t core_serialize = nullptr;
    retro_unserialize_t core_unserialize = nullptr;
    double time_accumulator = 0.0;
    double target_fps = 50.0;

protected:
    static void _bind_methods();

public:
    AmigaEmulator();
    ~AmigaEmulator();

    void set_core_path(const String &path);
    void set_system_dir(const String &dir);
    void set_core_option(const String &key, const String &value);
    void set_debug(bool enabled);

    void start_emulator(const String &disk_path = String());
    void stop_emulator();
    void reset_emulator();
    bool is_emulator_running() const;

    bool insert_disk(int drive_index, const String &path);
    bool eject_disk(int drive_index);

    void parse_input(const Ref<InputEvent> &event);
    void set_port0_joystick(bool joystick);
    bool is_port0_joystick() const;
    void set_keys_as_keyboard(bool enabled);
    void set_mouse_enabled(bool enabled);
    void set_mouse_button(int button, bool pressed);
    PackedByteArray save_state();
    bool load_state(const PackedByteArray &state_data);
   
    void update_emulator();
    void step_emulator(double delta);
    void set_target_fps(double fps);
    PackedVector2Array pop_audio_frames(int max_frames);

    PackedByteArray get_frame_buffer();
    int get_emulator_width();
    int get_emulator_height();

    // Audio
    PackedByteArray get_audio_buffer();
};

} // namespace godot

#endif
