extends Control

const MarkdownLoader: GDScript = preload("res://script/markdown_loader.gd")
const OpenErrorScene: PackedScene = preload("res://scenes/open_error.tscn")

@onready var markdown_label: MarkdownLabel = %MarkdownLabel

var _error_dialog: Node = null


func _ready() -> void:
	_apply_document(Content.markdown_content)


func _on_reload_pressed() -> void:
	var result: Dictionary = MarkdownLoader.read_markdown(Content.markdown_path)
	if not bool(result["ok"]):
		_show_error(tr(String(result["error_key"])))
		return
	var content: String = String(result["content"])
	Content.markdown_content = content
	_apply_document(content)


func _apply_document(content: String) -> void:
	if not Content.markdown_path.is_empty():
		var absolute_path: String = Content.markdown_path.replace("\\", "/")
		markdown_label.access = MarkdownLabel.ACCESS_FILE_SYSTEM
		markdown_label.root_subfolder = absolute_path.get_base_dir() + "/"
	markdown_label.text = content


func _show_error(message: String) -> void:
	if _error_dialog != null and is_instance_valid(_error_dialog):
		return
	Content.open_file_error = message
	_error_dialog = OpenErrorScene.instantiate()
	add_child(_error_dialog)


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
