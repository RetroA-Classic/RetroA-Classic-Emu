extends TextureRect

# Wähle rechts im Inspektor deine .cfg-Datei (z. B. res://keyboard_overlay/plus4.cfg)
@export_file("*.cfg") var cfg_path: String = "res://keyboard_overlay/commodore/plus4.cfg"

var key_map := {
	"a": KEY_A, "b": KEY_B, "c": KEY_C, "d": KEY_D, "e": KEY_E, "f": KEY_F,
	"g": KEY_G, "h": KEY_H, "i": KEY_I, "j": KEY_J, "k": KEY_K, "l": KEY_L,
	"m": KEY_M, "n": KEY_N, "o": KEY_O, "p": KEY_P, "q": KEY_Q, "r": KEY_R,
	"s": KEY_S, "t": KEY_T, "u": KEY_U, "v": KEY_V, "w": KEY_W, "x": KEY_X,
	"y": KEY_Y, "z": KEY_Z,
	"num0": KEY_0, "num1": KEY_1, "num2": KEY_2, "num3": KEY_3, "num4": KEY_4,
	"num5": KEY_5, "num6": KEY_6, "num7": KEY_7, "num8": KEY_8, "num9": KEY_9,
	"0": KEY_0, "1": KEY_1, "2": KEY_2, "3": KEY_3, "4": KEY_4,
	"5": KEY_5, "6": KEY_6, "7": KEY_7, "8": KEY_8, "9": KEY_9,
	"f1": KEY_F1, "f2": KEY_F2, "f3": KEY_F3, "f4": KEY_F4, "f5": KEY_F5,
	"f6": KEY_F6, "f7": KEY_F7, "f8": KEY_F8, "f9": KEY_F9, "f10": KEY_F10,
	"escape": KEY_ESCAPE, "tab": KEY_TAB, "enter": KEY_ENTER, "return": KEY_ENTER,
	"space": KEY_SPACE, "backspace": KEY_BACKSPACE, "del": KEY_DELETE, "delete": KEY_DELETE,
	"shift": KEY_SHIFT, "lshift": KEY_SHIFT, "rshift": KEY_SHIFT,
	"ctrl": KEY_CTRL, "lctrl": KEY_CTRL, "alt": KEY_ALT, "lalt": KEY_ALT,
	"up": KEY_UP, "down": KEY_DOWN, "left": KEY_LEFT, "right": KEY_RIGHT,
	"minus": KEY_MINUS, "equals": KEY_EQUAL, "comma": KEY_COMMA, "period": KEY_PERIOD,
	"slash": KEY_SLASH, "semicolon": KEY_SEMICOLON, "quote": KEY_APOSTROPHE
}

func _ready() -> void:
	if cfg_path != "" and FileAccess.file_exists(cfg_path):
		_load_retroarch_overlay(cfg_path)
	else:
		printerr("[Keyboard] CFG-Datei nicht gefunden unter: ", cfg_path)

func _load_retroarch_overlay(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	var base_dir := path.get_base_dir()
	var lines := file.get_as_text().split("\n")
	var descs: Dictionary = {}
	
	for raw_line in lines:
		var line := raw_line.strip_edges()
		if line.begins_with("#") or not "=" in line:
			continue
		var parts := line.split("=", true, 1)
		var k := parts[0].strip_edges()
		var v := parts[1].strip_edges().trim_prefix("\"").trim_suffix("\"")
		
		# Lädt automatisch das hinterlegte PNG-Bild aus dem gleichen Ordner
		if k == "overlay0_overlay":
			var img_path := base_dir.path_join(v)
			if ResourceLoader.exists(img_path):
				texture = load(img_path)
		elif k.begins_with("overlay0_desc") and not k.ends_with("_overlay"):
			descs[k] = v
			
	# Erzeugt für jede Taste ein präzises, anklickbares Overlay-Feld
	for key_name in descs:
		var data: PackedStringArray = str(descs[key_name]).split(",")
		if data.size() < 6:
			continue
		var btn_label := data[0].strip_edges().to_lower()
		var cx := float(data[1])
		var cy := float(data[2])
		var rx := float(data[4])
		var ry := float(data[5])
		
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.flat = true
		btn.anchor_left = clampf(cx - rx, 0.0, 1.0)
		btn.anchor_right = clampf(cx + rx, 0.0, 1.0)
		btn.anchor_top = clampf(cy - ry, 0.0, 1.0)
		btn.anchor_bottom = clampf(cy + ry, 0.0, 1.0)
		btn.offset_left = 0
		btn.offset_right = 0
		btn.offset_top = 0
		btn.offset_bottom = 0
		
		if btn_label == "overlay_next" or btn_label == "nul":
			btn.pressed.connect(func():
				var main_node = get_tree().current_scene
				if main_node and main_node.has_method("_set_virtual_keyboard_active"):
					main_node._set_virtual_keyboard_active(false)
			)

func _send_key(keycode: int, is_pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode as Key
	ev.physical_keycode = keycode as Key
	ev.pressed = is_pressed
	
	var emu := get_tree().root.find_child("AmigaEmulator", true, false)
	if emu and emu.has_method("_input"):
		emu._input(ev)
	else:
		Input.parse_input_event(ev)
