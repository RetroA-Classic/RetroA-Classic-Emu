extends CanvasLayer

signal key_pressed_virtual(keycode: Key, is_pressed: bool)
signal close_requested

# Wähle hier deine Haupt-.cfg (Hell) und deine zweite .cfg (Dunkel) aus res://modular-keyboard/
@export_file("*.cfg") var cfg_path: String = "res://modular-keyboard/modular-keyboard-light.cfg"
@export_file("*.cfg") var alt_cfg_path: String = "res://modular-keyboard/modular-keyboard-dark.cfg"
@onready var kbd_rect: Control = $KeyboardRect

var all_lines: PackedStringArray = []
var base_dir: String = ""
var overlay_names: Dictionary = {}
var using_alt_theme: bool = false
var current_ov_idx: int = 0

var key_map: Dictionary = {
	"a": KEY_A, "b": KEY_B, "c": KEY_C, "d": KEY_D, "e": KEY_E, "f": KEY_F,
	"g": KEY_G, "h": KEY_H, "i": KEY_I, "j": KEY_J, "k": KEY_K, "l": KEY_L,
	"m": KEY_M, "n": KEY_N, "o": KEY_O, "p": KEY_P, "q": KEY_Q, "r": KEY_R,
	"s": KEY_S, "t": KEY_T, "u": KEY_U, "v": KEY_V, "w": KEY_W, "x": KEY_X,
	"y": KEY_Y, "z": KEY_Z,
	"num0": KEY_0, "num1": KEY_1, "num2": KEY_2, "num3": KEY_3, "num4": KEY_4,
	"num5": KEY_5, "num6": KEY_6, "num7": KEY_7, "num8": KEY_8, "num9": KEY_9,
	"keypad0": KEY_KP_0, "keypad1": KEY_KP_1, "keypad2": KEY_KP_2, "keypad3": KEY_KP_3,
	"keypad4": KEY_KP_4, "keypad5": KEY_KP_5, "keypad6": KEY_KP_6, "keypad7": KEY_KP_7,
	"keypad8": KEY_KP_8, "keypad9": KEY_KP_9, "kp_enter": KEY_KP_ENTER,
	"kp_plus": KEY_KP_ADD, "kp_minus": KEY_KP_SUBTRACT, "multiply": KEY_KP_MULTIPLY,
	"divide": KEY_KP_DIVIDE, "kp_period": KEY_KP_PERIOD, "kp_equals": KEY_KP_PERIOD,
	"f1": KEY_F1, "f2": KEY_F2, "f3": KEY_F3, "f4": KEY_F4, "f5": KEY_F5,
	"f6": KEY_F6, "f7": KEY_F7, "f8": KEY_F8, "f9": KEY_F9, "f10": KEY_F10,
	"f11": KEY_F11, "f12": KEY_F12,
	"escape": KEY_ESCAPE, "tab": KEY_TAB, "enter": KEY_ENTER, "return": KEY_ENTER,
	"space": KEY_SPACE, "backspace": KEY_BACKSPACE, "del": KEY_DELETE, "delete": KEY_DELETE,
	"shift": KEY_SHIFT, "rshift": KEY_SHIFT, "capslock": KEY_CAPSLOCK,
	"numlock": KEY_NUMLOCK, "scroll_lock": KEY_SCROLLLOCK,
	"print_screen": KEY_PRINT, "pause": KEY_PAUSE,
	"ctrl": KEY_CTRL, "rctrl": KEY_CTRL, "alt": KEY_ALT, "ralt": KEY_ALT,
	"up": KEY_UP, "down": KEY_DOWN, "left": KEY_LEFT, "right": KEY_RIGHT,
	"minus": KEY_MINUS, "equals": KEY_EQUAL, "comma": KEY_COMMA, "period": KEY_PERIOD,
	"slash": KEY_SLASH, "semicolon": KEY_SEMICOLON, "quote": KEY_APOSTROPHE,
	"tilde": KEY_QUOTELEFT, "leftbracket": KEY_BRACKETLEFT, "rightbracket": KEY_BRACKETRIGHT,
	"backslash": KEY_BACKSLASH, "insert": KEY_INSERT, "home": KEY_HOME,
	"end": KEY_END, "pageup": KEY_PAGEUP, "pagedown": KEY_PAGEDOWN
}

func _ready() -> void:
	_load_cfg_file(cfg_path)

func _load_cfg_file(path_to_load: String) -> void:
	if path_to_load == "" or not FileAccess.file_exists(path_to_load):
		printerr("[VirtualKeyboard] CFG-Datei nicht gefunden unter: ", path_to_load)
		return
	var file := FileAccess.open(path_to_load, FileAccess.READ)
	base_dir = path_to_load.get_base_dir()
	all_lines = file.get_as_text().split("\n")
	overlay_names.clear()
	_parse_overlay_names()
	_build_overlay(current_ov_idx)

