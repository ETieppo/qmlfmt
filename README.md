# qmlfmt

A formatter for QML files. It only changes whitespace: if the code itself would change, nothing is written.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/etieppo/qmlfmt/master/install.sh | sh
```

The binary goes to `~/.local/bin`. Set `QMLFMT_BIN` to use another folder and `QMLFMT_VERSION` to pick a version.

## Usage

```sh
qmlfmt Main.qml            # print the formatted file
qmlfmt --write Main.qml    # rewrite the file
qmlfmt --write .           # rewrite every .qml file below this folder
qmlfmt --check src         # list unformatted files
qmlfmt - < Main.qml        # read from stdin, print to stdout
```

| Option | Effect |
| --- | --- |
| `-c`, `--check` | list unformatted files and exit 1 if there are any |
| `-w`, `--write` | rewrite files in place |
| `-i`, `--indent N` | spaces per level, overrides `.qmlfmt.toml` |
| `-h`, `--help` | show the help |

You can pass any mix of files and folders, including shell patterns such as `*` and `.*`:

- Folders are searched recursively, hidden ones included.
- Files that are not `.qml` are ignored.
- `.git` and symbolic links found inside a folder are skipped.

| Exit code | Meaning |
| --- | --- |
| 0 | success |
| 1 | `--check` found unformatted files |
| 2 | an error, such as invalid code, settings or arguments |

## Settings

Put a `.qmlfmt.toml` in your project. Every setting is optional; these are the defaults:

```toml
indent_width = 4          # spaces per level, 0 to 16
column_limit = 80         # 1 to 1000
max_inline_blocks = 1     # nested blocks allowed on one line, 0 to 16
max_blank_lines = 1       # consecutive blank lines kept, 0 to 16
fold_long_lines = true    # break lines over the column limit
join_short_bodies = true  # keep `if (a) b()` on one line when it fits
```

The nearest `.qmlfmt.toml` is used, starting at the folder of each file and going up. With stdin, the search starts at the current folder. A `qmlfmt.toml` without the leading dot is ignored with a warning.

## Build from source

Needs [Blood](https://github.com/anomalyco/blood).

```sh
blood pkg fetch
blood build qmlfmt.main --release -o qmlfmt
```
