extends CanvasLayer

signal gamepad_key_event(keycode: Key, is_pressed: bool)
signal close_requested

const LAYOUT_CFG_PATH := "user://settings.cfg"

var is_port_1: bool = false
var key_up: Key = KEY_KP_8
var key_down: Key = KEY_KP_2
var key_left: Key = KEY_KP_4
var key_right: Key = KEY_KP_6
var key_fire1: Key = KEY_KP_0
var key_fire2: Key = KEY_SPACE

var edit_mode: bool = false
var use_analog_stick: bool = false
var _dragged_btn: TouchScreenButton = null
var _drag_offset: Vector2 = Vector2.ZERO
var _default_positions: Dictionary = {}

# Virtueller 8-Wege-Joystick-Stick
var _stick_base: Panel = null
var _stick_knob: Panel = null
var _stick_touch_idx: int = -1
var _stick_dir: Vector2i = Vector2i.ZERO
const STICK_RADIUS: float = 72.0
const KNOB_RADIUS: float = 28.0

@onready var btn_up: TouchScreenButton = find_child("BtnUp", true, false)
@onready var btn_down: TouchScreenButton = find_child("BtnDown", true, false)
@onready var btn_left: TouchScreenButton = find_child("BtnLeft", true, false)
@onready var btn_right: TouchScreenButton = find_child("BtnRight", true, false)
@onready var btn_fire_a: TouchScreenButton = find_child("BtnFireA", true, false)
@onready var btn_fire_b: TouchScreenButton = find_child("BtnFireB", true, false)
@onready var btn_close: TouchScreenButton = find_child("BtnClose", true, false)
@onready var _btn_stick_toggle: TouchScreenButton = find_child("BtnStickToggle", true, false)

func _get_all_buttons() -> Array[TouchScreenButton]:
	var list: Array[TouchScreenButton] = []
	for b in [btn_up, btn_down, btn_left, btn_right, btn_fire_a, btn_fire_b, btn_close, _btn_stick_toggle]:
		if b:
			list.append(b)
	return list

func _get_dpad_buttons() -> Array[TouchScreenButton]:
	var list: Array[TouchScreenButton] = []
	for b in [btn_up, btn_down, btn_left, btn_right]:
		if b:
			list.append(b)
	return list

func _ready() -> void:
	for b in _get_all_buttons():
		_default_positions[b.name] = b.position

	_bind_touch_btn(btn_up, func() -> Key: return key_up, true)
	_bind_touch_btn(btn_down, func() -> Key: return key_down, true)
	_bind_touch_btn(btn_left, func() -> Key: return key_left, true)
	_bind_touch_btn(btn_right, func() -> Key: return key_right, true)
	_bind_touch_btn(btn_fire_a, func() -> Key: return key_fire1, false)
	_bind_touch_btn(btn_fire_b, func() -> Key: return key_fire2, false)

	if btn_close:
		btn_close.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
		btn_close.pressed.connect(func():
			if edit_mode:
				return
			_release_all()
			close_requested.emit()
		)

	_create_stick_ui()
	load_layout()
	_sync_stick_position()
	_apply_stick_mode_visibility()

func _create_stick_ui() -> void:
	if _btn_stick_toggle:
		_btn_stick_toggle.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
		_btn_stick_toggle.modulate = Color(1, 1, 1, 0.85)
		_btn_stick_toggle.pressed.connect(func():
			if edit_mode:
				return
			_release_all()
			use_analog_stick = not use_analog_stick
			_apply_stick_mode_visibility()
			save_layout()
		)

	_stick_base = Panel.new()
	_stick_base.name = "VirtualStickBase"
	_stick_base.size = Vector2(STICK_RADIUS * 2.0, STICK_RADIUS * 2.0)
	_stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color("#07283b", 0.78)
	base_style.border_color = Color("#5bc0eb", 0.92)
	base_style.set_border_width_all(3)
	base_style.set_corner_radius_all(int(STICK_RADIUS))
	_stick_base.add_theme_stylebox_override("panel", base_style)
	add_child(_stick_base)

	_stick_knob = Panel.new()
	_stick_knob.name = "VirtualStickKnob"
	_stick_knob.size = Vector2(KNOB_RADIUS * 2.0, KNOB_RADIUS * 2.0)
	_stick_knob.position = Vector2(STICK_RADIUS - KNOB_RADIUS, STICK_RADIUS - KNOB_RADIUS)
	_stick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color("#ff9f1c", 0.95)
	knob_style.border_color = Color("#ffffff", 0.95)
	knob_style.set_border_width_all(2)
	knob_style.set_corner_radius_all(int(KNOB_RADIUS))
	_stick_knob.add_theme_stylebox_override("panel", knob_style)
	_stick_base.add_child(_stick_knob)

