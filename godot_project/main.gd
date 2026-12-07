extends Node2D

@onready var emulator: Node = $AmigaEmulator
@onready var screen: TextureRect = $TextureRect
@onready var settings_canvas: CanvasLayer = $SettingsCanvas
@onready var tabs: TabContainer = find_child("TabContainer", true, false)
@onready var virtual_kbd: CanvasLayer = find_child("VirtualKeyboard", true, false)
@onready var virtual_pad: CanvasLayer = find_child("VirtualGamepad", true, false)

# Sidebar-Buttons
@onready var btn_cpu: Button = find_child("BtnTabCPU", true, false)
@onready var btn_ram: Button = find_child("BtnTabRAM", true, false)
@onready var btn_bios: Button = find_child("BtnTabBIOS", true, false)
@onready var btn_add_kickrom: Button = find_child("BtnAddKickrom", true, false)
@onready var btn_display: Button = find_child("BtnTabDisplay", true, false)
@onready var btn_floppy: Button = find_child("BtnTabFloppy", true, false)
@onready var btn_start: Button = find_child("BtnStart", true, false)
@onready var btn_quit: Button = find_child("BtnQuit", true, false)
@onready var btn_touch_gamepad: Button = find_child("TouchGamepad", true, false)
@onready var btn_edit_touch_layout: Button = find_child("BtnEditTouchLayout", true, false)
var touch_btn_left: TouchScreenButton = find_child("TouchBtnMouseLeft", true, false)
var touch_btn_right: TouchScreenButton = find_child("TouchBtnMouseRight", true, false)

#Launcher
@onready var launcher_canvas: CanvasLayer = find_child("LauncherCanvas", true, false)
@onready var launcher_grid: GridContainer = find_child("LauncherGrid", true, false)
@onready var launcher_search: LineEdit = find_child("LauncherSearchEdit", true, false)
@onready var btn_launcher_dir: Button = find_child("BtnLauncherDir", true, false)
@onready var btn_launcher_settings: Button = find_child("BtnLauncherToSettings", true, false)
@onready var btn_launcher_close: Button = find_child("BtnLauncherClose", true, false)
@onready var hud_btn_launcher: Button = find_child("HudBtnLauncher", true, false)

# CPU & BIOS Dropdowns
@onready var opt_cpu: OptionButton = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageCPU/OptionButton
@onready var opt_bios: OptionButton = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageBIOS/OptionButton
@onready var opt_cpu_speed: OptionButton = find_child("OptCPUSpeed", true, false)

# RAM-Regler & Labels
@onready var slider_chip: HSlider = find_child("SliderChipRAM", true, false)
@onready var lbl_chip: Label = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageRAM/Label
@onready var slider_slow: HSlider = find_child("SliderSlowRAM", true, false)
@onready var lbl_slow: Label = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageRAM/Label2
@onready var slider_z2: HSlider = find_child("SliderZ2FastRAM", true, false)
@onready var lbl_z2: Label = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageRAM/Label3
@onready var slider_z3: HSlider = find_child("SliderZ3FastRAM", true, false)
@onready var lbl_z3: Label = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageRAM/Label4

# Display-Elemente
@onready var opt_pal_ntsc: OptionButton = find_child("OptionPAL_NTSC", true, false)
@onready var opt_filter: OptionButton = find_child("OptionFilter_Skalierung", true, false)
@onready var slider_overscan: HSlider = find_child("SliderOverscan", true, false)
@onready var lbl_overscan: Label = $SettingsCanvas/MenuPanel/MarginContainer/MainSplit/TabContainer/PageDisplay/Label
@onready var restart_dialog: ConfirmationDialog = find_child("RestartDialog", true, false)
@onready var opt_crop: OptionButton = find_child("OptCrop", true, false)
@onready var mouse_buttons_canvas: CanvasLayer = find_child("MouseButtonsCanvas", true, false)
@onready var btn_mouse_left: Control = find_child("BtnMouseLeft", true, false)
@onready var btn_mouse_right: Control = find_child("BtnMouseRight", true, false)

# HDD_WHDLoad
@onready var btn_hdd: Button = find_child("BtnHDD_WHDLoad", true, false)
@onready var chk_whdload: CheckBox = find_child("ChkWHDLoad", true, false)
@onready var chk_whd_buttonwait: CheckBox = find_child("ChkWHDButtonWait", true, false)
@onready var btn_load_hdd: Button = find_child("BtnLoadHDD", true, false)
@onready var lbl_hdd: Label = find_child("LblHDD", true, false)
@onready var hud_btn_joy_port: Button = $QuickHudCanvas/VBoxContainer/HudBtnJoyPort

var is_joy_port_1: bool = false
var touch_mouse_enabled: bool = false
var last_touch_mouse_pos: Vector2 = Vector2.ZERO
var is_touch_dragging: bool = false
var last_lmb_tap_msec: int = 0
var is_auto_double_clicking: bool = false

# Floppy-Elemente
# Speichert die Pfade für alle 4 Disketten-Slots (0 = Disk 1 bis 3 = Disk 4)
var disk_slots: Array[String] = ["", "", "", ""]
var current_slot_index: int = 0
var active_drive_dialog: int = 0

@onready var df_buttons: Array[Button] = [
	find_child("Laufwerk_DF0", true, false),
	find_child("Laufwerk_DF1", true, false),
	find_child("Laufwerk_DF2", true, false),
	find_child("Laufwerk_DF3", true, false)
]

@onready var df_labels: Array[Label] = [
	find_child("LblDF0", true, false),
	find_child("LblDF1", true, false),
	find_child("LblDF2", true, false),
	find_child("LblDF3", true, false)
]

@onready var btn_eject: Button = find_child("BtnEjectDisk", true, false)
@onready var speed_slider: HSlider = find_child("SpeedSlider", true, false)
@onready var speed_label: Label = find_child("SpeedLabel", true, false)
@onready var file_dialog: FileDialog = find_child("FileDialog", true, false)
@onready var btn_reset: Button = find_child("BtnReset", true, false)
@onready var opt_statusbar: OptionButton = find_child("OptStatusbar", true, false)
@onready var btn_lautstaerke: Button = find_child("BtnLautstärke", true, false)
@onready var slider_volume: HSlider = find_child("SliderVolume", true, false)
@onready var lbl_volume: Label = find_child("LblVolume", true, false)
@onready var slider_floppy_vol: HSlider = find_child("SliderFloppyVolume", true, false)
@onready var lbl_floppy_vol: Label = find_child("LblFloppyVolume", true, false)
@onready var slider_audio_sync: HSlider = find_child("SliderAudioSync", true, false)
@onready var lbl_audio_sync: Label = find_child("LblAudioSync", true, false)

#Launcher-Games Cover
@onready var btn_tab_games: Button = find_child("BtnTabGames", true, false)
@onready var btn_select_games_dir: Button = find_child("BtnSelectGamesDir", true, false)
@onready var lbl_games_dir: Label = find_child("LblGamesDir", true, false)
@onready var games_grid: GridContainer = find_child("GamesGrid", true, false)

var games_folder_path: String = ""

const AUDIO_SYNC_LABELS = [
	"60 ms (Sehr direkt / PC)",
	"100 ms (Direkt)",
	"140 ms (Standard)",
	"180 ms (Tablet Mittel)",
	"220 ms (Tablet Stabil)",
	"280 ms (Max. Puffer)",
	"220 ms + Tablet-Boost"
]
const AUDIO_BUFFER_VALS = [0.06, 0.10, 0.14, 0.18, 0.22, 0.28, 0.22]
const AUDIO_RATE_VALS   = [44100.0, 44100.0, 44100.0, 44100.0, 44100.0, 44100.0, 43400.0]
var audio_sync_index: int = 3

@onready var btn_swap: Button = find_child("BtnSwapDisk", true, false)
var active_disk_num: int = 1 # Merkt sich, ob gerade Disk 1 oder Disk 2 im Laufwerk liegt
var last_adf_dir: String = "/home/timy/Amiga_Emu/godot_project/bin"
var selected_hdd_path: String = ""
var dialog_mode: String = "floppy"

const CONFIG_PATH = "user://settings.cfg"

const COLOR_HUD_GREEN := Color(0.5, 1.0, 0.5, 1.0)    # Exakt wie beim aktiven JoyPort

# AudioStreamPlayer
@onready var audio_player: AudioStreamPlayer = find_child("AudioStreamPlayer", true, false)
var audio_playback: AudioStreamGeneratorPlayback = null

# Stufe 0 ("default") gibt dem Amiga 500 exakt seine klassischen 512 KB Chip + 512 KB Slow RAM!
const CHIP_LABELS = ["512 KB", "1 MB", "1.5 MB", "2 MB", "4 MB", "8 MB"]
const CHIP_CORE_VALS = ["1", "2", "3", "4", "8", "16"]

# Jetzt wieder in logischer Reihenfolge: 0 = Aus, 1 = 512 KB (A500 Standard), 2 = 1 MB, 3 = 1.8 MB
const SLOW_LABELS = ["Kein Slow RAM", "512 KB (Standard)", "1 MB", "1.8 MB"]
const SLOW_CORE_VALS = ["none", "default", "1MB", "1.8MB"]

const Z2_LABELS = ["Kein Z2 Fast", "2 MB", "4 MB", "8 MB"]
const Z2_CORE_VALS = ["none", "2MB", "4MB", "8MB"]

const Z3_LABELS = ["Kein Z3 Fast", "16 MB", "32 MB", "64 MB"]
const Z3_CORE_VALS = ["none", "16MB", "32MB", "64MB"]

const OVERSCAN_LABELS = ["Kein Overscan", "Standard", "Maximal", "Vollbild"]
const OVERSCAN_CORE_VALS = ["none", "standard", "max", "auto"]

const FLOPPY_LABELS = ["100% (Original)", "200%", "400%", "800%", "Turbo"]
const FLOPPY_CORE_VALS = ["100", "200", "400", "800", "0"]

var selected_adf_path: String = ""
var amiga_image: Image
var amiga_texture: ImageTexture
var last_width: int = 0
var last_height: int = 0

func _ready() -> void:
	screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	amiga_image = Image.create_empty(720, 540, false, Image.FORMAT_RGBA8)
	amiga_texture = ImageTexture.create_from_image(amiga_image)
	screen.texture = amiga_texture
	
	# Pfade für deinen C++-Core fest hinterlegen
	if emulator and emulator.has_method("set_core_path"):
		var paths := _setup_platform_paths()
		emulator.set_core_path(paths["core"])
		emulator.set_system_dir(paths["sys"])
	else:
		printerr("[main.gd] FEHLER: AmigaEmulator-Node nicht verfügbar!")

	if audio_player:
		if audio_player.stream is AudioStreamGenerator:
			var gen := audio_player.stream as AudioStreamGenerator
			gen.mix_rate = 48000.0
			gen.buffer_length = 0.15
		audio_player.play()
		audio_playback = audio_player.get_stream_playback()

	# LED-Statusleiste live umschalten (ohne Neustart)
	if opt_statusbar:
		opt_statusbar.item_selected.connect(func(_idx): _apply_core_settings())

	# Lautstärke-Regler verbinden & gespeicherten Wert laden
	if slider_volume:
		slider_volume.value_changed.connect(_on_volume_changed)

	if slider_floppy_vol:
		slider_floppy_vol.value_changed.connect(_on_floppy_volume_changed)

	if slider_audio_sync:
		slider_audio_sync.value = audio_sync_index
		slider_audio_sync.value_changed.connect(_on_audio_sync_changed)
	if lbl_audio_sync:
		lbl_audio_sync.text = "Audio-Puffer: " + AUDIO_SYNC_LABELS[audio_sync_index]
	_apply_audio_sync_setting()

	# 1. Festplatten-Button (WHDLoad / HDF)
	if btn_load_hdd:
		btn_load_hdd.pressed.connect(func():
			dialog_mode = "hdd"
			_open_file_picker()
		)

	if restart_dialog:
		# Klick auf "Neu starten" (OK-Button)
		restart_dialog.confirmed.connect(_do_full_restart)
		# Klick auf "Nur zurück ins Spiel" (Abbrechen-Button)
		restart_dialog.canceled.connect(func(): settings_canvas.visible = false)

	if btn_eject:
		btn_eject.pressed.connect(_on_eject_disk_pressed)

	if opt_cpu_speed:
		opt_cpu_speed.item_selected.connect(func(_idx): _apply_core_settings())

	if btn_add_kickrom:
		btn_add_kickrom.pressed.connect(_open_kickrom_importer)
	call_deferred("_check_kickroms_and_warn")

