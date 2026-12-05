extends RefCounted

## Markdown 文件读取入口：大小上限、编码探测、错误归类。

const TextCodec: GDScript = preload("res://script/text_codec.gd")

const MAX_BYTES: int = 8 * 1024 * 1024

const ALERT_TOO_LARGE: String = "ALERT_FILE_TOO_LARGE_MSG"
const ALERT_NOT_FOUND: String = "ALERT_FILE_NOT_FOUND"
const ALERT_NO_PERMISSION: String = "ALERT_FILE_NO_PERMISSION"
const ALERT_OPEN_FAILED: String = "ALERT_FILE_OPEN_FAILED"


## 读取结果：{ ok: bool, content: String, error_key: String }
static func read_markdown(file_path: String) -> Dictionary:
	if file_path.is_empty():
		return {"ok": false, "content": "", "error_key": ALERT_NOT_FOUND}

	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "content": "", "error_key": _open_error_key(FileAccess.get_open_error())}

	var file_size: int = file.get_length()
	if file_size >= MAX_BYTES:
		file.close()
		return {"ok": false, "content": "", "error_key": ALERT_TOO_LARGE}

	var content: String = TextCodec.decode(file.get_buffer(file_size))
	file.close()
	return {"ok": true, "content": content, "error_key": ""}


static func _open_error_key(code: int) -> String:
	match code:
		ERR_FILE_NOT_FOUND:
			return ALERT_NOT_FOUND
		ERR_FILE_NO_PERMISSION:
			return ALERT_NO_PERMISSION
		_:
			return ALERT_OPEN_FAILED