func _sync_stick_position() -> void:
	var dpad := _get_dpad_buttons()
	if dpad.is_empty():
		return
	var center_sum := Vector2.ZERO
	for b in dpad:
		center_sum += _get_button_center(b)
	var dpad_center: Vector2 = center_sum / float(dpad.size())
	if _stick_base:
		_stick_base.global_position = dpad_center - Vector2(STICK_RADIUS, STICK_RADIUS)

func _apply_stick_mode_visibility() -> void:
	var show_stick: bool = use_analog_stick and not edit_mode
	if _stick_base:
		_stick_base.visible = show_stick
	if _btn_stick_toggle:
		_btn_stick_toggle.visible = not edit_mode
		_btn_stick_toggle.modulate = Color(1.0, 0.75, 0.25, 1.0) if use_analog_stick else Color(1, 1, 1, 0.85)
	for b in _get_dpad_buttons():
		b.visible = not show_stick
func _bind_touch_btn(btn: TouchScreenButton, get_code: Callable, is_dpad: bool) -> void:
	if not btn:
		return
	btn.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	btn.passby_press = is_dpad
	btn.modulate = Color(1, 1, 1, 0.80)

	btn.pressed.connect(func():
		if edit_mode or (is_dpad and use_analog_stick):
			return
		btn.modulate = Color(0.55, 1.0, 0.55, 1.0)
		gamepad_key_event.emit(get_code.call(), true)
	)
	btn.released.connect(func():
		if edit_mode or (is_dpad and use_analog_stick):
			return
		btn.modulate = Color(1, 1, 1, 0.80)
		gamepad_key_event.emit(get_code.call(), false)
	)

func set_edit_mode(enabled: bool) -> void:
	edit_mode = enabled
	_dragged_btn = null
	_release_all()
	_apply_stick_mode_visibility()
	if enabled:
		visible = true
		for b in _get_all_buttons():
			b.modulate = Color(1.0, 0.80, 0.30, 1.0)
	else:
		for b in _get_all_buttons():
			b.modulate = Color(1, 1, 1, 0.80)
		_sync_stick_position()
		save_layout()

func reset_layout() -> void:
	for b in _get_all_buttons():
		if _default_positions.has(b.name):
			b.position = _default_positions[b.name]
	_sync_stick_position()
	save_layout()

func save_layout() -> void:
	var cfg := ConfigFile.new()
	cfg.load(LAYOUT_CFG_PATH)
	for b in _get_all_buttons():
		cfg.set_value("VirtualGamepad", b.name, b.position)
	cfg.set_value("VirtualGamepad", "use_analog_stick", use_analog_stick)
	cfg.save(LAYOUT_CFG_PATH)

func load_layout() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(LAYOUT_CFG_PATH) != OK:
		return
	for b in _get_all_buttons():
		if cfg.has_section_key("VirtualGamepad", b.name):
			b.position = cfg.get_value("VirtualGamepad", b.name)
	use_analog_stick = bool(cfg.get_value("VirtualGamepad", "use_analog_stick", false))

func _get_button_center(btn: TouchScreenButton) -> Vector2:
	if btn.texture_normal:
		return btn.global_position + (btn.texture_normal.get_size() * btn.scale) * 0.5
	return btn.global_position

func _get_button_radius(btn: TouchScreenButton) -> float:
	if btn.texture_normal:
		var s := btn.texture_normal.get_size() * btn.scale
		return maxf(s.x, s.y) * 0.55
	return 55.0