#für Live-Umschaltung im Spiel:
	if opt_crop:
		opt_crop.item_selected.connect(func(_idx):
			_apply_core_settings()
			_save_settings()
)

	_load_settings()
	_load_game_profiles()

	# Tabs verbinden (exakt passend zur Reihenfolge in deinem TabContainer!)
	btn_cpu.pressed.connect(func(): tabs.current_tab = 0)
	btn_bios.pressed.connect(func(): tabs.current_tab = 1)
	btn_ram.pressed.connect(func(): tabs.current_tab = 2)
	btn_display.pressed.connect(func(): tabs.current_tab = 3)
	if btn_hdd:
		btn_hdd.pressed.connect(func(): tabs.current_tab = 4)
	if btn_floppy:
		btn_floppy.pressed.connect(func(): tabs.current_tab = 5)
	if btn_lautstaerke:
		btn_lautstaerke.pressed.connect(func(): tabs.current_tab = 6)

	# Regler-Signale verbinden
	slider_chip.value_changed.connect(func(v): lbl_chip.text = "Chip RAM: " + CHIP_LABELS[clampi(int(v), 0, 5)])
	slider_slow.value_changed.connect(func(v): lbl_slow.text = "Slow RAM: " + SLOW_LABELS[clampi(int(v), 0, 3)])
	slider_z2.value_changed.connect(func(v): lbl_z2.text = "Z2 Fast RAM: " + Z2_LABELS[clampi(int(v), 0, 3)])
	slider_z3.value_changed.connect(func(v): lbl_z3.text = "Z3 Fast RAM: " + Z3_LABELS[clampi(int(v), 0, 3)])
	slider_overscan.value_changed.connect(func(v): lbl_overscan.text = "Overscan: " + OVERSCAN_LABELS[clampi(int(v), 0, 3)])
	speed_slider.value_changed.connect(func(v): speed_label.text = FLOPPY_LABELS[clampi(int(v), 0, 4)])
	
	# Startwerte der Labels einmalig setzen
	slider_chip.value_changed.emit(slider_chip.value)
	slider_slow.value_changed.emit(slider_slow.value)
	slider_z2.value_changed.emit(slider_z2.value)
	slider_z3.value_changed.emit(slider_z3.value)
	slider_overscan.value_changed.emit(slider_overscan.value)
	speed_slider.value_changed.emit(speed_slider.value)
	
	# 2. Alle 4 Disketten-Buttons prüfen und mit dem FileDialog verbinden
	for i in range(4):
		if df_buttons[i]:
			df_buttons[i].pressed.connect(func():
				dialog_mode = "floppy"
				active_drive_dialog = i
				_open_file_picker()
			)
			
	# 3. FileDialog für Android & Linux einrichten
	if file_dialog:
		file_dialog.root_subfolder = ""
		file_dialog.access = FileDialog.ACCESS_FILESYSTEM
		if OS.get_name() == "Android":
			file_dialog.use_native_dialog = true
			OS.request_permissions()
			last_adf_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		else:
			file_dialog.use_native_dialog = false
		file_dialog.file_selected.connect(_on_disk_selected)
		_translate_file_dialog_to_german(file_dialog)

	if btn_swap:
		btn_swap.pressed.connect(_on_swap_disk_pressed)
		
	# Start-Button verbinden
	btn_start.pressed.connect(_on_start_pressed)
	settings_canvas.visible = true

	# Ab dem 2. Start (sobald ein Spiele-Ordner gewählt wurde) direkt den Cover-Launcher öffnen!
	if launcher_canvas:
		if games_folder_path != "" and DirAccess.dir_exists_absolute(games_folder_path):
			settings_canvas.visible = false
			launcher_canvas.visible = true
			call_deferred("_scan_games_folder", games_folder_path)
		else:
			launcher_canvas.visible = false
	get_viewport().size_changed.connect(_update_launcher_grid_columns)

	if launcher_grid:
		launcher_grid.resized.connect(_update_launcher_grid_columns)
		call_deferred("_update_launcher_grid_columns")

	if hud_btn_launcher and launcher_canvas:
		hud_btn_launcher.focus_mode = Control.FOCUS_NONE
		hud_btn_launcher.pressed.connect(func():
			launcher_canvas.visible = !launcher_canvas.visible
			if launcher_canvas.visible:
				settings_canvas.visible = false
				if virtual_kbd:
					virtual_kbd.visible = false
				if virtual_pad:
					virtual_pad.visible = false
				if games_folder_path != "" and launcher_grid and launcher_grid.get_child_count() == 0:
					_scan_games_folder(games_folder_path)
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

	if btn_launcher_dir:
		btn_launcher_dir.pressed.connect(_on_select_games_dir_pressed)

	if btn_launcher_settings and launcher_canvas:
		btn_launcher_settings.pressed.connect(func():
			launcher_canvas.visible = false
			settings_canvas.visible = true
			btn_start.text = "Weiter / Übernehmen"
		)

	if btn_launcher_close and launcher_canvas:
		btn_launcher_close.pressed.connect(func():
			launcher_canvas.visible = false
		)

	if launcher_search and launcher_grid:
		launcher_search.text_changed.connect(func(filter_txt: String):
			var q: String = filter_txt.to_lower().strip_edges()
			for card in launcher_grid.get_children():
				if card is Control:
					var title_meta: String = str(card.get_meta("game_title", "")).to_lower()
					card.visible = (q == "" or title_meta.contains(q))
		)

	if launcher_grid:
		var l_scroll := launcher_grid.find_parent("*Scroll*") as ScrollContainer
		if not l_scroll and launcher_grid.get_parent() and launcher_grid.get_parent().get_parent() is ScrollContainer:
			l_scroll = launcher_grid.get_parent().get_parent() as ScrollContainer
		if l_scroll:
			l_scroll.scroll_deadzone = 18
			l_scroll.gui_input.connect(func(ev: InputEvent):
				if ev is InputEventScreenDrag:
					l_scroll.scroll_vertical -= int(ev.relative.y)
			)

			var v_bar: VScrollBar = l_scroll.get_v_scroll_bar()
			if v_bar:
				v_bar.custom_minimum_size.x = 32
				var sb_bg := StyleBoxFlat.new()
				sb_bg.bg_color = Color("#07283b")
				sb_bg.set_corner_radius_all(8)
				sb_bg.content_margin_left = 14
				sb_bg.content_margin_right = 14
				v_bar.add_theme_stylebox_override("scroll", sb_bg)

				var sb_grabber := StyleBoxFlat.new()
				sb_grabber.bg_color = Color("#5bc0eb")
				sb_grabber.set_corner_radius_all(8)
				v_bar.add_theme_stylebox_override("grabber", sb_grabber)

				var sb_highlight := sb_grabber.duplicate()
				sb_highlight.bg_color = Color("#ff9f1c")
				v_bar.add_theme_stylebox_override("grabber_highlight", sb_highlight)
				v_bar.add_theme_stylebox_override("grabber_pressed", sb_highlight)

	if virtual_kbd:
		virtual_kbd.visible = false
		virtual_kbd.key_pressed_virtual.connect(_on_virtual_key_event)
		virtual_kbd.close_requested.connect(func(): virtual_kbd.visible = false)

	if virtual_pad:
		virtual_pad.visible = false
		virtual_pad.gamepad_key_event.connect(_on_virtual_key_event)
		virtual_pad.close_requested.connect(func(): virtual_pad.visible = false)

	# 1. Seitenleisten-Button "Touch & Tastatur" (BtnToggleGamepad) öffnet die Seite PageToggleGamepad
	var btn_side_touch: Button = find_child("BtnToggleGamepad", true, false)
	if not btn_side_touch:
		btn_side_touch = find_child("BtnTabGamepad", true, false)
	var page_touch := find_child("PageToggleGamepad", true, false)

	if btn_side_touch and tabs and page_touch:
		btn_side_touch.pressed.connect(func():
			tabs.current_tab = page_touch.get_index()
		)
	else:
		printerr("[FEHLER] Touch-Tab nicht gefunden! Button=", btn_side_touch, " Page=", page_touch)

	# 2. Button "Touch Knöpfe Ein/Aus" (TouchGamepad) auf der Seite
	if btn_touch_gamepad and virtual_pad:
		btn_touch_gamepad.pressed.connect(func():
			virtual_pad.visible = !virtual_pad.visible
			if virtual_pad.visible and virtual_kbd:
				virtual_kbd.visible = false
			settings_canvas.visible = false
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

	# 3. Button "Touch Knöpfe verschieben..." (BtnEditTouchLayout) + Banner-Buttons
	var touch_banner: CanvasLayer = find_child("TouchEditBanner", true, false)
	var btn_gp_reset: Button = find_child("BtnTouchReset", true, false)
	var btn_gp_done: Button = find_child("BtnTouchDone", true, false)

	if touch_banner:
		touch_banner.visible = false

	if btn_edit_touch_layout and virtual_pad:
		btn_edit_touch_layout.pressed.connect(func():
			settings_canvas.visible = false
			if virtual_kbd:
				virtual_kbd.visible = false
			if touch_banner:
				touch_banner.visible = true
			virtual_pad.set_edit_mode(true)
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

	if btn_gp_reset and virtual_pad:
		btn_gp_reset.pressed.connect(func():
			virtual_pad.reset_layout()
		)

	if btn_gp_done and virtual_pad:
		btn_gp_done.pressed.connect(func():
			if touch_banner:
				touch_banner.visible = false
			virtual_pad.set_edit_mode(false)
		)

	# 4. Button "Virtuelle Tastatur Ein/Aus" (BtnTouchKeyboard) auf der Seite
	var btn_kbd_onoff: Button = find_child("BtnTouchKeyboard", true, false)
	if btn_kbd_onoff and virtual_kbd:
		btn_kbd_onoff.pressed.connect(func():
			virtual_kbd.visible = !virtual_kbd.visible
			if virtual_kbd.visible and virtual_pad:
				virtual_pad.visible = false
			settings_canvas.visible = false
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

	# Immer sichtbare Schnellzugriff-Knöpfe (Menü, Tastatur, Gamepad) oben im Spiel
	var hud_menu: Button = find_child("HudBtnMenu", true, false)
	var hud_kbd: Button = find_child("HudBtnKeyboard", true, false)
	var hud_pad: Button = find_child("HudBtnGamepad", true, false)
	
	# Positioniert die Leiste automatisch sauber oben mittig am Bildschirmrand
	if hud_menu and hud_menu.get_parent() is Control:
		var bar := hud_menu.get_parent() as Control
		bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
		bar.offset_top = 8
		bar.offset_bottom = 42
		
	if hud_menu:
		hud_menu.focus_mode = Control.FOCUS_NONE
		hud_menu.pressed.connect(func():
			if virtual_kbd:
				virtual_kbd.visible = false
			if virtual_pad:
				virtual_pad.visible = false
			if launcher_canvas:
				launcher_canvas.visible = false
			settings_canvas.visible = !settings_canvas.visible
			if settings_canvas.visible:
				btn_start.text = "Weiter / Übernehmen"
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)
		
	if hud_kbd and virtual_kbd:
		hud_kbd.focus_mode = Control.FOCUS_NONE
		hud_kbd.pressed.connect(func():
			var neuer_status: bool = not virtual_kbd.visible
			virtual_kbd.visible = neuer_status
			if neuer_status and virtual_pad:
				virtual_pad.visible = false
			settings_canvas.visible = false
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)
		
	if hud_pad and virtual_pad:
		hud_pad.focus_mode = Control.FOCUS_NONE
		hud_pad.pressed.connect(func():
			var neuer_status: bool = not virtual_pad.visible
			virtual_pad.visible = neuer_status
			if neuer_status and virtual_kbd:
				virtual_kbd.visible = false
			settings_canvas.visible = false
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)
	if btn_quit:
		btn_quit.pressed.connect(_on_quit_pressed)

	var hud_port: Button = find_child("HudBtnJoyPort", true, false)
	if hud_port:
		hud_port.pressed.connect(_on_hud_joy_port_pressed)

	touch_mouse_enabled = (OS.get_name() != "Android")
	if emulator and emulator.has_method("set_mouse_enabled"):
		emulator.set_mouse_enabled(touch_mouse_enabled)

	var hud_mouse: Button = find_child("HudBtnMouse", true, false)
	if hud_mouse:
		hud_mouse.focus_mode = Control.FOCUS_NONE
		hud_mouse.modulate = Color(0.5, 1.0, 0.5, 1.0) if touch_mouse_enabled else Color(1, 1, 1, 1)
		hud_mouse.pressed.connect(_on_hud_mouse_pressed)

	if mouse_buttons_canvas:
		mouse_buttons_canvas.visible = touch_mouse_enabled and (OS.get_name() == "Android")
		var btns := mouse_buttons_canvas.find_children("*", "TouchScreenButton", true, false)
		# Immer nach X-Position sortieren: kleineres X = links (L), größeres X = rechts (R)!
		btns.sort_custom(func(a: Node, b: Node) -> bool:
			return (a as Node2D).global_position.x < (b as Node2D).global_position.x
		)
		if btns.size() >= 1:
			touch_btn_left = btns[0] as TouchScreenButton
			touch_btn_left.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
			touch_btn_left.pressed.connect(_on_touch_mouse_left_pressed)
			touch_btn_left.released.connect(_on_touch_mouse_left_released)
		if btns.size() >= 2:
			touch_btn_right = btns[1] as TouchScreenButton
			touch_btn_right.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
			touch_btn_right.pressed.connect(_on_touch_mouse_right_pressed)
			touch_btn_right.released.connect(_on_touch_mouse_right_released)

	var btn_save := find_child("HudBtnSave", true, false) as BaseButton
	if btn_save:
		btn_save.focus_mode = Control.FOCUS_NONE
		btn_save.pressed.connect(func():
			_on_quick_save_pressed()
			btn_save.modulate = Color(0.5, 1.0, 0.5, 1.0)
			await get_tree().create_timer(0.25).timeout
			btn_save.modulate = Color(1, 1, 1, 1)
		)

	var btn_load := find_child("HudBtnLoad", true, false) as BaseButton
	if btn_load:
		btn_load.focus_mode = Control.FOCUS_NONE
		btn_load.pressed.connect(func():
			_on_quick_load_pressed()
			btn_load.modulate = Color(0.5, 1.0, 0.5, 1.0)
			await get_tree().create_timer(0.25).timeout
			btn_load.modulate = Color(1, 1, 1, 1)
		)

	var btn_hud_toggle: Button = find_child("BtnHudToggle", true, false)
	var quick_hud: CanvasLayer = find_child("QuickHudCanvas", true, false)
	if btn_hud_toggle and quick_hud:
		btn_hud_toggle.focus_mode = Control.FOCUS_NONE
		btn_hud_toggle.pressed.connect(func():
			quick_hud.visible = !quick_hud.visible
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

	if btn_hud_toggle:
		btn_hud_toggle.focus_mode = Control.FOCUS_NONE
		btn_hud_toggle.pressed.connect(func():
			var hud_vbox := btn_hud_toggle.get_parent()
			if hud_vbox:
				# Prüfe aktuellen Zustand anhand des nächsten Buttons
				var next_visible := true
				for child in hud_vbox.get_children():
					if child != btn_hud_toggle and child is CanvasItem:
						next_visible = not (child as CanvasItem).visible
						break
				for child in hud_vbox.get_children():
					if child != btn_hud_toggle and child is CanvasItem:
						(child as CanvasItem).visible = next_visible
				btn_hud_toggle.modulate = Color(1, 1, 1, 1.0) if next_visible else Color(0.75, 0.9, 1.0, 0.55)
		)

	# Launcher-Tab-Button in der Seitenleiste öffnet jetzt direkt den neuen LauncherCanvas
	if btn_tab_games and launcher_canvas:
		btn_tab_games.pressed.connect(func():
			settings_canvas.visible = false
			launcher_canvas.visible = true
			if games_folder_path != "" and launcher_grid and launcher_grid.get_child_count() == 0:
				_scan_games_folder(games_folder_path)
		)

	if btn_select_games_dir:
		btn_select_games_dir.pressed.connect(_on_select_games_dir_pressed)
	var hud_exit: Button = find_child("HudBtnExit", true, false)

	if hud_exit:
		hud_exit.focus_mode = Control.FOCUS_NONE
		var exit_confirm := ConfirmationDialog.new()
		exit_confirm.title = "Emulator beenden"
		exit_confirm.dialog_text = "Möchtest du RetroA-Classic wirklich beenden?"
		exit_confirm.ok_button_text = "Beenden"
		exit_confirm.cancel_button_text = "Abbrechen"
		add_child(exit_confirm)

		exit_confirm.confirmed.connect(func():
			_save_settings()
			if emulator and emulator.has_method("stop_emulator"):
				emulator.stop_emulator()
			get_tree().quit()
		)

		hud_exit.pressed.connect(func():
			exit_confirm.popup_centered()
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
		)

func _on_disk_selected(path: String) -> void:
	var full_path: String = path
	if OS.get_name() == "Android":
		full_path = _resolve_android_file(path)
	else:
		full_path = ProjectSettings.globalize_path(path)
		last_adf_dir = full_path.get_base_dir()
	_save_settings()

	if full_path == "" or not FileAccess.file_exists(full_path):
		printerr("[Fehler] Datei existiert nicht unter: ", full_path)
		return

	# FALL A: WHDLoad (.lha) oder Festplatte (.hdf) wurde gewählt
	if dialog_mode == "hdd":
		selected_hdd_path = full_path
		if lbl_hdd:
			lbl_hdd.text = "Festplatte / WHDLoad: " + path.get_file()
		print("[GDScript] WHDLoad / HDD gewählt: ", path.get_file())
		return

	# FALL B: Normale Diskette (.adf) wurde gewählt -> WHDLoad-Pfad automatisch leeren
	selected_hdd_path = ""
	if lbl_hdd:
		lbl_hdd.text = "Festplatte / WHDLoad: [Leer]"

	disk_slots[active_drive_dialog] = full_path
	current_slot_index = active_drive_dialog
	_update_disk_labels()

	print("[GDScript] Disk ", active_drive_dialog + 1, " gespeichert: ", path.get_file())

	# Nur ins Laufwerk legen, wenn der Emulator wirklich schon läuft
	if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running():
		emulator.insert_disk(0, full_path)
		settings_canvas.visible = false

func _update_disk_labels() -> void:
	for i in range(4):
		if df_labels[i]:
			if disk_slots[i] == "":
				df_labels[i].text = "Disk " + str(i + 1) + ": [Leer]"
			else:
				var marker: String = " [AKTIV]" if i == current_slot_index else ""
				df_labels[i].text = "Disk " + str(i + 1) + ": " + disk_slots[i].get_file() + marker

# Fängt sowohl den Code-Namen als auch den Standard-Editor-Signalnamen ab:
func _on_reset_pressed() -> void:
	_on_btn_reset_pressed()

func _on_btn_reset_pressed() -> void:
	print("[GDScript] Reset-Button wurde geklickt!")
	if not emulator or not emulator.has_method("is_emulator_running") or not emulator.is_emulator_running():
		print("[GDScript] Emulator läuft noch nicht – Reset nicht möglich.")
		return
		
	if get_viewport().gui_get_focus_owner():
		get_viewport().gui_get_focus_owner().release_focus()
		
	# Führt einen sauberen Hardware-Neustart durch
	_do_full_restart()

func _on_start_pressed() -> void:
	print("[DEBUG] Start-Button angetippt! emulator = ", emulator)
	if launcher_canvas: launcher_canvas.visible = false
	if not emulator:
		return
	
	# Wenn der Emulator NOCH NICHT läuft -> Sofort ohne Nachfrage starten!
	if not emulator or not emulator.has_method("is_emulator_running") or not emulator.is_emulator_running():
		settings_canvas.visible = false
		if get_viewport().gui_get_focus_owner():
			get_viewport().gui_get_focus_owner().release_focus()
		emulator.set_process_input(true)
		
		_apply_core_settings()
		current_slot_index = 0
		_update_disk_labels()
		
		var start_medium: String = selected_hdd_path if selected_hdd_path != "" else disk_slots.front()
		emulator.start_emulator(start_medium)
		return
		
	# Wenn der Emulator SCHON LÄUFT -> Live-Optionen anwenden und fragen!
	_apply_core_settings()
	if restart_dialog:
		restart_dialog.popup_centered()
	else:
		settings_canvas.visible = false
		if get_viewport().gui_get_focus_owner():
			get_viewport().gui_get_focus_owner().release_focus()
	_auto_enable_touch_on_android()

func _do_full_restart() -> void:
	settings_canvas.visible = false
	if get_viewport().gui_get_focus_owner():
		get_viewport().gui_get_focus_owner().release_focus()
	if launcher_canvas: launcher_canvas.visible = false

	if not emulator:
		return
		
	print("[GDScript] Führe kompletten Neustart durch...")
	emulator.stop_emulator()
	await get_tree().process_frame
	await get_tree().process_frame
	
	emulator.set_process_input(true)
	_apply_core_settings()
	current_slot_index = 0
	_update_disk_labels()
	var start_medium: String = selected_hdd_path if selected_hdd_path != "" else disk_slots.front()
	emulator.start_emulator(start_medium)

func _apply_core_settings() -> void:
	var paths := _setup_platform_paths()
	emulator.set_core_path(paths["core"])
	emulator.set_system_dir(paths["sys"])
	
	# 1. Modell (0=A500, 1=A500+, 2=A600, 3=A1200)
	var modelle = ["A500", "A500+", "A600", "A1200"]
	var gewaehltes_modell = modelle[clampi(opt_cpu.selected, 0, 3)]
	
	# 2. BIOS / Kickstart (nutzt automatisch AROS-Fallback, falls gewählte Kickstart-Datei fehlt!)
	var bios_dateien = [
		"kick34005.A500",
		"kick37175.A500",
		"kick37350.A600",
		"kick39106.A1200",
		"kick40068.A1200"
	]
	var gewaehlte_datei: String = bios_dateien[clampi(opt_bios.selected, 0, bios_dateien.size() - 1)]
	var bios_vollpfad: String = paths["sys"].path_join(gewaehlte_datei)

	var has_kickstart: bool = FileAccess.file_exists(bios_vollpfad)
	if has_kickstart:
		emulator.set_core_option("puae_model", gewaehltes_modell)
		emulator.set_core_option("puae_kickstart", gewaehlte_datei)
	else:
		# Ohne Spiel / Diskette -> A500+ (Katze sofort ohne IDE-Delay)
		# Bei WHDLoad (.lha / .hdf) -> A1200 (68020 CPU für WHDLoad-Slaves!)
		var is_hdd_or_whd: bool = selected_hdd_path != ""
		var aros_modell: String = "A1200" if (gewaehltes_modell == "A1200" or is_hdd_or_whd) else "A500+"
		emulator.set_core_option("puae_model", aros_modell)
		emulator.set_core_option("puae_kickstart", "aros")
	# Numerische RAM-Werte für PUAE 5.x (Chip-RAM bis 8 MB Maximum)
	var chip_nums: Array[String] = ["1", "2", "3", "4", "8", "16"] # 512KB, 1MB, 1.5MB, 2MB, 4MB, 8MB
	var slow_nums: Array[String] = ["0", "1", "2", "3"]           # 0KB, 512KB, 1MB, 1.8MB
	var z2_nums: Array[String]   = ["0", "2", "4", "8"]           # 0MB, 2MB, 4MB, 8MB
	var z3_nums: Array[String]   = ["0", "8", "16", "32"]         # 0MB, 8MB, 16MB, 32MB

	var chip_val: String = chip_nums[clampi(int(slider_chip.value), 0, 5)] if slider_chip else "2"
	var slow_val: String = slow_nums[clampi(int(slider_slow.value), 0, 3)] if slider_slow else "0"
	var z2_val: String   = z2_nums[clampi(int(slider_z2.value), 0, 3)] if slider_z2 else "0"
	var z3_val: String   = z3_nums[clampi(int(slider_z3.value), 0, 3)] if slider_z3 else "0"

	if not has_kickstart:
		# Ausgebauter Amiga 600HD für AROS-Fallback & WHDLoad: 2 MB Chip-RAM ("4"), 0 Slow ("0") und mind. 4 MB Z2-Fast ("4")
		chip_val = "4"
		slow_val = "0"
		if z2_val == "0" or z2_val == "2":
			z2_val = "4"

	emulator.set_core_option("puae_chipmem_size", chip_val)
	emulator.set_core_option("puae_bogomem_size", slow_val)
	emulator.set_core_option("puae_fastmem_size", z2_val)
	emulator.set_core_option("puae_z3mem_size", z3_val)

	# 3. Grafik & Statusleiste
	var video_std = "PAL" if opt_pal_ntsc.selected == 0 else "NTSC"
	emulator.set_core_option("puae_video_standard", video_std)
	emulator.set_core_option("puae_overscan", OVERSCAN_CORE_VALS[clampi(int(slider_overscan.value), 0, 3)])
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if opt_filter.selected == 0 else CanvasItem.TEXTURE_FILTER_LINEAR
	
	if opt_statusbar:
		var pos_modes = ["disabled", "bottom", "top"]
		var gewaehlte_pos = pos_modes[clampi(opt_statusbar.selected, 0, 2)]
		emulator.set_core_option("puae_statusbar", gewaehlte_pos)
		emulator.set_core_option("puae_statusbar_startup", "disabled" if gewaehlte_pos == "disabled" else "enabled")
	
	# 4. Floppy-Geschwindigkeit & Laufwerk-Sound
	emulator.set_core_option("puae_floppy_speed", FLOPPY_CORE_VALS[clampi(int(speed_slider.value), 0, 4)])
	var floppy_vol: int = int(slider_floppy_vol.value) if slider_floppy_vol else 100
	emulator.set_core_option("puae_floppy_sound", str(100 - floppy_vol))
	emulator.set_core_option("puae_floppy_sound_type", "LOUD")
	emulator.set_core_option("puae_floppy_sound_empty_mute", "enabled")
	
	# 5. Eingabegeräte (Numpad = Joystick Port 1, Maus = Port 0)
	emulator.set_keys_as_keyboard(false)
	emulator.set_port0_joystick(true)

	# CPU-Geschwindigkeit / Multiplikator (0=Auto, 1=1x, 2=2x, 4=4x, 8=8x)
	if opt_cpu_speed:
		var cpu_mults = ["0", "1", "2", "4", "8"]
		var gewaehlter_mult = cpu_mults[clampi(opt_cpu_speed.selected, 0, 4)]
		emulator.set_core_option("puae_cpu_multiplier", gewaehlter_mult)

	# Live-Umschaltung im Spiel an PUAE-Core übergeben:
	if opt_crop:
		var crop_modes = ["disabled", "auto", "max"]
		emulator.set_core_option("puae_crop", crop_modes[clampi(opt_crop.selected, 0, 2)])
		
	# WHDLoad-Einstellungen an PUAE-Core übergeben
	var whd_enabled: String = "files" if (not chk_whdload or chk_whdload.button_pressed) else "disabled"
	var whd_wait: String = "enabled" if (chk_whd_buttonwait and chk_whd_buttonwait.button_pressed) else "disabled"
	emulator.set_core_option("puae_use_whdload", whd_enabled)
	emulator.set_core_option("puae_use_whdload_buttonwait", whd_wait)

	if emulator and emulator.has_method("set_core_option"):
		emulator.set_core_option("puae_sound_interpol", "none")
		emulator.set_core_option("puae_sound_filter", "off")
		if OS.get_name() == "Android":
			emulator.set_core_option("puae_video_resolution", "lores")
			emulator.set_core_option("puae_video_vresolution", "single")
			emulator.set_core_option("puae_cpu_compatibility", "normal")
			emulator.set_core_option("puae_collision_level", "playfields")
			emulator.set_core_option("puae_immediate_blits", "immediate")
			emulator.set_core_option("puae_floppy_sound", "0")

	# Alle aktuellen Menü-Einstellungen dauerhaft in settings.cfg sichern
	_save_settings()

func _input(event: InputEvent) -> void:
	if touch_mouse_enabled and emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running() and not settings_canvas.visible:
		if event is InputEventScreenTouch:
			if event.pressed:
				last_touch_mouse_pos = event.position
			return
		elif event is InputEventScreenDrag:
			var delta: Vector2 = event.position - last_touch_mouse_pos
			last_touch_mouse_pos = event.position
			if delta.length_squared() > 0.0:
				var mm := InputEventMouseMotion.new()
				mm.relative = delta * 1.4
				emulator.parse_input(mm)
			return
		elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
			emulator.parse_input(event)
			return

	# 1. Xbox-Guide-Taste (oder JOY_BUTTON_BACK für Select) öffnet/schließt das Menü wie F12
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_GUIDE:
		if virtual_kbd:
			virtual_kbd.visible = false
		settings_canvas.visible = !settings_canvas.visible
		if settings_canvas.visible:
			btn_start.text = "Weiter / Übernehmen"
		if get_viewport().gui_get_focus_owner():
			get_viewport().gui_get_focus_owner().release_focus()
		get_viewport().set_input_as_handled()
		return

	# 2. Echten Gamecontroller (Xbox, PS, 8BitDo usw.) direkt an C++ weiterleiten
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running() and not settings_canvas.visible:
			emulator.parse_input(event)
			get_viewport().set_input_as_handled()
		return

	# WICHTIG: Alle übrigen Maus-/Touch-Events hier abbrechen, bevor get_keycode() aufgerufen wird!
	if not (event is InputEventKey):
		return

	if event.is_pressed() and not event.is_echo():
		var code: int = event.get_keycode()
		
		# Menü mit F12 öffnen/schließen
		if code == KEY_F12:
			if virtual_kbd:
				virtual_kbd.visible = false
			settings_canvas.visible = !settings_canvas.visible
			if settings_canvas.visible:
				btn_start.text = "Weiter / Übernehmen"
			if get_viewport().gui_get_focus_owner():
				get_viewport().gui_get_focus_owner().release_focus()
			get_viewport().set_input_as_handled()
			return
			
		# LED-Statusleiste mit F11 durchschalten
		if code == KEY_F11 and opt_statusbar:
			opt_statusbar.selected = (opt_statusbar.selected + 1) % 3
			_apply_core_settings()
			get_viewport().set_input_as_handled()
			return
			
		# Hardware-Reset mit Pause
		if code == KEY_PAUSE:
			_on_btn_reset_pressed()
			get_viewport().set_input_as_handled()
			return
			
		# Nächste Diskette mit Bild-Ab (PageDown)
		if code == KEY_PAGEDOWN:
			_on_swap_disk_pressed()
			get_viewport().set_input_as_handled()
			return
			
		# Vollbild umschalten mit Bild-Auf (PageUp)
		if code == KEY_PAGEUP:
			_toggle_fullscreen()
			get_viewport().set_input_as_handled()
			return
	# Alle anderen Tasten (inklusive ESC!) gehen jetzt direkt an den Amiga weiter
	if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running() and not settings_canvas.visible:
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
			emulator.parse_input(event)

var _skip_video_frame: bool = false

func _process(_delta: float) -> void:
	if not emulator or not emulator.has_method("is_emulator_running") or not emulator.is_emulator_running():
		return

	if settings_canvas.visible:
		return

	if not audio_playback:
		emulator.update_emulator()
		return

	# 1. Zuerst alle bereits fertigen Audio-Frames aus C++ in Godots Audiopuffer schieben
	var avail: int = audio_playback.get_frames_available()
	if avail > 0:
		var frames: PackedVector2Array = emulator.pop_audio_frames(avail)
		if frames.size() > 0:
			audio_playback.push_buffer(frames)

	# 2. Der echte Audiopuffer gibt den Takt vor!
	# Ein PAL-Frame (50 Hz) erzeugt bei 44100 Hz exakt 882 Audio-Frames.
	# Solange mindestens 1000 Frames Platz im Puffer sind, darf der Emulator 1 Frame rechnen!
	avail = audio_playback.get_frames_available()
	if avail >= 1000:
		emulator.update_emulator()
		var new_frames: PackedVector2Array = emulator.pop_audio_frames(avail)
		if new_frames.size() > 0:
			audio_playback.push_buffer(new_frames)
	else:
		# Puffer ist gut gefüllt -> nichts rechnen, nichts überlaufen lassen!
		return

	# 3. Bild aktualisieren (auf Android optional nur jedes 2. Bild für maximale Luft)
	if OS.get_name() == "Android":
		_skip_video_frame = not _skip_video_frame
		if _skip_video_frame:
			return

	var frame_data: PackedByteArray = emulator.get_frame_buffer()
	if frame_data.is_empty():
		return

	var w: int = emulator.get_emulator_width()
	var h: int = emulator.get_emulator_height()

	if w <= 0 or h <= 0 or frame_data.size() != (w * h * 4):
		return

	if w != last_width or h != last_height:
		amiga_image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		amiga_texture = ImageTexture.create_from_image(amiga_image)
		screen.texture = amiga_texture
		last_width = w
		last_height = h

	amiga_image.set_data(w, h, false, Image.FORMAT_RGBA8, frame_data)
	amiga_texture.update(amiga_image)

func _on_volume_changed(val: float) -> void:
	var prozent: int = int(val)
	if lbl_volume:
		lbl_volume.text = "Lautstärke: " + str(prozent) + "%"
	
	if audio_player:
		if prozent <= 0:
			audio_player.volume_db = -80.0
		else:
			audio_player.volume_db = linear_to_db(prozent / 100.0)
			
	_save_settings()

func _on_floppy_volume_changed(val: float) -> void:
	var prozent: int = int(val)
	if lbl_floppy_vol:
		if prozent <= 0:
			lbl_floppy_vol.text = "Laufwerk-Klackern: Aus"
		else:
			lbl_floppy_vol.text = "Laufwerk-Klackern: " + str(prozent) + "%"
			
	if emulator and emulator.has_method("set_core_option"):
		var puae_inverted_vol: int = 100 - prozent
		emulator.set_core_option("puae_floppy_sound", str(puae_inverted_vol))
		emulator.set_core_option("puae_floppy_sound_type", "LOUD")
		
	_save_settings()

func _save_settings() -> void:
	var config = ConfigFile.new()
	
	# Audio
	config.set_value("Audio", "volume", int(slider_volume.value) if slider_volume else 100)
	config.set_value("Audio", "floppy_volume", int(slider_floppy_vol.value) if slider_floppy_vol else 100)
	config.set_value("Audio", "sync_index", int(slider_audio_sync.value) if slider_audio_sync else audio_sync_index)

	# Pfade
	config.set_value("Paths", "last_adf_dir", last_adf_dir)
	config.set_value("Paths", "games_folder", games_folder_path)

	# Hardware & CPU
	if opt_cpu: config.set_value("Hardware", "cpu_model", opt_cpu.selected)
	if opt_cpu_speed: config.set_value("Hardware", "cpu_speed", opt_cpu_speed.selected)
	if opt_bios: config.set_value("Hardware", "bios", opt_bios.selected)
	if slider_chip: config.set_value("Hardware", "ram_chip", slider_chip.value)
	if slider_slow: config.set_value("Hardware", "ram_slow", slider_slow.value)
	if slider_z2: config.set_value("Hardware", "ram_z2", slider_z2.value)
	if slider_z3: config.set_value("Hardware", "ram_z3", slider_z3.value)
	
	# Display & Floppy & WHDLoad
	if opt_pal_ntsc: config.set_value("Display", "pal_ntsc", opt_pal_ntsc.selected)
	if opt_filter: config.set_value("Display", "filter", opt_filter.selected)
	if slider_overscan: config.set_value("Display", "overscan", slider_overscan.value)
	if opt_statusbar: config.set_value("Display", "statusbar", opt_statusbar.selected)
	if opt_crop: config.set_value("Display", "crop", opt_crop.selected)
	if speed_slider: config.set_value("Floppy", "speed", speed_slider.value)
	if chk_whdload: config.set_value("WHDLoad", "enabled", chk_whdload.button_pressed)
	if chk_whd_buttonwait: config.set_value("WHDLoad", "buttonwait", chk_whd_buttonwait.button_pressed)
	
	config.save(CONFIG_PATH)

func _load_settings() -> void:
	var config = ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		_on_volume_changed(100)
		_on_floppy_volume_changed(100)
		_on_audio_sync_changed(3)
		return
		
	# Audio laden
	var saved_vol: int = config.get_value("Audio", "volume", 100)
	var saved_floppy: int = config.get_value("Audio", "floppy_volume", 100)
	var saved_sync: int = config.get_value("Audio", "sync_index", 3)
	if slider_volume: slider_volume.value = saved_vol
	if slider_floppy_vol: slider_floppy_vol.value = saved_floppy
	if slider_audio_sync: slider_audio_sync.value = saved_sync
	_on_volume_changed(saved_vol)
	_on_floppy_volume_changed(saved_floppy)
	_on_audio_sync_changed(saved_sync)
	
	# Pfade laden
	last_adf_dir = config.get_value("Paths", "last_adf_dir", "/home/timy/Amiga_Emu/godot_project/bin")

	games_folder_path = config.get_value("Paths", "games_folder", "")
	if games_folder_path != "":
		_scan_games_folder(games_folder_path)

	# Hardware & CPU laden
	if opt_cpu: opt_cpu.selected = config.get_value("Hardware", "cpu_model", 0)
	if opt_cpu_speed: opt_cpu_speed.selected = config.get_value("Hardware", "cpu_speed", 0)
	if opt_bios: opt_bios.selected = config.get_value("Hardware", "bios", 0)
	if slider_chip: slider_chip.value = config.get_value("Hardware", "ram_chip", 0)
	if slider_slow: slider_slow.value = config.get_value("Hardware", "ram_slow", 1)
	if slider_z2: slider_z2.value = config.get_value("Hardware", "ram_z2", 0)
	if slider_z3: slider_z3.value = config.get_value("Hardware", "ram_z3", 0)
	
	# Display & Floppy & WHDLoad laden
	if opt_pal_ntsc: opt_pal_ntsc.selected = config.get_value("Display", "pal_ntsc", 0)
	if opt_filter: opt_filter.selected = config.get_value("Display", "filter", 0)
	if slider_overscan: slider_overscan.value = config.get_value("Display", "overscan", 0)
	if opt_statusbar: opt_statusbar.selected = config.get_value("Display", "statusbar", 1)
	if opt_crop: opt_crop.selected = config.get_value("Display", "crop", 0)
	if speed_slider: speed_slider.value = config.get_value("Floppy", "speed", 0)
	if chk_whdload: chk_whdload.button_pressed = config.get_value("WHDLoad", "enabled", true)
	if chk_whd_buttonwait: chk_whd_buttonwait.button_pressed = config.get_value("WHDLoad", "buttonwait", false)

func _on_swap_disk_pressed() -> void:
	if not emulator or not emulator.has_method("is_emulator_running") or not emulator.is_emulator_running():
		print("[GDScript] Emulator läuft noch nicht.")
		return
		
	for i in range(1, 5):
		var next_idx: int = (current_slot_index + i) % 4
		if disk_slots[next_idx] != "":
			current_slot_index = next_idx
			_update_disk_labels()
			settings_canvas.visible = false
			
			print("[GDScript] Werfe aktuelle Diskette aus...")
			emulator.eject_disk(0)
			
			# 1.2 Sekunden warten, damit auch langsame CIA-Abfragen den Auswurf sicher erkennen!
			await get_tree().create_timer(1.2).timeout
			
			print("[GDScript] Lege Disk ", next_idx + 1, " ein: ", disk_slots[next_idx].get_file())
			emulator.insert_disk(0, disk_slots[next_idx])
			return
			
	print("[GDScript] Keine weitere Diskette in den Slots 1-4 eingelegt!")

func _on_eject_disk_pressed() -> void:
	print("[GDScript] Auswerfen-Button gedrückt!")
	
	# Aktiven Slot in der Liste leeren und Labels aktualisieren
	disk_slots[current_slot_index] = ""
	_update_disk_labels()
	
	# Wenn der Emulator läuft, auch physisch im Core auswerfen
	if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running():
		emulator.eject_disk(0)
		print("[GDScript] Diskette aus DF0 ausgeworfen.")
		settings_canvas.visible = false

func _toggle_fullscreen() -> void:
	var win := get_window()
	if win.mode == Window.MODE_FULLSCREEN or win.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		win.mode = Window.MODE_WINDOWED
	else:
		win.mode = Window.MODE_FULLSCREEN

func _on_virtual_key_event(keycode: Key, is_pressed: bool) -> void:
	if not emulator or not emulator.has_method("is_emulator_running") or not emulator.is_emulator_running():
		return
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = is_pressed
	emulator.parse_input(ev)

func _setup_platform_paths() -> Dictionary:
	if OS.get_name() == "Android":
		var bios_target: String = "user://bios"
		DirAccess.make_dir_recursive_absolute(bios_target)
		var roms: Array[String] = [
			"kick34005.A500",
			"kick37175.A500",
			"kick37350.A600",
			"kick39106.A1200",
			"kick40068.A1200"
		]
		for rom: String in roms:
			var src: String = "res://bin/" + rom
			var dst: String = bios_target + "/" + rom
			if FileAccess.file_exists(src) and not FileAccess.file_exists(dst):
				var bytes: PackedByteArray = FileAccess.get_file_as_bytes(src)
				var f := FileAccess.open(dst, FileAccess.WRITE)
				if f:
					f.store_buffer(bytes)

		return {
			"core": "libpuae_libretro_android.so",
			"sys": ProjectSettings.globalize_path(bios_target)
		}
	else:
		var is_win: bool = OS.get_name() == "Windows"
		var core_file: String = "puae_libretro.dll" if is_win else "puae_libretro.so"
		if OS.has_feature("editor"):
			return {
				"core": ProjectSettings.globalize_path("res://bin/" + core_file),
				"sys": ProjectSettings.globalize_path("res://bin")
			}
		else:
			var exe_dir: String = OS.get_executable_path().get_base_dir()
			var core_path: String = exe_dir.path_join(core_file)
			if not FileAccess.file_exists(core_path):
				core_path = exe_dir.path_join("bin").path_join(core_file)
			return {
				"core": core_path,
				"sys": exe_dir.path_join("bin")
			}

func _open_file_picker() -> void:
	if not file_dialog:
		return
	if OS.get_name() == "Android":
		file_dialog.use_native_dialog = true
		file_dialog.access = FileDialog.ACCESS_FILESYSTEM
		file_dialog.popup_centered()
	else:
		file_dialog.use_native_dialog = false
		file_dialog.current_dir = last_adf_dir
		file_dialog.popup_centered()

func _resolve_android_file(uri_or_path: String) -> String:
	# 1. URL-kodierte Zeichen (%3A -> :, %2F -> /) auflösen
	var decoded: String = uri_or_path.uri_decode()
	
	# 2. Sauberen Dateinamen extrahieren (z. B. "turrican2.adf")
	var file_name: String = decoded.get_file()
	if file_name == "":
		file_name = "disk_temp.adf"
		
	var target_dir: String = "user://disks"
	DirAccess.make_dir_recursive_absolute(target_dir)
	var target_path: String = target_dir + "/" + file_name
	
	# 3. Erst versuchen über Godot FileAccess direkt zu lesen (unterstützt content://)
	if FileAccess.file_exists(uri_or_path):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(uri_or_path)
		if bytes.size() > 0:
			var out := FileAccess.open(target_path, FileAccess.WRITE)
			if out:
				out.store_buffer(bytes)
				return ProjectSettings.globalize_path(target_path)
				
	# 4. Fallback: "primary:Download/..." direkt in "/storage/emulated/0/Download/..." umwandeln
	if decoded.begins_with("primary:"):
		var real_ext_path: String = "/storage/emulated/0/" + decoded.trim_prefix("primary:")
		if FileAccess.file_exists(real_ext_path):
			return real_ext_path
			
	return uri_or_path

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if settings_canvas and not settings_canvas.visible:
			settings_canvas.visible = true

func _on_quit_pressed() -> void:
	_save_settings()
	if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running():
		emulator.stop_emulator()
	get_tree().quit()

func _on_hud_joy_port_pressed() -> void:
	is_joy_port_1 = not is_joy_port_1
	
	# 1. Im C++-Core Port 0 (Mausport) als 2. Joystick aktivieren/deaktivieren
	if emulator and emulator.has_method("set_port0_joystick"):
		emulator.set_port0_joystick(is_joy_port_1)
		
	# 2. Im Touch-Gamepad die Tastenbelegung umschalten (sucht das Gamepad dynamisch)
	var pad_node := find_child("GamepadRoot", true, false)
	var pad_layer := pad_node.get_parent() if pad_node else null
	if pad_layer and pad_layer.has_method("set_port_1"):
		pad_layer.set_port_1(is_joy_port_1)
		
	# 3. Button-Anzeige im QuickHudCanvas aktualisieren
	var btn_port: Button = find_child("HudBtnJoyPort", true, false)
	if btn_port:
		btn_port.text = "P1" if is_joy_port_1 else "P2"
		btn_port.modulate = Color(0.5, 1.0, 0.5) if is_joy_port_1 else Color(1, 1, 1)

func _on_hud_mouse_pressed() -> void:
	touch_mouse_enabled = not touch_mouse_enabled
	if emulator and emulator.has_method("set_mouse_enabled"):
		emulator.set_mouse_enabled(touch_mouse_enabled)
	if mouse_buttons_canvas:
		mouse_buttons_canvas.visible = touch_mouse_enabled
	var hud_mouse: Button = find_child("HudBtnMouse", true, false)
	if hud_mouse:
		hud_mouse.modulate = Color(0.5, 1.0, 0.5, 1.0) if touch_mouse_enabled else Color(1, 1, 1, 1)

func _handle_virtual_mouse_btn(m_btn: CanvasItem, m_id: int, is_pressed: bool) -> void:
	if not (emulator and emulator.has_method("set_mouse_button")):
		return
	if is_pressed:
		m_btn.modulate = Color(0.5, 1.0, 0.5, 0.95)
		if m_id == 1:
			var now: int = Time.get_ticks_msec()
			if now - last_lmb_tap_msec < 450:
				# Schneller Doppeltipp -> sauberer 50-Hz-Doppelklick für Workbench!
				last_lmb_tap_msec = 0
				emulator.set_mouse_button(1, false)
				await get_tree().create_timer(0.06).timeout
				emulator.set_mouse_button(1, true)
				await get_tree().create_timer(0.08).timeout
				emulator.set_mouse_button(1, false)
			else:
				last_lmb_tap_msec = now
				emulator.set_mouse_button(1, true)
		else:
			emulator.set_mouse_button(2, true)
	else:
		m_btn.modulate = Color(1, 1, 1, 0.75)
		# Mindestens 3 Amiga-Frames (60 ms) warten, bevor die Taste losgelassen wird!
		await get_tree().create_timer(0.06).timeout
		emulator.set_mouse_button(m_id, false)
		
func _send_amiga_mouse_key(keycode: Key, pressed: bool) -> void:
	if has_method("_on_virtual_key_event"):
		_on_virtual_key_event(keycode, pressed)
	elif emulator and emulator.has_method("parse_input"):
		var ev := InputEventKey.new()
		ev.keycode = keycode
		ev.physical_keycode = keycode
		ev.pressed = pressed
		emulator.parse_input(ev)
	if emulator and emulator.has_method("set_mouse_button"):
		var btn_id := 1 if keycode == KEY_SPACE else 2
		emulator.set_mouse_button(btn_id, pressed)

func _on_touch_mouse_left_pressed() -> void:
	if touch_btn_left:
		touch_btn_left.modulate = Color(0.5, 1.0, 0.5, 0.95)
	var now: int = Time.get_ticks_msec()
	if now - last_lmb_tap_msec < 500:
		# Schneller Doppeltipp -> geschützter 50-Hz-Doppelklick über KEY_SPACE!
		last_lmb_tap_msec = 0
		is_auto_double_clicking = true
		_send_amiga_mouse_key(KEY_SPACE, false)
		await get_tree().create_timer(0.08).timeout
		_send_amiga_mouse_key(KEY_SPACE, true)
		await get_tree().create_timer(0.10).timeout
		_send_amiga_mouse_key(KEY_SPACE, false)
		is_auto_double_clicking = false
	else:
		last_lmb_tap_msec = now
		_send_amiga_mouse_key(KEY_SPACE, true)

func _on_touch_mouse_left_released() -> void:
	if touch_btn_left:
		touch_btn_left.modulate = Color(1, 1, 1, 0.75)
	# Wenn gerade der automatische Doppelklick läuft, NICHT vorzeitig abbrechen!
	if not is_auto_double_clicking:
		_send_amiga_mouse_key(KEY_SPACE, false)

func _on_touch_mouse_right_pressed() -> void:
	if touch_btn_right:
		touch_btn_right.modulate = Color(0.5, 1.0, 0.5, 0.95)
	_send_amiga_mouse_key(KEY_KP_5, true)
	_send_amiga_mouse_key(KEY_ENTER, true)
	if emulator and emulator.has_method("set_mouse_button"):
		emulator.set_mouse_button(2, true)

func _on_touch_mouse_right_released() -> void:
	if touch_btn_right:
		touch_btn_right.modulate = Color(1, 1, 1, 0.75)
	_send_amiga_mouse_key(KEY_KP_5, false)
	_send_amiga_mouse_key(KEY_ENTER, false)
	if emulator and emulator.has_method("set_mouse_button"):
		emulator.set_mouse_button(2, false)

func _get_current_state_path() -> String:
	DirAccess.make_dir_recursive_absolute("user://states")
	var game_name := "default_amiga"
	if selected_adf_path != "":
		game_name = selected_adf_path.get_file().get_basename()
	elif selected_hdd_path != "":
		game_name = selected_hdd_path.get_file().get_basename()
	return "user://states/" + game_name.validate_filename() + "_slot1.sav"

func _on_quick_save_pressed() -> void:
	if not (emulator and emulator.has_method("save_state")):
		return
	var data: PackedByteArray = emulator.save_state()
	if data.is_empty():
		print("[SaveState] Speichern fehlgeschlagen (Emulator läuft noch nicht).")
		return
	var path := _get_current_state_path()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_buffer(data)
		f.close()
		print("[SaveState] Gespeichert: ", path, " (", data.size(), " Bytes)")

func _on_quick_load_pressed() -> void:
	if not (emulator and emulator.has_method("load_state")):
		return
	var path := _get_current_state_path()
	if not FileAccess.file_exists(path):
		print("[SaveState] Kein Spielstand gefunden unter: ", path)
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f:
		var data := f.get_buffer(f.get_length())
		f.close()
		if emulator.load_state(data):
			print("[SaveState] Spielstand geladen: ", path)
		else:
			print("[SaveState] Laden fehlgeschlagen.")

func _on_audio_sync_changed(val: float) -> void:
	audio_sync_index = clampi(int(val), 0, AUDIO_SYNC_LABELS.size() - 1)
	if lbl_audio_sync:
		lbl_audio_sync.text = "Audio-Puffer: " + AUDIO_SYNC_LABELS[audio_sync_index]
	_apply_audio_sync_setting()
	if has_method("_save_settings"):
		call("_save_settings")

func _apply_audio_sync_setting() -> void:
	if not audio_player:
		return
	if audio_player.playing:
		audio_player.stop()
	if audio_player.stream is AudioStreamGenerator:
		var gen := audio_player.stream as AudioStreamGenerator
		gen.buffer_length = AUDIO_BUFFER_VALS[audio_sync_index]
		gen.mix_rate = AUDIO_RATE_VALS[audio_sync_index]
	audio_player.play()
	audio_playback = audio_player.get_stream_playback()

func _get_kickrom_target_dir() -> String:
	if OS.get_name() == "Android":
		return ProjectSettings.globalize_path("user://bios")
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://bin")
	return OS.get_executable_path().get_base_dir() + "/bin"

func _has_any_kickrom() -> bool:
	var target_dir := _get_kickrom_target_dir()
	var dir := DirAccess.open(target_dir)
	if not dir:
		return false

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir():
			var low := file_name.to_lower()
			if low.begins_with("kick") or low.ends_with(".rom"):
				dir.list_dir_end()
				return true
		file_name = dir.get_next()
	dir.list_dir_end()
	return false

func _check_kickroms_and_warn() -> void:
	if _has_any_kickrom():
		return

	var dlg := ConfirmationDialog.new()
	dlg.title = "Kein originales Kickstart-ROM gefunden"
	dlg.dialog_text = (
		"Es wurden keine eigenen Amiga Kickstart-ROMs gefunden.\n\n"
		+ "Der Emulator nutzt automatisch das eingebaute Fallback-ROM (AROS).\n"
		+ "Damit laufen bereits viele Spiele, manche Klassiker benötigen\n"
		+ "aber ein originales Kickstart-ROM (z. B. kick34005.A500 oder kick40068.A1200).\n\n"
		+ "Möchtest du jetzt eigene Kickstart-ROMs hinzufügen?"
	)
	dlg.ok_button_text = "ROMs hinzufügen..."
	dlg.cancel_button_text = "Mit Fallback starten"

	var existing_fd := find_child("FileDialog", true, false) as Control
	if existing_fd and existing_fd.theme:
		dlg.theme = existing_fd.theme

	dlg.confirmed.connect(_open_kickrom_importer)
	add_child(dlg)
	dlg.popup_centered()

func _detect_puae_kickstart_name(file_path: String) -> String:
	var fname: String = file_path.get_file()
	# Bereits exakt benannte PUAE-ROMs direkt übernehmen
	var valid_names: Array[String] = [
		"kick34005.A500",
		"kick37175.A500",
		"kick37350.A600",
		"kick39106.A1200",
		"kick40068.A1200"
	]
	for v in valid_names:
		if fname.to_lower() == v.to_lower():
			return v

	# 1. Exakte Erkennung über MD5-Hash (Standard-ROMs & Cloanto/Amiga Forever ROMs)
	var md5_map: Dictionary = {
		# Kickstart 1.3 (34.005) A500
		"82a21c1890cae844b3df741f2762d48d": "kick34005.A500",
		"891e9a547772fe0c6c19b610baf8bc4d": "kick34005.A500", # Cloanto
		"dc10d7bdd1b6f450773dfb558477c230": "kick34005.A500", # 512KB Overdump
		# Kickstart 2.04 (37.175) A500+
		"c3c481160866e60d085e436a24db3617": "kick37175.A500",
		"3940d5471c5f3f72a30a6e1793c116f4": "kick37175.A500", # Cloanto
		# Kickstart 2.05 (37.350) A600
		"465646c9b6729f77eea5314d1f057951": "kick37350.A600",
		"85ad74194e87c08904327de1a9443b7a": "kick37350.A600", # 37.300
		"70033828182fffc7ed106e5373a8b89b": "kick37350.A600", # Cloanto
		# Kickstart 3.0 (39.106) A1200
		"b7cc148386aa631136f510cd29e42fc3": "kick39106.A1200",
		"6b47bb75d16514b6a476aa0d73a613a2": "kick39106.A1200", # Cloanto
		# Kickstart 3.1 (40.068) A1200
		"646773759326fbac3b2311fd8c8793ee": "kick40068.A1200",
		"5f8924d013dd57a89cf349f4cdedc6b1": "kick40068.A1200", # Cloanto
		"9bdedde6a4f33555b4a270c8ca53297d": "kick40068.A1200"  # A4000 3.1 Fallback
	}

	var file_md5: String = FileAccess.get_md5(file_path).to_lower()
	if md5_map.has(file_md5):
		return str(md5_map[file_md5])

	# 2. Fallback-Erkennung über Dateinamen (falls leicht modifiziert / gepatcht)
	var low: String = fname.to_lower()
	if low.contains("34.005") or low.contains("34005") or low.contains("1.3") or low.contains("kick13"):
		return "kick34005.A500"
	elif low.contains("37.175") or low.contains("37175") or low.contains("2.04") or low.contains("kick204"):
		return "kick37175.A500"
	elif low.contains("37.350") or low.contains("37350") or low.contains("37.300") or low.contains("2.05") or low.contains("a600"):
		return "kick37350.A600"
	elif low.contains("39.106") or low.contains("39106") or low.contains("3.0") or low.contains("kick30"):
		return "kick39106.A1200"
	elif low.contains("40.068") or low.contains("40068") or low.contains("3.1") or low.contains("kick31"):
		return "kick40068.A1200"

	# Unbekanntes ROM -> Originalname beibehalten
	return fname


func _open_kickrom_importer() -> void:
	var fd := FileDialog.new()
	fd.title = "Kickstart-ROMs auswählen (Mehrfachauswahl möglich)"
	fd.access = FileDialog.ACCESS_FILESYSTEM
	fd.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	fd.filters = PackedStringArray(["*.rom, *.ROM, *.A500, *.A600, *.A1200, *.key, kick* ; Amiga Kickstart ROMs"])

	var existing_fd := find_child("FileDialog", true, false) as Control
	if existing_fd and existing_fd.theme:
		fd.theme = existing_fd.theme

	if OS.get_name() == "Android":
		if DirAccess.dir_exists_absolute("/storage/emulated/0/Download"):
			fd.current_dir = "/storage/emulated/0/Download"
		else:
			fd.current_dir = "/storage/emulated/0"
	else:
		fd.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)

	fd.files_selected.connect(func(paths: PackedStringArray) -> void:
		var target_dir := _get_kickrom_target_dir()
		DirAccess.make_dir_recursive_absolute(target_dir)
		var copied: int = 0
		var summary_lines: Array[String] = []
		var copied_rom_key: bool = false

		for src_path in paths:
			var src_name: String = src_path.get_file()
			var target_name: String = src_name if src_name.to_lower() == "rom.key" else _detect_puae_kickstart_name(src_path)
			var dest_path := target_dir.path_join(target_name)
			if DirAccess.copy_absolute(src_path, dest_path) == OK:
				copied += 1
				if target_name != src_name:
					summary_lines.append("• %s  →  %s" % [src_name, target_name])
				else:
					summary_lines.append("• %s" % target_name)

			# Falls im gleichen Quellordner eine Cloanto rom.key liegt -> automatisch mitkopieren!
			if not copied_rom_key:
				var sibling_key := src_path.get_base_dir().path_join("rom.key")
				if FileAccess.file_exists(sibling_key):
					if DirAccess.copy_absolute(sibling_key, target_dir.path_join("rom.key")) == OK:
						copied_rom_key = true
						summary_lines.append("• rom.key (automatisch übernommen)")

		var info := AcceptDialog.new()
		info.title = "Kickstart-Import"
		if copied > 0:
			info.dialog_text = "%d Datei(en) erfolgreich importiert:\n\n%s" % [copied, "\n".join(summary_lines)]
		else:
			info.dialog_text = "Keine Dateien kopiert."
		if fd.theme:
			info.theme = fd.theme
		add_child(info)
		info.popup_centered()
		fd.queue_free()
	)

	add_child(fd)
	_translate_file_dialog_to_german(fd)
	fd.popup_centered_ratio(0.85)

func _on_select_games_dir_pressed() -> void:
	var fd := FileDialog.new()
	fd.title = "Spiele-Ordner für Cover-Launcher auswählen"
	fd.access = FileDialog.ACCESS_FILESYSTEM
	fd.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	fd.ok_button_text = "Diesen Ordner wählen"
	fd.cancel_button_text = "Abbrechen"
	if file_dialog and file_dialog.theme:
		fd.theme = file_dialog.theme

	if OS.get_name() == "Android":
		fd.current_dir = "/storage/emulated/0/Download" if DirAccess.dir_exists_absolute("/storage/emulated/0/Download") else "/storage/emulated/0"
	elif games_folder_path != "":
		fd.current_dir = games_folder_path
	else:
		fd.current_dir = last_adf_dir

	fd.dir_selected.connect(func(dir_path: String) -> void:
		games_folder_path = dir_path
		_save_settings()
		_scan_games_folder(dir_path)
		fd.queue_free()
	)
	add_child(fd)
	fd.popup_centered_ratio(0.85)

func _update_launcher_grid_columns() -> void:
	var target_grid: GridContainer = launcher_grid if launcher_grid else games_grid
	if not target_grid:
		return
	var avail_w: float = target_grid.size.x
	if avail_w <= 100.0 and launcher_canvas:
		avail_w = get_viewport_rect().size.x - 140.0
	var ideal_card_w: float = 210.0
	var cols: int = clampi(int(avail_w / ideal_card_w), 2, 6)
	if target_grid.columns != cols:
		target_grid.columns = cols

func _find_cover_texture(folder: String, base_name: String) -> Texture2D:
	var img_exts: Array[String] = ["png", "jpg", "jpeg", "webp"]
	var dirs: Array[String] = [folder, folder.path_join("covers"), folder.path_join("Covers")]
	for bdir in dirs:
		for ext in img_exts:
			var candidate: String = bdir.path_join(base_name + "." + ext)
			if FileAccess.file_exists(candidate):
				var img := Image.load_from_file(candidate)
				if img and not img.is_empty():
					return ImageTexture.create_from_image(img)
	return null

func _extract_clean_game_title(file_name: String) -> String:
	var clean_name: String = file_name.get_basename().replace("_", " ")
	var v_pos: int = clean_name.find(" v")
	if v_pos > 2:
		clean_name = clean_name.substr(0, v_pos).strip_edges()
	var p_pos: int = clean_name.find(char(40))
	if p_pos > 2:
		clean_name = clean_name.substr(0, p_pos).strip_edges()
	var b_pos: int = clean_name.find(char(91))
	if b_pos > 2:
		clean_name = clean_name.substr(0, b_pos).strip_edges()

	# Zusätze wie "Disk 1", "Disk A", "Side 1" am Ende entfernen
	var rx := RegEx.new()
	rx.compile("(?i)[\\s\\-_]*(disk|disc|side|seite)\\s*[0-9a-d]+.*$")
	clean_name = rx.sub(clean_name, "", true).strip_edges()

	# CamelCase trennen: "AddamsFamily" -> "Addams Family", "PPHammer" -> "PP Hammer"
	var spaced: String = ""
	for i in range(clean_name.length()):
		var ch: String = clean_name.substr(i, 1)
		var prev: String = clean_name.substr(i - 1, 1) if i > 0 else ""
		var next_ch: String = clean_name.substr(i + 1, 1) if i + 1 < clean_name.length() else ""
		var is_upper: bool = (ch >= "A" and ch <= "Z")
		var prev_lower: bool = (prev >= "a" and prev <= "z")
		var prev_upper: bool = (prev >= "A" and prev <= "Z")
		var next_lower: bool = (next_ch >= "a" and next_ch <= "z")
		var is_digit: bool = (ch >= "0" and ch <= "9")

		if i > 0 and is_upper and (prev_lower or (prev_upper and next_lower)):
			spaced += " "
		elif i > 0 and is_digit and (prev_lower or prev_upper):
			spaced += " "
		spaced += ch

	return spaced.strip_edges()

var game_profiles: Dictionary = {} # key = game_key (z. B. "fd:turrican 3"), value = "auto" | "a500" | "a1200"

var game_kickstarts: Dictionary = {} # key = game_key, value = -1 (Auto) oder 0..4 (Index in opt_bios)

func _load_game_kickstarts() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		var saved: Variant = cfg.get_value("launcher", "kickstarts", {})
		if saved is Dictionary:
			game_kickstarts = saved

func _save_game_kickstarts() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	cfg.set_value("launcher", "kickstarts", game_kickstarts)
	cfg.save("user://settings.cfg")

func _load_game_profiles() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		var saved: Variant = cfg.get_value("launcher", "profiles", {})
		if saved is Dictionary:
			game_profiles = saved

func _save_game_profiles() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	cfg.set_value("launcher", "profiles", game_profiles)
	cfg.save("user://settings.cfg")

func _detect_default_amiga_model(disk_paths: Array[String]) -> String:
	var first_path: String = disk_paths[0]
	var ext: String = first_path.get_extension().to_lower()
	var upper_name: String = first_path.get_file().to_upper()
	if ext == "lha" or ext == "hdf" or upper_name.contains("AGA") or upper_name.contains("CD32"):
		return "a1200"
	if upper_name.contains("ECS") or upper_name.contains("A600"):
		return "a600"
	return "a500"

func _apply_amiga_preset_for_game(profile_mode: String, disk_paths: Array[String]) -> void:
	var target_model: String = profile_mode
	if target_model == "auto" or target_model == "":
		target_model = _detect_default_amiga_model(disk_paths)

	if target_model == "a1200":
		# 3 = A1200, 3 = kick39106.A1200 (Kickstart 3.0), 2 MB Chip-RAM, 8 MB Z2-Fast-RAM
		if opt_cpu:
			opt_cpu.select(3)
		if opt_bios:
			opt_bios.select(3)
		if slider_chip:
			slider_chip.value = 3
		if slider_slow:
			slider_slow.value = 0
		if slider_z2:
			slider_z2.value = 3
	elif target_model == "a600":
		# 2 = A600, 2 = kick37350.A600 (Kickstart 2.05)
		if opt_cpu:
			opt_cpu.select(2)
		if opt_bios:
			opt_bios.select(2)
		if slider_chip:
			slider_chip.value = 2
		if slider_slow:
			slider_slow.value = 0
		if slider_z2:
			slider_z2.value = 1
	else:
		# 0 = A500, 0 = kick34005.A500 (Kickstart 1.3)
		if opt_cpu:
			opt_cpu.select(0)
		if opt_bios:
			opt_bios.select(0)
		if slider_chip:
			slider_chip.value = 0
		if slider_slow:
			slider_slow.value = 1
		if slider_z2:
			slider_z2.value = 0

func _scan_games_folder(folder: String) -> void:
	var target_grid: GridContainer = launcher_grid if launcher_grid else games_grid
	if not target_grid:
		return

	for child in target_grid.get_children():
		child.queue_free()
	if lbl_games_dir:
		lbl_games_dir.text = "Ordner: " + folder

	var dir := DirAccess.open(folder)
	if not dir:
		return

	var valid_exts: Array[String] = ["adf", "lha", "hdf", "adz", "dms", "ipf"]
	var found_files: Array[String] = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and valid_exts.has(fname.get_extension().to_lower()):
			found_files.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	found_files.sort()

	# Spiele nach bereinigtem Titel gruppieren (damit Disk 1..4 eine gemeinsame Kachel bilden)
	var grouped: Dictionary = {} # key = title_key, value = {title, files: Array[String], paths: Array[String]}
	var group_order: Array[String] = []

	for game_file in found_files:
		var clean_title: String = _extract_clean_game_title(game_file)
		var ext: String = game_file.get_extension().to_lower()
		var is_hdd: bool = (ext == "lha" or ext == "hdf")
		# WHDLoad/HDF bleibt immer einzeln, Disketten-Images werden nach Titel gebündelt
		var key: String = ("hdd:" + game_file.to_lower()) if is_hdd else ("fd:" + clean_title.to_lower())

		if not grouped.has(key):
			grouped[key] = {
				"title": clean_title,
				"files": [] as Array[String],
				"paths": [] as Array[String]
			}
			group_order.append(key)

		(grouped[key]["files"] as Array[String]).append(game_file)
		(grouped[key]["paths"] as Array[String]).append(folder.path_join(game_file))

	for g_key in group_order:
		var entry: Dictionary = grouped[g_key]
		var files_list: Array[String] = entry["files"]
		var paths_list: Array[String] = entry["paths"]
		# Cover suchen (prüft alle Disk-Dateinamen der Gruppe, damit bereits geladene Cover sofort gefunden werden)
		var cover_tex: Texture2D = null
		for f_item in files_list:
			cover_tex = _find_cover_texture(folder, f_item.get_basename())
			if cover_tex:
				break
		_create_game_card(files_list[0], paths_list, cover_tex, entry["title"], g_key)

func _create_game_card(file_name: String, disk_paths: Array[String], cover_tex: Texture2D, clean_name: String = "", game_key: String = "") -> void:
	var primary_path: String = disk_paths[0]
	if clean_name == "":
		clean_name = _extract_clean_game_title(file_name)

	var card := Button.new()
	card.custom_minimum_size = Vector2(180, 302)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.clip_contents = true
	card.mouse_filter = Control.MOUSE_FILTER_PASS

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_theme_constant_override("separation", 5)
	margin.add_child(vbox)

	var tex_rect := TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(150, 155)
	tex_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if cover_tex:
		tex_rect.texture = cover_tex
	else:
		var fallback_tex := load("res://RetroA-Classic Emu/icon.svg") as Texture2D
		if fallback_tex:
			tex_rect.texture = fallback_tex
			tex_rect.modulate = Color(0.55, 0.85, 1.0, 0.85)
		_download_cover_async(primary_path.get_base_dir(), file_name.get_basename(), tex_rect)
	vbox.add_child(tex_rect)

	var title_lbl := Label.new()
	var display_title: String = clean_name
	if disk_paths.size() > 1:
		display_title += " (%d Disks)" % disk_paths.size()
	title_lbl.text = display_title
	card.set_meta("game_title", clean_name)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title_lbl)

	var action_row := HBoxContainer.new()
	action_row.mouse_filter = Control.MOUSE_FILTER_PASS
	action_row.add_theme_constant_override("separation", 4)
	vbox.add_child(action_row)

	var action_row_2 := HBoxContainer.new()
	action_row_2.mouse_filter = Control.MOUSE_FILTER_PASS
	action_row_2.add_theme_constant_override("separation", 4)
	vbox.add_child(action_row_2)

	var block_card_launch: Array[bool] = [false]

	var btn_pick_cover := Button.new()
	btn_pick_cover.text = "Cover"
	btn_pick_cover.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_pick_cover.custom_minimum_size = Vector2(0, 30)
	btn_pick_cover.mouse_filter = Control.MOUSE_FILTER_PASS
	btn_pick_cover.button_down.connect(func(): block_card_launch[0] = true)
	btn_pick_cover.pressed.connect(func():
		block_card_launch[0] = true
		_open_cover_picker_dialog(primary_path.get_base_dir(), file_name.get_basename(), tex_rect)
	)
	action_row.add_child(btn_pick_cover)

	var btn_model := Button.new()
	btn_model.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_model.custom_minimum_size = Vector2(0, 30)
	btn_model.mouse_filter = Control.MOUSE_FILTER_PASS
	var modes: Array[String] = ["auto", "a500", "a600", "a1200"]
	var mode_labels: Dictionary = {"auto": "Auto", "a500": "A500", "a600": "A600", "a1200": "A1200"}
	var cur_mode: String = str(game_profiles.get(game_key, "auto"))
	btn_model.text = mode_labels.get(cur_mode, "Auto")
	btn_model.tooltip_text = "Amiga-Modell wechseln (Auto / A500 / A600 / A1200)"
	btn_model.button_down.connect(func(): block_card_launch[0] = true)
	btn_model.pressed.connect(func():
		block_card_launch[0] = true
		var idx: int = modes.find(str(game_profiles.get(game_key, "auto")))
		var next_mode: String = modes[(idx + 1) % modes.size()]
		game_profiles[game_key] = next_mode
		btn_model.text = mode_labels[next_mode]
		_save_game_profiles()
	)
	action_row.add_child(btn_model)

	var btn_ks := Button.new()
	btn_ks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ks.custom_minimum_size = Vector2(0, 30)
	btn_ks.mouse_filter = Control.MOUSE_FILTER_PASS
	var ks_modes: Array[int] = [-1, 0, 1, 2, 3, 4]
	var ks_labels: Dictionary = {
		-1: "Kickstart: Auto",
		0: "Kickstart 1.3",
		1: "Kickstart 2.04",
		2: "Kickstart 2.05",
		3: "Kickstart 3.0",
		4: "Kickstart 3.1"
	}
	var cur_ks: int = int(game_kickstarts.get(game_key, -1))
	btn_ks.text = ks_labels.get(cur_ks, "Kickstart: Auto")
	btn_ks.tooltip_text = "Kickstart-ROM wählen (Auto / 1.3 / 2.04 / 2.05 / 3.0 / 3.1)"
	btn_ks.button_down.connect(func(): block_card_launch[0] = true)
	btn_ks.pressed.connect(func():
		block_card_launch[0] = true
		var idx: int = ks_modes.find(int(game_kickstarts.get(game_key, -1)))
		var next_ks: int = ks_modes[(idx + 1) % ks_modes.size()]
		game_kickstarts[game_key] = next_ks
		btn_ks.text = ks_labels[next_ks]
		_save_game_kickstarts()
	)
	action_row_2.add_child(btn_ks)

	var press_pos: Array[Vector2] = [Vector2(-9999.0, -9999.0)]
	var was_dragged: Array[bool] = [false]

	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventScreenTouch or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT):
			var g_pos: Vector2 = card.get_global_transform_with_canvas() * ev.position
			var buttons_top_y: float = action_row.get_global_rect().position.y - 4.0
			if ev.pressed:
				if block_card_launch[0] or g_pos.y >= buttons_top_y:
					block_card_launch[0] = true
					press_pos[0] = Vector2(-9999.0, -9999.0)
					return
				block_card_launch[0] = false
				press_pos[0] = ev.position
				was_dragged[0] = false
			else:
				if not block_card_launch[0] and press_pos[0].x > -9000.0 and not was_dragged[0] and press_pos[0].distance_to(ev.position) < 16.0:
					if g_pos.y < buttons_top_y:
						_launch_game_from_launcher(disk_paths, game_key)
				press_pos[0] = Vector2(-9999.0, -9999.0)
				block_card_launch[0] = false
		elif ev is InputEventScreenDrag or (ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0):
			if press_pos[0].x > -9000.0 and press_pos[0].distance_to(ev.position) >= 16.0:
				was_dragged[0] = true
	)

	var target_grid: GridContainer = launcher_grid if launcher_grid else games_grid
	if target_grid:
		target_grid.add_child(card)

func _auto_enable_touch_on_android() -> void:
	if OS.get_name() == "Android" and virtual_pad:
		virtual_pad.visible = true
		if virtual_kbd:
			virtual_kbd.visible = false

func _launch_game_from_launcher(disk_paths: Array[String], game_key: String = "") -> void:
	if disk_paths.is_empty():
		return
	if launcher_canvas:
		launcher_canvas.visible = false
	if settings_canvas:
		settings_canvas.visible = false
	if get_viewport().gui_get_focus_owner():
		get_viewport().gui_get_focus_owner().release_focus()
	if screen:
		screen.mouse_filter = Control.MOUSE_FILTER_STOP
		screen.focus_mode = Control.FOCUS_ALL
		screen.grab_focus()

	var chosen_mode: String = str(game_profiles.get(game_key, "auto"))
	_apply_amiga_preset_for_game(chosen_mode, disk_paths)

	var chosen_ks: int = int(game_kickstarts.get(game_key, -1))
	if chosen_ks >= 0 and opt_bios:
		opt_bios.select(clampi(chosen_ks, 0, 4))

	var primary_path: String = disk_paths[0]
	var ext: String = primary_path.get_extension().to_lower()
	if ext == "lha" or ext == "hdf":
		selected_hdd_path = primary_path
		if lbl_hdd:
			lbl_hdd.text = "Festplatte / WHDLoad: " + primary_path.get_file()
	else:
		selected_hdd_path = ""
		if lbl_hdd:
			lbl_hdd.text = "Festplatte / WHDLoad: [Leer]"
		for i in range(4):
			disk_slots[i] = disk_paths[i] if i < disk_paths.size() else ""
		current_slot_index = 0
		_update_disk_labels()

	if emulator and emulator.has_method("is_emulator_running") and emulator.is_emulator_running():
		_do_full_restart()
	else:
		_on_start_pressed()
	_auto_enable_touch_on_android()

var _amiga_boxart_index: Dictionary = {}
var _amiga_index_loading: bool = false

func _normalize_game_title(raw: String) -> String:
	var s: String = raw.to_lower().replace("_", " ").replace("-", " ")
	var v_pos: int = s.find(" v")
	if v_pos > 2:
		s = s.substr(0, v_pos)
	var p_pos: int = s.find(char(40))
	if p_pos > 2:
		s = s.substr(0, p_pos)
	var b_pos: int = s.find(char(91))
	if b_pos > 2:
		s = s.substr(0, b_pos)
	s = s.strip_edges()
	if s.begins_with("the "):
		s = s.substr(4)

	var out: String = ""
	for i in range(s.length()):
		var c: String = s.substr(i, 1)
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			out += c

	if out.ends_with("iii"):
		out = out.substr(0, out.length() - 3) + "3"
	elif out.ends_with("ii"):
		out = out.substr(0, out.length() - 2) + "2"
	return out

func _ensure_amiga_db_loaded(on_ready: Callable) -> void:
	if not _amiga_boxart_index.is_empty():
		on_ready.call()
		return
	if _amiga_index_loading:
		await get_tree().create_timer(0.4).timeout
		on_ready.call()
		return

	_amiga_index_loading = true
	var api_host: String = ".".join(PackedStringArray(["api", "github", "com"]))
	var headers := PackedStringArray(["User-Agent: RetroA-Classic-Emu"])

	# Schritt 1: Neuesten Commit holen (funktioniert für master & main gleichermaßen!)
	var http1 := HTTPRequest.new()
	http1.timeout = 15.0
	add_child(http1)
	http1.request_completed.connect(func(_r1: int, code1: int, _h1: PackedStringArray, body1: PackedByteArray) -> void:
		http1.queue_free()
		if code1 != 200:
			print("[Cover] GitHub Commit-Abfrage HTTP=", code1)
			_amiga_index_loading = false
			on_ready.call()
			return

		var p1 := JSON.new()
		if p1.parse(body1.get_string_from_utf8()) != OK or not (p1.data is Dictionary):
			_amiga_index_loading = false
			on_ready.call()
			return

		var root_sha: String = p1.data.get("commit", {}).get("tree", {}).get("sha", "")
		if root_sha == "":
			_amiga_index_loading = false
			on_ready.call()
			return

		# Schritt 2: Root-Tree (Named_Boxarts, Named_Titles, Named_Snaps) holen
		var http2 := HTTPRequest.new()
		http2.timeout = 15.0
		add_child(http2)
		http2.request_completed.connect(func(_r2: int, code2: int, _h2: PackedStringArray, body2: PackedByteArray) -> void:
			http2.queue_free()
			var folder_shas: Dictionary = {}
			var p2 := JSON.new()
			if code2 == 200 and p2.parse(body2.get_string_from_utf8()) == OK and p2.data is Dictionary:
				for item in p2.data.get("tree", []):
					if item is Dictionary:
						var p_name: String = item.get("path", "")
						if p_name in ["Named_Boxarts", "Named_Titles", "Named_Snaps"]:
							folder_shas[p_name] = item.get("sha", "")

			if folder_shas.is_empty():
				_amiga_index_loading = false
				on_ready.call()
				return

			var remaining: Array[int] = [folder_shas.size()]
			for folder_key in folder_shas.keys():
				var f_name: String = str(folder_key)
				var f_sha: String = str(folder_shas[f_name])
				var http3 := HTTPRequest.new()
				http3.timeout = 20.0
				add_child(http3)
				http3.request_completed.connect(func(_r3: int, code3: int, _h3: PackedStringArray, body3: PackedByteArray) -> void:
					http3.queue_free()
					var p3 := JSON.new()
					if code3 == 200 and p3.parse(body3.get_string_from_utf8()) == OK and p3.data is Dictionary:
						for entry in p3.data.get("tree", []):
							if entry is Dictionary:
								var fname: String = entry.get("path", "")
								if fname.ends_with(".png"):
									var norm: String = _normalize_game_title(fname.get_basename())
									if norm != "":
										if not _amiga_boxart_index.has(norm):
											_amiga_boxart_index[norm] = []
										var rel_path: String = f_name + "/" + fname
										if not (_amiga_boxart_index[norm] as Array).has(rel_path):
											(_amiga_boxart_index[norm] as Array).append(rel_path)
					remaining[0] -= 1
					if remaining[0] <= 0:
						# Boxarts zuerst sortieren, danach Titles und Snaps
						for k in _amiga_boxart_index.keys():
							(_amiga_boxart_index[k] as Array).sort_custom(func(a: String, b: String) -> bool:
								var score_a: int = 0 if a.begins_with("Named_Boxarts") else (1 if a.begins_with("Named_Titles") else 2)
								var score_b: int = 0 if b.begins_with("Named_Boxarts") else (1 if b.begins_with("Named_Titles") else 2)
								return score_a < score_b
							)
						_amiga_index_loading = false
						print("[Cover] Gesamt-Index geladen: ", _amiga_boxart_index.size(), " Amiga-Spiele (Boxarts + Titles + Snaps)!")
						on_ready.call()
				)
				http3.request("https://" + api_host + "/repos/libretro-thumbnails/Commodore_-_Amiga/git/trees/" + f_sha, headers)
		)
		http2.request("https://" + api_host + "/repos/libretro-thumbnails/Commodore_-_Amiga/git/trees/" + root_sha, headers)
	)
	http1.request("https://" + api_host + "/repos/libretro-thumbnails/Commodore_-_Amiga/commits/HEAD", headers)

func _download_cover_async(folder: String, base_name: String, tex_rect: TextureRect) -> void:
	var covers_dir: String = folder.path_join("covers")
	DirAccess.make_dir_recursive_absolute(covers_dir)
	var save_path: String = covers_dir.path_join(base_name + ".png")
	var tex_ref: WeakRef = weakref(tex_rect)

	_ensure_amiga_db_loaded(func() -> void:
		var target: TextureRect = tex_ref.get_ref() as TextureRect
		if not is_instance_valid(target):
			return
		var norm: String = _normalize_game_title(base_name)
		var candidates: Array = []
		if _amiga_boxart_index.has(norm):
			candidates = _amiga_boxart_index[norm].duplicate()
		elif norm.length() >= 5:
			for key in _amiga_boxart_index.keys():
				if str(key).begins_with(norm):
					candidates = _amiga_boxart_index[key].duplicate()
					break
		if candidates.is_empty():
			return

		var raw_host: String = ".".join(PackedStringArray(["raw", "githubusercontent", "com"]))
		var repo_base: String = "https://" + raw_host + "/libretro-thumbnails/Commodore_-_Amiga/master/"
		var urls: Array[String] = []
		for c in candidates.slice(0, 4):
			var rel_path: String = str(c) if str(c).contains("/") else ("Named_Boxarts/" + str(c))
			var folder_part: String = rel_path.get_base_dir()
			var file_part: String = _encode_thumb_filename(rel_path.get_file())
			urls.append(repo_base + folder_part + "/" + file_part)
		_load_preview_image_into(target, urls, 0, save_path)
	)

func _load_preview_image_into(preview: TextureRect, urls: Array[String], idx: int, auto_save_path: String) -> void:
	if not is_instance_valid(preview) or idx >= urls.size():
		return
	var preview_ref: WeakRef = weakref(preview)
	var http := HTTPRequest.new()
	http.timeout = 12.0
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
		http.queue_free()
		var target: TextureRect = preview_ref.get_ref() as TextureRect
		if code == 200 and body.size() > 256:
			var img := Image.new()
			if img.load_png_from_buffer(body) == OK and not img.is_empty():
				if auto_save_path != "":
					img.save_png(auto_save_path)
				if is_instance_valid(target):
					target.texture = ImageTexture.create_from_image(img)
					target.modulate = Color(1, 1, 1, 1)
				return
		if is_instance_valid(target):
			_load_preview_image_into(target, urls, idx + 1, auto_save_path)
	)
	var headers := PackedStringArray(["User-Agent: RetroA-Classic-Emu"])
	http.request(urls[idx], headers)

