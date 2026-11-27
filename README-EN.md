# Markdown Reader

A Windows Markdown reader written in Godot 4.7: open a `.md` file and read it in rendered form.
![Markdown reader read](./docs/read.png)

## Features

- Starts on the main screen; supports opening `.md` files by clicking the file selection button, drag-and-drop, or command line
- After reading the file contents, stores them in the `Content` autoload singleton and switches to the reading scene
- The reading scene uses the `MarkdownLabel` provided by Dockit to render the body text, with scrollable reading
- The reading page provides a back button to return to the main screen; the main screen provides an exit button
- UI styling uses StyleboxFancy resources and local fonts; includes two built-in UI languages: zh_CN / en
- Automatically detects encoding when reading; `.md` files encoded in UTF-8, UTF-16, and GBK all display correctly (see [File Encoding](#file-encoding))

## Directory Structure


| Path                 | Description                                                                                           |
| -------------------- | ----------------------------------------------------------------------------------------------------- |
| `project.godot`      | Project configuration: 1920×1080, `canvas_items` stretch, `mobile` renderer                           |
| `content.gd`         | Autoload singleton `Content`, temporarily stores the Markdown text to be read                         |
| `control.gd`         | Main screen logic: open file dialog, read file, switch scenes, quit                                   |
| `read.gd`            | Reading screen logic: passes `Content.markdown_content` to `MarkdownLabel` for display                |
| `text_codec.gd`      | Encoding detection and decoding: UTF-8 (including BOM), UTF-16 LE/BE, GBK                             |
| `main.tscn`          | Main screen scene                                                                                     |
| `read.tscn`          | Reading screen scene                                                                                  |
| `assets/`            | StyleBox resources, packaged fonts (licenses see `assets/fonts/licenses/`) and GBK code table `assets/encoding/gbk_table.bin` |
| `languages/`         | Translation source `languages.csv` and exported `.translation`                                        |
| `export_presets.cfg` | Windows Desktop export preset                                                                         |

## Required Third-Party Plugins

This repository **does not include** the `addons/` directory. After cloning, you need to install the following two upstream repositories yourself; otherwise the editor plugins and Markdown rendering will not be available.


| Plugin        | Upstream Repository                                                                          | Purpose                                                                     |
| ------------- | -------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| dockit        | [https://github.com/LuYingYiLong/godot-dockit](https://github.com/LuYingYiLong/godot-dockit) | GDExtension, provides the `MarkdownLabel` node and Markdown importer, responsible for body rendering |
| StyleboxFancy | [https://github.com/MellowDye/StyleBoxFancy](https://github.com/MellowDye/StyleBoxFancy)     | Provides the `StyleBoxFancy` resource type and editor tools, responsible for UI styling (this project uses 1.3.5) |

## Installation

### GitHub Releases

Download the `markdown-reader.zip` file from [GitHub Releases](https://github.com/hoot22/markdown-reader/releases/latest), unzip it, and run `markdown-read.exe`.

## Development

The repository does not include `addons/`. After cloning, you must first install the two plugins before starting the editor; otherwise the GDExtension and theme plugins will not load, and Markdown rendering will be unavailable.

**Step 1: Clone the repository**

```bash
git clone https://github.com/hoot22/markdown-reader.git
cd markdown-reader
```

**Step 2: Install dockit**

You can directly install the precompiled package in the [Dockit](https://github.com/LuYingYiLong/godot-dockit) repository, or clone and build it yourself according to its documentation.

**Step 3: Install StyleboxFancy**

Get `addons/StyleBoxFancy/` from [StyleBoxFancy](https://github.com/MellowDye/StyleBoxFancy), put it into this project, and keep the directory name as `addons/StyleboxFancy/` (the second `b` is lowercase). `[editor_plugins]` in `project.godot` has enabled `res://addons/StyleboxFancy/plugin.cfg`; inconsistent directory name capitalization will cause plugin loading to fail.

**Step 4: Launch and Self-Check**

Open `project.godot` with Godot 4.7.x, wait for the first import to finish, and confirm:

- The output panel has no plugin-related errors such as `No Godot GDExtension library found` or `Failed loading resource`
- When creating a new node, you can search for `MarkdownLabel`, indicating that dockit has been registered
- In Project Settings → Plugins, `StyleboxFancy` is enabled

Press F5 to run; the main scene is `main.tscn`.

## File Encoding

When opening a file, the encoding is automatically detected; it does not have to be UTF-8. Detection proceeds in the order in the table below, stopping at the first match:


| Order | Criterion                              | Handling                    |
| ----- | -------------------------------------- | --------------------------- |
| 1     | Starts with `EF BB BF`                 | Decode as UTF-8 and remove BOM |
| 2     | Starts with `FF FE` / `FE FF`          | Decode as UTF-16 LE / BE    |
| 3     | Entire content passes UTF-8 validation | Decode as UTF-8             |
| 4     | All other cases                        | Decode as GBK               |

GBK uses the `assets/encoding/gbk_table.bin` code table, containing 21,791 valid double-byte mappings, covering GB2312 and common GBK Chinese characters. Therefore, Chinese Markdown saved in Notepad as "ANSI" on Windows or saved in VS Code as GBK can be opened directly without garbled text.

The code table is not a Godot resource and is not in the resource dependency graph. The `include_filter` in `export_presets.cfg` has been configured with `*.bin`, so it will be packaged during export — when adding or replacing code table files yourself, be careful not to remove this filter rule, otherwise the exported program will lose encoding support.

Known boundaries:

- The four-byte extension area of GB18030 is not included; rare characters in that area will be displayed as `�`
- Encoding detection is performed on the entire file as a unit. If UTF-8 and GBK are mixed in the same file, it cannot be decoded correctly, and the whole file will be processed as one of them
- UTF-16 without BOM cannot be reliably identified and will be treated as UTF-8 or GBK

## Known Limitations

- The repository does not contain plugin binaries. If `addons/dockit/bin/` lacks the library corresponding to `template_debug`, Dockit functions in the editor and debug exports will be unavailable.
- External links actually open the browser. After clicking an `http` / `https` link, it is handed to the system default browser via `OS.shell_open()`; the corresponding plugin property `open_external_links` defaults to `true`, and this project has not disabled it.

## License

This project uses the MIT License; see `LICENSE` in the repository root (Copyright (c) 2026 hoot22). The license notices for third-party components (free fonts, plugins) are retained in `assets/fonts/licenses/` and the respective plugin directories.