# =============================================================================
#  ~/.zshrc: cross-platform (macOS + Linux)
#  Source of truth: ~/dotfiles/zshrc (symlinked to ~/.zshrc by install.sh)
#
#  Tools: fzf · zoxide · ripgrep (rg) · bat
#  Custom functions: f · fd · fgrep · fk  (see section 6)
# =============================================================================


# -----------------------------------------------------------------------------
# 1. OS detection
# -----------------------------------------------------------------------------
IS_MAC=0
IS_LINUX=0
case "$OSTYPE" in
  darwin*) IS_MAC=1 ;;
  linux*)  IS_LINUX=1 ;;
esac


# -----------------------------------------------------------------------------
# 2. PATH
# -----------------------------------------------------------------------------
# Homebrew: Apple Silicon, Intel Mac, or Linuxbrew (whichever exists first).
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $_brew ]]; then
    eval "$("$_brew" shellenv)"
    break
  fi
done
unset _brew

# User-local bins come first. install.sh may put zoxide, a `bat` shim, or a
# newer fzf here. The (N-/) qualifier adds a dir only if it exists.
typeset -U path                      # keep PATH free of duplicates
path=(
  "$HOME/.local/bin"(N-/)
  "$HOME/.fzf/bin"(N-/)
  $path
)


# -----------------------------------------------------------------------------
# 3. Core shell behaviour
# -----------------------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY       # save timestamps
setopt SHARE_HISTORY          # share history across open terminals
setopt HIST_IGNORE_ALL_DUPS   # drop older duplicates
setopt HIST_IGNORE_SPACE      # a leading space keeps a command out of history
setopt HIST_REDUCE_BLANKS
setopt AUTO_CD                # type a directory name to cd into it
setopt INTERACTIVE_COMMENTS   # allow # comments at the prompt

# Emacs keymap. Without it, zsh switches to vi mode when $EDITOR is vim.
bindkey -e

autoload -Uz compinit && compinit


# -----------------------------------------------------------------------------
# 4. OS-specific glue: `open`, and bat vs. batcat
# -----------------------------------------------------------------------------
if (( IS_LINUX )); then
  # macOS-style `open` on Linux: detached, quiet, and works with several args.
  open() {
    if ! command -v xdg-open >/dev/null 2>&1; then
      print -u2 "open: xdg-open not found (install xdg-utils)"
      return 1
    fi
    local target
    for target in "$@"; do
      xdg-open "$target" >/dev/null 2>&1 &!
    done
  }

  # Debian/Ubuntu ship bat as `batcat`.
  if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
    alias bat='batcat'
  fi
fi

# fzf preview commands run in a subshell where aliases don't exist, so we
# store the real binary name for them.
if   command -v bat    >/dev/null 2>&1; then _BAT_CMD=bat
elif command -v batcat >/dev/null 2>&1; then _BAT_CMD=batcat
else                                         _BAT_CMD=""
fi


# -----------------------------------------------------------------------------
# 5. fzf configuration
# -----------------------------------------------------------------------------
# File list: ripgrep is fast, respects .gitignore, includes dotfiles, and
# skips .git/.
export FZF_DEFAULT_COMMAND="rg --files --hidden --follow --glob '!.git'"

# Defaults that apply to every fzf call. The bat preview is not set here,
# because Ctrl+R (history) and fk (processes) are not files and would get a
# useless empty preview pane.
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border --info=inline \
--bind 'ctrl-/:toggle-preview'"

# Split-screen preview: file list on the left, syntax-highlighted file on the
# right. Shared by Ctrl+T, f and fd. Toggle the pane with Ctrl+/.
if [[ -n $_BAT_CMD ]]; then
  _FZF_FILE_PREVIEW="$_BAT_CMD --color=always --style=numbers,changes --line-range=:500 {}"
else
  _FZF_FILE_PREVIEW="head -500 {}"
fi
_FZF_PREVIEW_WINDOW="right,60%,border-left"

# Ctrl+T: paste the selected file path(s) onto the command line
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview '$_FZF_FILE_PREVIEW' --preview-window '$_FZF_PREVIEW_WINDOW'"

# Ctrl+R: search shell history. Press ? to see a long command in full.
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window 'down,3,hidden,wrap' \
--bind '?:toggle-preview'"

# Alt+C (Option+C): cd into a subdirectory, with a preview of its contents
if command -v tree >/dev/null 2>&1; then
  export FZF_ALT_C_OPTS="--preview 'tree -C -L 2 {} | head -200'"
elif (( IS_MAC )); then
  export FZF_ALT_C_OPTS="--preview 'ls -laG {} | head -200'"
else
  export FZF_ALT_C_OPTS="--preview 'ls -la --color=always {} | head -200'"
fi

