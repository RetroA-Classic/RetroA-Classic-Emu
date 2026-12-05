extends CanvasLayer

# PUAE-Kernoptionen als Klassenvariable
var option_definitions = [
	{"category": "System", "key": "puae_model", "label": "Model", "values": ["auto", "A500", "A500ECS", "A500PLUS", "A600", "A600", "A1200", "A2000", "A4030", "A4040", "CDTV", "CD32"]},
	{"category": "System", "key": "puae_chipmem_size", "label": "Chip RAM", "values": ["auto", "1", "2", "3", "4"]},
	{"category": "System", "key": "puae_bogomem_size", "label": "Slow RAM", "values": ["auto", "0", "2", "4", "6", "7"]},
	{"category": "System", "key": "puae_fastmem_size", "label": "Fast RAM", "values": ["auto", "0", "1", "2", "4", "8"]},
	{"category": "System", "key": "puae_z3mem_size", "label": "Z3 RAM", "values": ["auto", "0", "1", "2", "4", "8", "16", "32", "64", "128", "256", "512"]},
	{"category": "System", "key": "puae_cpu_model", "label": "CPU Model", "values": ["auto", "68000", "68010", "68020", "68030", "68040", "68060"]},
	{"category": "Media", "key": "puae_floppy_speed", "label": "Floppy Speed", "values": ["100", "200", "400", "800", "0"]},
	{"category": "Video", "key": "puae_video_standard", "label": "Video Standard", "values": ["PAL auto", "NTSC auto", "PAL", "NTSC"]},
	{"category": "Audio", "key": "puae_sound_volume", "label": "Volume", "values": ["0", "10", "20", "30", "40", "50", "60", "70", "80", "90", "100"]}
]

@onready var emulator = get_node_or_null("../AmigaEmulator")
@onready var panel = get_node_or_null("MenuPanel")

func _ready():
	# UI initial verstecken
	visible = false

	# Suche den TabContainer im MenuPanel (Pfad anpassen falls nötig)
	var tab_container = get_node_or_null("MenuPanel/MarginContainer/MainSplit/Pages")
	if not tab_container:
		print("[SettingsUI] TabContainer nicht gefunden!")
		return

	# Dynamisch Optionen hinzufügen, falls die Tabs leer sind
	for option in option_definitions:
		var category_tab = tab_container.get_node_or_null("Page" + option.category)
		if not category_tab:
			category_tab = VBoxContainer.new()
			category_tab.name = "Page" + option.category
			tab_container.add_child(category_tab)

		var hbox = HBoxContainer.new()
		var label = Label.new()
		label.text = option.label
		label.custom_minimum_size = Vector2(150, 0)
		hbox.add_child(label)

		var opt = OptionButton.new()
		opt.name = "opt_" + option.key
		for v in option.values:
			opt.add_item(v)
		hbox.add_child(opt)
		category_tab.add_child(hbox)

	_load_settings()

func _load_settings():
	var config = ConfigFile.new()
	if config.load("user://amiga_settings.json") == OK:
		for option in option_definitions:
			var saved = config.get_value("options", option.key)
			if saved != null:
				var btn = find_child("opt_" + option.key, true, false)
				if btn:
					for i in range(btn.item_count):
						if btn.get_item_text(i) == saved:
							btn.selected = i

func _on_apply_button_pressed():
	var config = ConfigFile.new()
	for option in option_definitions:
		var btn = find_child("opt_" + option.key, true, false)
		if btn:
			var val = btn.get_item_text(btn.selected)
			config.set_value("options", option.key, val)
			if emulator and emulator.has_method("set_core_option"):
				emulator.set_core_option(option.key, val)
	config.save("user://amiga_settings.json")
	print("[SettingsUI] Einstellungen angewendet und gespeichert.")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F12:
			visible = !visible
			get_viewport().set_input_as_handled()
