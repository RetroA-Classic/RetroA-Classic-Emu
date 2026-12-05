@tool
extends EditorPlugin

class CoreCopyExporter extends EditorExportPlugin:
	var _target_path: String = ""

	func _get_name() -> String:
		return "CoreCopyExporter"

	func _export_begin(_features: PackedStringArray, _is_debug: bool, path: String, _flags: int) -> void:
		_target_path = path

	func _export_end() -> void:
		if _target_path == "" or _target_path.ends_with(".apk") or _target_path.ends_with(".aab"):
			return
		var is_win: bool = _target_path.to_lower().ends_with(".exe")
		var out_dir: String = _target_path.get_base_dir()
		var src_bin: String = ProjectSettings.globalize_path("res://bin")
		var dst_bin: String = out_dir.path_join("bin")

		# 1. Passenden PUAE-Core direkt neben die Programmdatei (.x86_64 oder .exe) legen
		var core_name: String = "puae_libretro.dll" if is_win else "puae_libretro.so"
		var src_core: String = src_bin.path_join(core_name)
		if FileAccess.file_exists(src_core) and DirAccess.dir_exists_absolute(out_dir):
			DirAccess.copy_absolute(src_core, out_dir.path_join(core_name))

		# 2. Kompletten bin/-Ordner (inkl. WHDLoad, uae_data und passendem Core) kopieren
		if DirAccess.dir_exists_absolute(src_bin):
			_copy_dir_recursive(src_bin, dst_bin, is_win)

	func _copy_dir_recursive(from_dir: String, to_dir: String, is_win: bool) -> void:
		DirAccess.make_dir_recursive_absolute(to_dir)
		var dir := DirAccess.open(from_dir)
		if not dir:
			return
		dir.list_dir_begin()
		var item: String = dir.get_next()
		while item != "":
			var skip_other_os: bool = (is_win and item.ends_with(".so")) or (not is_win and item.ends_with(".dll"))
			if item != "." and item != ".." and item != "android" and not item.ends_with(".a") and not skip_other_os:
				var src_item: String = from_dir.path_join(item)
				var dst_item: String = to_dir.path_join(item)
				if dir.current_is_dir():
					_copy_dir_recursive(src_item, dst_item, is_win)
				else:
					DirAccess.copy_absolute(src_item, dst_item)
			item = dir.get_next()
		dir.list_dir_end()

var _exporter: CoreCopyExporter = null

func _enter_tree() -> void:
	_exporter = CoreCopyExporter.new()
	add_export_plugin(_exporter)

func _exit_tree() -> void:
	if _exporter:
		remove_export_plugin(_exporter)
		_exporter = null

