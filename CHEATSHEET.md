# Cheat sheet

The everyday basics. Press **Space** in Neovim and wait to see the rest.

## Start coding

1. Open a terminal: **Super+Enter** (Linux) or Ghostty (Mac)
2. Go to the project: `z name` (or **Ctrl+G** and pick it)
3. Start tmux: `tmux` (or `tmux a` to go back to the last one)
4. Open Neovim: `vim .`, then **Space sf** to find a file

## tmux

Prefix is **Ctrl+Space**: press it, let go, then the key.

| Keys        | Does                                   |
| ----------- | -------------------------------------- |
| `tmux`      | New session                            |
| `tmux a`    | Back to the last session               |
| prefix `%`  | Split left/right                       |
| prefix `"`  | Split top/bottom                       |
| **Ctrl+h/j/k/l** | Move between panes (and Neovim splits) |
| prefix `z`  | Zoom a pane, and back                  |
| prefix `c`  | New window (tab)                       |
| prefix `1–9`| Go to window                           |
| prefix `[`  | Scroll (`q` to stop)                   |
| prefix `d`  | Leave; it keeps running                |
| `exit`      | Close a pane                           |

## Neovim

**Modes:** `i` type · `Esc` stop typing · `v` select · `V` select lines

| Move                   |                  |
| ---------------------- | ---------------- |
| `h j k l`              | left down up right |
| `w` / `b`              | next / previous word |
| `0` / `$`              | start / end of line |
| `gg` / `G`             | top / bottom of file |
| `Ctrl+d` / `Ctrl+u`    | half a page down / up |
| `42G`                  | line 42          |

| Edit                   |                  |
| ---------------------- | ---------------- |
| `ciw`                  | change word      |
| `diw`                  | delete word      |
| `ci"` / `ci(`          | change inside quotes / brackets |
| `dd` / `yy` / `p`      | cut line / copy line / paste |
| `y` / `d` (after `v`)  | copy / cut the selection |
| `u` / `Ctrl+r`         | undo / redo      |
| `.`                    | repeat last change |

| Find and code          |                  |
| ---------------------- | ---------------- |
| `/text` then `n` / `N` | search, next / previous |
| **Space sf**           | find a file      |
| **Space sg**           | search the project |
| **Space Space**        | switch open files |
| `grd` / `Ctrl+o`       | go to definition / jump back |
| `K`                    | docs for the word under the cursor |

**Save and quit:** `:w` save · `:q` quit · `:wq` both · `:q!` quit without saving

## Shell

| Keys          | Does                          |
| ------------- | ----------------------------- |
| **Ctrl+F**    | Find a file                   |
| **Ctrl+G**    | Find a folder                 |
| **Ctrl+R**    | Search old commands           |
| `z name`      | Jump to a folder you've used  |
| `fgrep text`  | Search inside files           |

## PDFs and images (Linux)

**Ctrl+F** → Enter on a PDF opens zathura; on an image, imv.

| zathura                | imv                    |
| ---------------------- | ---------------------- |
| `j` / `k` scroll       | `←` / `→` next / previous |
| `gg` / `G` first / last page | `+` / `-` zoom   |
| `/text`, `n` search    | `q` quit               |
| `q` quit               |                        |