func _encode_thumb_filename(fname: String) -> String:
	return fname.replace(" ", "%20").replace(",", "%2C").replace("'", "%27")

func _open_cover_picker_dialog(folder: String, base_name: String, target_tex_rect: TextureRect) -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Cover auswählen für: " + base_name
	dlg.ok_button_text = "Schließen"
	if file_dialog and file_dialog.theme:
		dlg.theme = file_dialog.theme

	var covers_dir: String = folder.path_join("covers")
	DirAccess.make_dir_recursive_absolute(covers_dir)
	var save_path: String = covers_dir.path_join(base_name + ".png")

	var root_vbox := VBoxContainer.new()
	root_vbox.custom_minimum_size = Vector2(720, 480)
	dlg.add_child(root_vbox)

	var search_hbox := HBoxContainer.new()
	root_vbox.add_child(search_hbox)

	var search_edit := LineEdit.new()
	search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_edit.placeholder_text = "Spieltitel suchen (z. B. Turrican, Addams, Paperboy)..."
	var initial_query: String = base_name.replace("_", " ")
	var v_pos: int = initial_query.find(" v")
	if v_pos > 2:
		initial_query = initial_query.substr(0, v_pos)
	var p_pos: int = initial_query.find(char(40))
	if p_pos > 2:
		initial_query = initial_query.substr(0, p_pos)
	search_edit.text = initial_query.strip_edges()
	search_hbox.add_child(search_edit)

	var btn_search := Button.new()
	btn_search.text = "Suchen"
	search_hbox.add_child(btn_search)

	var btn_local := Button.new()
	btn_local.text = "Lokales Bild..."
	search_hbox.add_child(btn_local)

	var status_lbl := Label.new()
	status_lbl.text = "Lade Amiga-Datenbank..."
	root_vbox.add_child(status_lbl)

	btn_local.pressed.connect(func() -> void:
		var img_dlg := FileDialog.new()
		img_dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		img_dlg.access = FileDialog.ACCESS_FILESYSTEM
		img_dlg.title = "Eigenes Cover-Bild wählen"
		img_dlg.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Bilddateien"])
		if file_dialog and file_dialog.theme:
			img_dlg.theme = file_dialog.theme
		img_dlg.file_selected.connect(func(chosen_file: String) -> void:
			var img := Image.load_from_file(chosen_file)
			if img and not img.is_empty():
				img.save_png(save_path)
				if is_instance_valid(target_tex_rect):
					target_tex_rect.texture = ImageTexture.create_from_image(img)
					target_tex_rect.modulate = Color(1, 1, 1, 1)
				img_dlg.queue_free()
				dlg.queue_free()
			else:
				status_lbl.text = "Fehler: Bilddatei konnte nicht geladen werden."
				img_dlg.queue_free()
		)
		img_dlg.canceled.connect(func() -> void: img_dlg.queue_free())
		dlg.add_child(img_dlg)
		img_dlg.popup_centered_ratio(0.75)
	)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	var run_search := func(query_text: String) -> void:
		for ch in grid.get_children():
			ch.queue_free()

		var q_norm: String = _normalize_game_title(query_text)
		if q_norm.length() < 2:
			status_lbl.text = "Bitte mindestens 2 Zeichen eingeben."
			return

		var matches: Array[String] = []
		for key in _amiga_boxart_index.keys():
			if str(key).contains(q_norm):
				for fname in _amiga_boxart_index[key]:
					if not matches.has(fname):
						matches.append(fname)
					if matches.size() >= 40:
						break
			if matches.size() >= 40:
				break

		if matches.is_empty():
			status_lbl.text = "Keine Treffer für '" + query_text + "' gefunden."
			return

		status_lbl.text = "%d Treffer gefunden – tippe auf ein Bild zum Übernehmen:" % matches.size()
		var raw_host: String = ".".join(PackedStringArray(["raw", "githubusercontent", "com"]))
		var repo_base: String = "https://" + raw_host + "/libretro-thumbnails/Commodore_-_Amiga/master/"

		for m_file in matches:
			var item_btn := Button.new()
			item_btn.custom_minimum_size = Vector2(215, 240)
			grid.add_child(item_btn)

			var ivbox := VBoxContainer.new()
			ivbox.set_anchors_preset(Control.PRESET_FULL_RECT)
			ivbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			item_btn.add_child(ivbox)

			var preview := TextureRect.new()
			preview.custom_minimum_size = Vector2(195, 175)
			preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
			preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ivbox.add_child(preview)

			var kind_tag: String = "[Box] " if m_file.begins_with("Named_Boxarts") else ("[Title] " if m_file.begins_with("Named_Titles") else "[Snap] ")
			var cap := Label.new()
			cap.text = kind_tag + m_file.get_file().get_basename()
			cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ivbox.add_child(cap)

			var rel_path: String = m_file if m_file.contains("/") else ("Named_Boxarts/" + m_file)
			var rel_url: String = repo_base + rel_path.get_base_dir() + "/" + _encode_thumb_filename(rel_path.get_file())
			_load_preview_image_into(preview, [rel_url], 0, "")

			item_btn.pressed.connect(func():
				if preview.texture:
					var img := preview.texture.get_image()
					if img and not img.is_empty():
						img.save_png(save_path)
					if is_instance_valid(target_tex_rect):
						target_tex_rect.texture = preview.texture
						target_tex_rect.modulate = Color(1, 1, 1, 1)
					dlg.queue_free()
			)

	btn_search.pressed.connect(func(): run_search.call(search_edit.text))
	search_edit.text_submitted.connect(func(txt: String): run_search.call(txt))

	add_child(dlg)
	dlg.popup_centered()
	_ensure_amiga_db_loaded(func() -> void: run_search.call(search_edit.text))

