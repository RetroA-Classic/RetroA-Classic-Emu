extends CanvasLayer

signal gamepad_key_event(keycode: Key, is_pressed: bool)
signal close_requested

@onready var root_ctrl: Control = $GamepadRoot
var is_port_1: bool = false
var key_up: Key = KEY_KP_8
var key_down: Key = KEY_KP_2
var key_left: Key = KEY_KP_4
var key_right: Key = KEY_KP_6
var key_fire1: Key = KEY_KP_0
var key_fire2: Key = KEY_SPACE

# Wähle hier rechts im Inspektor direkt deine 6 PNG-Bilder aus dem lite-Ordner aus!
@export_file("*.png") var img_dpad_up: String = "res://gamepad_overlay/lite/dpad_up.png"
@export_file("*.png") var img_dpad_down: String = "res://gamepad_overlay/lite/dpad_down.png"
@export_file("*.png") var img_dpad_left: String = "res://gamepad_overlay/lite/dpad_left.png"
@export_file("*.png") var img_dpad_right: String = "res://gamepad_overlay/lite/dpad_right.png"
@export_file("*.png") var img_fire_a: String = "res://gamepad_overlay/lite/a.png"
@export_file("*.png") var img_fire_b: String = "res://gamepad_overlay/lite/b.png"

const KEY_JOY_UP: Key = KEY_KP_8
const KEY_JOY_DOWN: Key = KEY_KP_2
const KEY_JOY_LEFT: Key = KEY_KP_4
const KEY_JOY_RIGHT: Key = KEY_KP_6
const KEY_JOY_FIRE1: Key = KEY_KP_0
const KEY_JOY_FIRE2: Key = KEY_SPACE

var active_dirs := {"up": false, "down": false, "left": false, "right": false}
var dir_sprites := {}
var dpad_touch_index: int = -1

func _ready() -> void:
	_build_clean_gamepad()

func _build_clean_gamepad() -> void:
	# 1. Kompaktes 8-Wege-Steuerkreuz unten links (190x190 Pixel)
	var dpad_area := Control.new()
	dpad_area.name = "DpadArea"
	dpad_area.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dpad_area.offset_left = 24
	dpad_area.offset_bottom = -24
	dpad_area.offset_right = 214
	dpad_area.offset_top = -214
	dpad_area.mouse_filter = Control.MOUSE_FILTER_STOP
	root_ctrl.add_child(dpad_area)
	
	# Die 4 Pfeil-Bilder sauber im Steuerkreuz anordnen
	dir_sprites["up"] = _add_dpad_img(dpad_area, img_dpad_up, Vector2(62, 0), Vector2(66, 70))
	dir_sprites["down"] = _add_dpad_img(dpad_area, img_dpad_down, Vector2(62, 120), Vector2(66, 70))
	dir_sprites["left"] = _add_dpad_img(dpad_area, img_dpad_left, Vector2(0, 62), Vector2(70, 66))
	dir_sprites["right"] = _add_dpad_img(dpad_area, img_dpad_right, Vector2(120, 62), Vector2(70, 66))
	
	dpad_area.gui_input.connect(func(event: InputEvent):
		_handle_dpad_input(event, dpad_area)
	)
	
	# 2. Zwei handliche Feuerknöpfe unten rechts (jeweils 80x80 Pixel)
	_create_fire_btn(img_fire_a, KEY_JOY_FIRE1, -104, -104, -24, -24)
	_create_fire_btn(img_fire_b, KEY_JOY_FIRE2, -196, -84, -116, -4)
	
	# 3. Kleiner Schließen-Button oben rechts
	var btn_close := Button.new()
	btn_close.text = " Pad X "
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.modulate = Color(1, 1, 1, 0.7)
	btn_close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	btn_close.offset_left = -85
	btn_close.offset_top = 12
	btn_close.offset_right = -12
	btn_close.offset_bottom = 44
	btn_close.pressed.connect(func():
		_release_all_directions()
		close_requested.emit()
	)
	root_ctrl.add_child(btn_close)