func _parse_overlay_names() -> void:
	for raw_line in all_lines:
		var line := raw_line.strip_edges()
		if line.begins_with("overlay") and "_name" in line and "=" in line:
			var parts := line.split("=", true, 1)
			var idx_str := parts.get(0).strip_edges().trim_prefix("overlay").trim_suffix("_name")
			var ov_name := parts.get(1).strip_edges().trim_prefix("\"").trim_suffix("\"")
			overlay_names[ov_name] = int(idx_str)

func _build_overlay(ov_idx: int) -> void:
	current_ov_idx = ov_idx
	var is_shift_layer := (ov_idx == 8)
	
	for child in kbd_rect.get_children():
		child.queue_free()
		
	var prefix := "overlay" + str(ov_idx) + "_desc"
	var descs: Dictionary = {}
	var overlays: Dictionary = {}
	var targets: Dictionary = {}
	
	for raw_line in all_lines:
		var line := raw_line.strip_edges()
		if line.begins_with("#") or line.begins_with("//") or not "=" in line:
			continue
		var parts := line.split("=", true, 1)
		var k := parts.get(0).strip_edges()
		var v := parts.get(1).strip_edges().trim_prefix("\"").trim_suffix("\"")
		
		if k.begins_with(prefix):
			if k.ends_with("_overlay"):
				overlays[k.trim_suffix("_overlay")] = v.replace("\"", "")
			elif k.ends_with("_next_target"):
				targets[k.trim_suffix("_next_target")] = v
			else:
				descs[k] = v
				
	var screen_size := get_viewport().get_visible_rect().size
	var aspect := screen_size.x / maxf(screen_size.y, 1.0)
	var horizontal_zoom := clampf(1.30 / aspect, 0.68, 0.98)
	var count := 0
	
	for key_name in descs:
		# Überspringt Elemente ohne Bild (wie "nul" und die breiten Shift-Hintergrundbalken in overlay8)
		if not overlays.has(key_name):
			continue
			
		var data: PackedStringArray = str(descs[key_name]).split(",")
		if data.size() < 6:
			continue
			
		var raw_label := data.get(0).strip_edges().to_lower()
		if raw_label == "null" or raw_label == "nul" or raw_label == "menu_toggle":
			continue
			
		var cx := 0.5 + (float(data.get(1)) - 0.5) * horizontal_zoom
		var cy := float(data.get(2))
		var rx := float(data.get(4)) * horizontal_zoom
		var ry := float(data.get(5))
		
		var btn := TextureButton.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		var base_gray := Color(0.75, 0.75, 0.75) if not using_alt_theme else Color(1.0, 1.0, 1.0)
		btn.modulate = base_gray

		var img_path := base_dir.path_join(str(overlays[key_name]))
		if ResourceLoader.exists(img_path):
			btn.texture_normal = load(img_path)
			
		btn.anchor_left = clampf(cx - rx, 0.0, 1.0)
		btn.anchor_right = clampf(cx + rx, 0.0, 1.0)
		btn.anchor_top = clampf(cy - ry, 0.0, 1.0)
		btn.anchor_bottom = clampf(cy + ry, 0.0, 1.0)
		btn.offset_left = -2
		btn.offset_right = 2
		btn.offset_top = -2
		btn.offset_bottom = 2
		
		if raw_label == "osk_toggle":
			btn.pressed.connect(func():
				if alt_cfg_path != "" and FileAccess.file_exists(alt_cfg_path):
					using_alt_theme = !using_alt_theme
					_load_cfg_file(alt_cfg_path if using_alt_theme else cfg_path)
			)
		elif raw_label == "overlay_next":
			var target_name: String = str(targets.get(key_name, ""))
			btn.pressed.connect(func():
				if "hidden" in target_name:
					close_requested.emit()
				elif overlay_names.has(target_name):
					_build_overlay(int(overlay_names[target_name]))
				else:
					_build_overlay(0)
			)
		else:
			var clean_key := raw_label.trim_prefix("retrok_")
			if key_map.has(clean_key):
				var code: Key = key_map[clean_key] as Key
				btn.button_down.connect(func():
					# Dunkelt beim Tippen sichtbar ab (Hell -> Dunkelgrau, Dunkel -> Grünlich)
					btn.modulate = Color(0.45, 0.45, 0.45) if not using_alt_theme else Color(0.65, 1.0, 0.65)
					if is_shift_layer and code != KEY_SHIFT:
						key_pressed_virtual.emit(KEY_SHIFT, true)
					key_pressed_virtual.emit(code, true)
				)
				btn.button_up.connect(func():
					btn.modulate = base_gray
					key_pressed_virtual.emit(code, false)
					if is_shift_layer and code != KEY_SHIFT:
						key_pressed_virtual.emit(KEY_SHIFT, false)
				)

		kbd_rect.add_child(btn)
		count += 1
		
	print("[VirtualKeyboard] Modular-Keyboard geladen (", count, " Tasten).")
