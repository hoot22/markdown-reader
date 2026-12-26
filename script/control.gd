extends Control

const MarkdownLoader: GDScript = preload("res://script/markdown_loader.gd")
const OpenErrorScene: PackedScene = preload("res://scenes/open_error.tscn")
const MARKDOWN_EXTENSIONS: Array[String] = ["md", "markdown"]
const LAST_OPEN_FILE: String = "user://last_open.txt"

var _last_open_path: String = ""

func _ready() -> void:
	%FileDialog.file_selected.connect(_on_file_selected)
	get_window().files_dropped.connect(_on_files_dropped)
	var cmdline_path: String = _md_from_cmdline()
	if not cmdline_path.is_empty():
		_on_file_selected.call_deferred(cmdline_path)
	var file: FileAccess = FileAccess.open(LAST_OPEN_FILE, FileAccess.READ)
	if file != null:
		_last_open_path = file.get_as_text().strip_edges()
		file.close()
	var has_last: bool = not _last_open_path.is_empty()
	%Label2.visible = has_last
	%Button.visible = has_last
	%NameLabel.text = _last_open_path.get_file()
	%PathLabel.text = _last_open_path.get_base_dir()
	%Button.tooltip_text = _last_open_path

func _md_from_cmdline() -> String:
	for arg: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg.begins_with("-"):
			continue
		if FileAccess.file_exists(arg) and arg.get_extension().to_lower() in MARKDOWN_EXTENSIONS:
			return arg
	return ""

func _on_files_dropped(files: PackedStringArray) -> void:
	for f: String in files:
		if f.get_extension().to_lower() in MARKDOWN_EXTENSIONS:
			_on_file_selected(f)
			return

func _on_loadfilebutton_pressed() -> void:
	%FileDialog.popup_centered()

func _on_file_selected(path: String) -> void:
	var result: Dictionary = MarkdownLoader.read_markdown(path)
	if not bool(result["ok"]):
		Content.open_file_error = tr(String(result["error_key"]))
		add_child(OpenErrorScene.instantiate())
		return
	Content.markdown_content = String(result["content"])
	Content.markdown_path = path
	var file: FileAccess = FileAccess.open(LAST_OPEN_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(path)
		file.close()
	get_tree().change_scene_to_file("res://scenes/read.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_button_pressed() -> void:
	if not _last_open_path.is_empty():
		_on_file_selected(_last_open_path)