func _add_dpad_img(parent: Control, path: String, pos: Vector2, sz: Vector2) -> TextureRect:
	var tex_rect := TextureRect.new()
	tex_rect.position = pos
	tex_rect.size = sz
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.modulate = Color(1, 1, 1, 0.78)
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "" and ResourceLoader.exists(path):
		tex_rect.texture = load(path)
	parent.add_child(tex_rect)
	return tex_rect

func _create_fire_btn(img_path: String, code: Key, left: float, top: float, right: float, bottom: float) -> void:
	var btn := TextureButton.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.modulate = Color(1, 1, 1, 0.82)
	btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn.offset_left = left
	btn.offset_top = top
	btn.offset_right = right
	btn.offset_bottom = bottom
	
	if img_path != "" and ResourceLoader.exists(img_path):
		btn.texture_normal = load(img_path)
		
	btn.button_down.connect(func():
		btn.modulate = Color(0.55, 1.0, 0.55, 1.0)
		gamepad_key_event.emit(code, true)
	)
	btn.button_up.connect(func():
		btn.modulate = Color(1, 1, 1, 0.82)
		gamepad_key_event.emit(code, false)
	)
	root_ctrl.add_child(btn)

func _handle_dpad_input(event: InputEvent, area: Control) -> void:
	var center := area.size * 0.5
	if event is InputEventScreenTouch:
		if event.pressed and dpad_touch_index == -1:
			dpad_touch_index = event.index
			_update_dpad_vector(event.position - center)
		elif not event.pressed and event.index == dpad_touch_index:
			dpad_touch_index = -1
			_release_all_directions()
	elif event is InputEventScreenDrag and event.index == dpad_touch_index:
		_update_dpad_vector(event.position - center)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_update_dpad_vector(event.position - center)
		else:
			_release_all_directions()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_dpad_vector(event.position - center)

func _update_dpad_vector(delta: Vector2) -> void:
	var deadzone := 20.0
	_set_dir("left", delta.x < -deadzone, KEY_JOY_LEFT)
	_set_dir("right", delta.x > deadzone, KEY_JOY_RIGHT)
	_set_dir("up", delta.y < -deadzone, KEY_JOY_UP)
	_set_dir("down", delta.y > deadzone, KEY_JOY_DOWN)

func _set_dir(dir_name: String, state: bool, code: Key) -> void:
	if active_dirs[dir_name] != state:
		active_dirs[dir_name] = state
		if dir_sprites.has(dir_name) and dir_sprites[dir_name]:
			dir_sprites[dir_name].modulate = Color(0.55, 1.0, 0.55, 1.0) if state else Color(1, 1, 1, 0.78)
		gamepad_key_event.emit(code, state)

func _release_all_directions() -> void:
	_set_dir("left", false, KEY_JOY_LEFT)
	_set_dir("right", false, KEY_JOY_RIGHT)
	_set_dir("up", false, KEY_JOY_UP)
	_set_dir("down", false, KEY_JOY_DOWN)

func set_port_1(enabled: bool) -> void:
	_release_all_directions()
	is_port_1 = enabled
	if is_port_1:
		# Amiga Port 1 (Mausport als Joystick 2 -> Pfeiltasten + Strg/Alt)
		key_up = KEY_UP
		key_down = KEY_DOWN
		key_left = KEY_LEFT
		key_right = KEY_RIGHT
		key_fire1 = KEY_CTRL
		key_fire2 = KEY_ALT
	else:
		# Amiga Port 2 (Standard-Joystick 1 -> Numpad)
		key_up = KEY_KP_8
		key_down = KEY_KP_2
		key_left = KEY_KP_4
		key_right = KEY_KP_6
		key_fire1 = KEY_KP_0
		key_fire2 = KEY_SPACE