# Load the key bindings (Ctrl+T, Ctrl+R, Alt+C) and ** tab completion.
# fzf 0.48+ provides `fzf --zsh`. Older distro packages ship separate files.
if command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    for _dir in \
      /usr/share/doc/fzf/examples \
      /usr/share/fzf/shell \
      /usr/share/fzf \
      /usr/local/opt/fzf/shell \
      /opt/homebrew/opt/fzf/shell
    do
      if [[ -r $_dir/key-bindings.zsh ]]; then
        source "$_dir/key-bindings.zsh"
        [[ -r $_dir/completion.zsh ]] && source "$_dir/completion.zsh"
        break
      fi
    done
    unset _dir
  fi

  # Ctrl+F: same file finder as Ctrl+T ("F" for find).
  (( $+widgets[fzf-file-widget] )) && bindkey '^F' fzf-file-widget

  # macOS: unless the terminal is set to "Use Option as Meta key",
  # Option+C types "ç". Bind that character to the cd widget too.
  if (( IS_MAC )) && (( $+widgets[fzf-cd-widget] )); then
    bindkey 'ç' fzf-cd-widget
  fi
fi


# -----------------------------------------------------------------------------
# 6. Custom fuzzy functions
# -----------------------------------------------------------------------------
# These names shadow two existing commands:
#   fd    -> the `fd` (fd-find) tool, if you install it later. Use `command fd`.
#   fgrep -> the legacy `grep -F`. Use `grep -F` (or `command fgrep`).
unalias f fd fgrep fk 2>/dev/null

# f [query]: fuzzy-find a file (with preview) and open it in the default app
f() {
  local file
  file=$(fzf --query="$*" --select-1 --exit-0 \
             --preview "$_FZF_FILE_PREVIEW" \
             --preview-window "$_FZF_PREVIEW_WINDOW") || return
  [[ -n $file ]] && open "$file"
}

# fd [query]: fuzzy-find a file and cd into its parent directory
fd() {
  local file
  file=$(fzf --query="$*" --select-1 --exit-0 \
             --preview "$_FZF_FILE_PREVIEW" \
             --preview-window "$_FZF_PREVIEW_WINDOW") || return
  [[ -n $file ]] && cd -- "${file:h}"
}

# fgrep <pattern> [path...]: ripgrep for text, fuzzy-filter the matches with a
# preview that highlights the matching line. Enter reads the file right here
# in the terminal; Ctrl+E edits it in vim ($EDITOR if set) at that line;
# Ctrl+O opens it in VS Code at that line.
fgrep() {
  if (( $# == 0 )); then
    print -u2 "usage: fgrep <pattern> [path...]"
    return 1
  fi

  local preview
  if [[ -n $_BAT_CMD ]]; then
    preview="$_BAT_CMD --color=always --style=numbers --highlight-line {2} -- {1}"
  else
    preview="cat -n -- {1}"
  fi

  # Enter: read the whole file in the terminal, scrolled to the matching line.
  # Press q to come back to the list.
  local view
  if [[ -n $_BAT_CMD ]]; then
    view="$_BAT_CMD --color=always --style=numbers --highlight-line {2} -- {1} | less -R +{2}g -j.3"
  else
    view="less -N +{2}g -j.3 -- {1}"
  fi

  # Each result line looks like "path/to/file:42:matched text",
  # so {1} is the file and {2} is the line number.
  rg --line-number --no-heading --color=always --smart-case \
     --hidden --glob '!.git' -- "$@" |
  fzf --ansi --delimiter=: \
      --header 'Enter: view · Ctrl+E: edit in vim · Ctrl+O: VS Code · Esc: quit' \
      --preview "$preview" \
      --preview-window "$_FZF_PREVIEW_WINDOW,+{2}+3/3,~3" \
      --bind "enter:execute($view)" \
      --bind 'ctrl-e:execute(${EDITOR:-vim} +{2} {1})' \
      --bind 'ctrl-o:execute-silent(code -g {1}:{2})'
  return 0
}

# fk [query]: fuzzy-find running process(es) and force-kill them (SIGKILL).
# Press Tab to select several. You are asked to confirm before anything is killed.
fk() {
  local pids
  pids=$(ps -eo pid,user,%cpu,%mem,command |
         fzf --multi --header-lines=1 --query="$*" \
             --header='Tab: select multiple · Enter: kill -9' \
             --preview 'ps -o pid,ppid,etime,command -p {1}' \
             --preview-window 'down,4,wrap' |
         awk '{print $1}')
  [[ -z $pids ]] && return 0

  local -a pid_list=(${(f)pids})
  ps -o pid,user,command -p "${(j:,:)pid_list}"
  if read -q "?Force-kill (kill -9) the process(es) above? [y/N] "; then
    print
    kill -9 "${pid_list[@]}"
  else
    print
    return 1
  fi
}



# -----------------------------------------------------------------------------
# 7. Machine-specific overrides (not tracked in git)
# -----------------------------------------------------------------------------
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"


# -----------------------------------------------------------------------------
# 8. zoxide: provides `z <dir>` and `zi` (interactive, via fzf)
#    zoxide's docs say to run this last.
# -----------------------------------------------------------------------------
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi
