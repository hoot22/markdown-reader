extends Control

func _ready() -> void:
	if Content.markdown_path.is_empty():
		%MarkdownLabel.text = Content.markdown_content
		return

	var absolute_path: String = Content.markdown_path.replace("\\", "/")
	%MarkdownLabel.access = MarkdownLabel.ACCESS_FILE_SYSTEM
	%MarkdownLabel.root_subfolder = absolute_path.get_base_dir() + "/"
	%MarkdownLabel.text = Content.markdown_content

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")
