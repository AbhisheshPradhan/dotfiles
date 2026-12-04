# Terminal practice

Pick **one** line each hour. Each one takes about 10 seconds.
Do it on real work, not dummy files.

## Moving around
- [ ] `z` + part of a project name: jump to it from anywhere
- [ ] `zi`: pick a folder from the list of places you've been
- [ ] `z -`: jump back to the folder you were just in
- [ ] **Option+C** from `~`: dive into a folder 3+ levels deep

## Finding files
- [ ] `f`: open a PDF or image without touching Finder
- [ ] `fd`: find a file and jump into the folder it's in
- [ ] `code ` + **Ctrl+F**: open one file in VS Code
- [ ] `z myproject && code .`: open a project in one line

## Searching inside files
- [ ] `fgrep name`: find where a function is defined. **Enter** to read, **q** to go back
- [ ] `fgrep` → **Ctrl+O**: open the match in VS Code at that line
- [ ] `fgrep` → **Ctrl+E**: edit the match in vim (`:wq` save, `:q!` quit)

## History & processes
- [ ] **Ctrl+R**: find a command you ran earlier and re-run it
- [ ] **Ctrl+R** + `git`: re-run a recent git command
- [ ] `sleep 1000 &` then `fk sleep`: practise force-quitting

---

## Cheat sheet

| Keys / command | Does |
|---|---|
| **Ctrl+R** | Search command history |
| **Ctrl+F** / **Ctrl+T** | Pick a file, paste its name into the command |
| **Option+C** | Pick a subfolder and go into it |
| `z name` | Jump to a folder you've visited |
| `zi` | Pick from folders you've visited |
| `f` | Find a file → open in its normal app |
| `fd` | Find a file → go to its folder |
| `fgrep text` | Search inside files (Enter view · Ctrl+E vim · Ctrl+O VS Code) |
| `fk` | Find a program → force-quit it |

In any list: type to filter · arrow keys to move · **Enter** to pick · **Esc** to cancel · **Ctrl+/** to show or hide the preview.