func _translate_file_dialog_to_german(fd: FileDialog) -> void:
	fd.ok_button_text = "Ordner auswählen" if fd.file_mode == FileDialog.FILE_MODE_OPEN_DIR else "Öffnen"
	fd.cancel_button_text = "Abbrechen"
	if fd.title == "Open a File" or fd.title == "":
		fd.title = "Ordner auswählen" if fd.file_mode == FileDialog.FILE_MODE_OPEN_DIR else "Datei öffnen"

	var map := {
		"Directories & Files:": "Ordner & Dateien:",
		"Directories:": "Ordner:",
		"Path:": "Pfad:",
		"File:": "Datei:",
		"Filter:": "Filter:",
		"Favorites:": "Favoriten:",
		"Recent:": "Zuletzt:",
		"Select Current Folder": "Diesen Ordner auswählen",
		"Open": "Öffnen",
		"Cancel": "Abbrechen"
	}
	for lbl in fd.find_children("*", "Label", true, false):
		var l := lbl as Label
		if map.has(l.text):
			l.text = map[l.text]
	for btn in fd.find_children("*", "Button", true, false):
		var b := btn as Button
		if map.has(b.text):
			b.text = map[b.text]
	for opt in fd.find_children("*", "OptionButton", true, false):
		var o := opt as OptionButton
		for idx in range(o.item_count):
			var txt: String = o.get_item_text(idx)
			if txt.begins_with("All Recognize"):
				o.set_item_text(idx, "Alle unterstützten Dateien")
			elif txt == "All Files (*)":
				o.set_item_text(idx, "Alle Dateien (*)")
