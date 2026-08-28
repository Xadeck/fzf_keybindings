# fzf_keybindings

An interactive fuzzy overlay to search, discover, and inspect all active keybindings in Fish shell, powered by `fzf` (with syntax-highlighted previews via `bat`).

![Keybindings Demo](https://raw.githubusercontent.com/Xadeck/fzf_keybindings/main/demo.png)

## Features

- **Mode-aware**: Displays only the bindings active in your current mode (`insert`, `default`/normal, `visual`), with the prompt dynamically reflecting it (`keybindings for insert>`).
- **Cleaned key names**: Automatically decodes cryptic terminal CSI escape sequences (e.g. `\e[1;9A` → `alt-up`, `ctrl-\[` → `ctrl-[ (esc)`) and strips shell escaping backslashes (`c,\$` → `c,$`, `\~` → `~`).
- **Two-column layout**: Keys on the left, commands/actions aligned on the right.
- **Bottom preview pane**: Shows full source code for custom Fish functions with line numbers and syntax highlighting (via `bat`/`batcat` if installed), or identifies built-in readline commands.
- **Seamless integration**: Smoothly repaints the commandline upon dismissal (`Esc` or `Enter`).

## Requirements

- [Fish shell](https://fishshell.com/) (3.1+)
- [fzf](https://github.com/junegunn/fzf)
- Optional: [bat](https://github.com/sharkdp/bat) for syntax-highlighted function previews in the preview pane.

## Installation

Install using [Fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install Xadeck/fzf_keybindings
```

## Usage

Press **`Alt + ?`** (or `Alt + Shift + /`) to open the keybindings popup.

Type to filter by shortcut key name, function name, or command. Press **`Esc`** or **`Enter`** to dismiss and return to your prompt.

## Configuration

To customize the default keybinding, set `$fzf_keybindings_sequence` in your `~/.config/fish/config.fish` before bindings are initialized:

```fish
# Example: Use F1 or Ctrl+H instead of Alt+?
set -g fzf_keybindings_sequence "f1"
```

## License

MIT