func _input(event: InputEvent) -> void:
	if not visible:
		return

	if edit_mode:
		if event is InputEventScreenTouch or event is InputEventMouseButton:
			if event.pressed:
				for b in _get_all_buttons():
					if _get_button_center(b).distance_to(event.position) <= _get_button_radius(b):
						_dragged_btn = b
						_drag_offset = b.global_position - event.position
						get_viewport().set_input_as_handled()
						return
			else:
				_dragged_btn = null
				_sync_stick_position()
		elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and _dragged_btn:
			var vp_size := get_viewport().get_visible_rect().size
			var new_pos: Vector2 = event.position + _drag_offset
			new_pos.x = clampf(new_pos.x, 0.0, maxf(0.0, vp_size.x - 48.0))
			new_pos.y = clampf(new_pos.y, 56.0, maxf(56.0, vp_size.y - 48.0))
			_dragged_btn.global_position = new_pos
			_sync_stick_position()
			get_viewport().set_input_as_handled()
		return

	if use_analog_stick and _stick_base and _stick_base.visible:
		var stick_center: Vector2 = _stick_base.global_position + Vector2(STICK_RADIUS, STICK_RADIUS)
		if event is InputEventScreenTouch:
			if event.pressed and _stick_touch_idx == -1:
				if stick_center.distance_to(event.position) <= STICK_RADIUS * 1.35:
					_stick_touch_idx = event.index
					_update_stick_from_global(event.position, stick_center)
					get_viewport().set_input_as_handled()
			elif not event.pressed and event.index == _stick_touch_idx:
				_reset_stick()
				get_viewport().set_input_as_handled()
		elif event is InputEventScreenDrag and event.index == _stick_touch_idx:
			_update_stick_from_global(event.position, stick_center)
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _stick_touch_idx == -1:
				if stick_center.distance_to(event.position) <= STICK_RADIUS * 1.35:
					_stick_touch_idx = 0
					_update_stick_from_global(event.position, stick_center)
					get_viewport().set_input_as_handled()
			elif not event.pressed and _stick_touch_idx == 0:
				_reset_stick()
				get_viewport().set_input_as_handled()
		elif event is InputEventMouseMotion and _stick_touch_idx == 0:
			_update_stick_from_global(event.position, stick_center)
			get_viewport().set_input_as_handled()

func _update_stick_from_global(touch_pos: Vector2, stick_center: Vector2) -> void:
	var max_travel: float = STICK_RADIUS - KNOB_RADIUS
	var delta: Vector2 = touch_pos - stick_center
	if delta.length() > max_travel:
		delta = delta.normalized() * max_travel
	if _stick_knob:
		_stick_knob.position = Vector2(STICK_RADIUS, STICK_RADIUS) + delta - Vector2(KNOB_RADIUS, KNOB_RADIUS)

	var norm: Vector2 = delta / maxf(1.0, max_travel)
	var nx: int = 0
	var ny: int = 0
	if norm.x < -0.28:
		nx = -1
	elif norm.x > 0.28:
		nx = 1
	if norm.y < -0.28:
		ny = -1
	elif norm.y > 0.28:
		ny = 1

	var new_dir := Vector2i(nx, ny)
	if new_dir != _stick_dir:
		if _stick_dir.x != nx:
			if _stick_dir.x == -1: gamepad_key_event.emit(key_left, false)
			elif _stick_dir.x == 1: gamepad_key_event.emit(key_right, false)
			if nx == -1: gamepad_key_event.emit(key_left, true)
			elif nx == 1: gamepad_key_event.emit(key_right, true)
		if _stick_dir.y != ny:
			if _stick_dir.y == -1: gamepad_key_event.emit(key_up, false)
			elif _stick_dir.y == 1: gamepad_key_event.emit(key_down, false)
			if ny == -1: gamepad_key_event.emit(key_up, true)
			elif ny == 1: gamepad_key_event.emit(key_down, true)
		_stick_dir = new_dir

func _reset_stick() -> void:
	_stick_touch_idx = -1
	if _stick_dir.x == -1: gamepad_key_event.emit(key_left, false)
	elif _stick_dir.x == 1: gamepad_key_event.emit(key_right, false)
	if _stick_dir.y == -1: gamepad_key_event.emit(key_up, false)
	elif _stick_dir.y == 1: gamepad_key_event.emit(key_down, false)
	_stick_dir = Vector2i.ZERO
	if _stick_knob:
		_stick_knob.position = Vector2(STICK_RADIUS - KNOB_RADIUS, STICK_RADIUS - KNOB_RADIUS)

func _release_all() -> void:
	_reset_stick()
	for code in [key_up, key_down, key_left, key_right, key_fire1, key_fire2]:
		gamepad_key_event.emit(code, false)
	for btn in _get_all_buttons():
		btn.modulate = Color(1, 1, 1, 0.80)

func set_port_1(enabled: bool) -> void:
	_release_all()
	is_port_1 = enabled
	if is_port_1:
		key_up = KEY_UP
		key_down = KEY_DOWN
		key_left = KEY_LEFT
		key_right = KEY_RIGHT
		key_fire1 = KEY_CTRL
		key_fire2 = KEY_ALT
	else:
		key_up = KEY_KP_8
		key_down = KEY_KP_2
		key_left = KEY_KP_4
		key_right = KEY_KP_6
		key_fire1 = KEY_KP_0
		key_fire2 = KEY_SPACE
