# =============================================================================
#  ~/.zshrc: cross-platform (macOS + Linux)
#  Source of truth: ~/.dotfiles/zshrc (symlinked to ~/.zshrc by install.sh)
#
#  Tools: fzf · zoxide · ripgrep (rg) · bat
#  Keys: Ctrl+F (files) · Ctrl+G (folders) · Ctrl+R (history)
#  Commands: z · fgrep · fk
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
autoload -Uz compinit && compinit

# Emacs keymap. Without it, zsh switches to vi mode when $EDITOR is vim.
bindkey -e

# Neovim: the default editor, and `vim` opens it. `\vim` still runs plain vim.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
  export VISUAL=nvim
  alias vim='nvim'
fi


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
# 5. fzf: look and feel, and the lists we search
# -----------------------------------------------------------------------------
# Defaults for every fzf list. Ctrl+/ shows or hides the preview pane.
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border --info=inline \
--bind 'ctrl-/:toggle-preview'"

# Places not worth searching: tool caches, the trash, dependency folders,
# and macOS's huge ~/Library (the leading / means "only at the top level").
_RG_SKIP=(
  --glob '!.git' --glob '!node_modules' --glob '!.cache'
  --glob '!.npm' --glob '!.Trash' --glob '!/Library'
)

# Every file under the current folder (respects .gitignore).
__list_files() {
  rg --files --hidden --follow "${_RG_SKIP[@]}" 2>/dev/null
}

# Every folder under the current folder (skips hidden ones and node_modules).
__list_folders() {
  find . -mindepth 1 \( -name '.*' -o -name node_modules -o -path ./Library \) -prune \
         -o -type d -print 2>/dev/null | cut -c3-
}

# Previews: syntax-highlighted file on the right, or a folder's contents.
if [[ -n $_BAT_CMD ]]; then
  _FILE_PREVIEW="$_BAT_CMD --color=always --style=numbers --line-range=:500 {}"
else
  _FILE_PREVIEW="head -500 {}"
fi
if (( IS_MAC )); then
  _FOLDER_PREVIEW="ls -G {}"
else
  _FOLDER_PREVIEW="ls --color=always {}"
fi
_PREVIEW_WINDOW="right,60%,border-left"

# Ctrl+R: press ? to see a long command in full.
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window 'down,3,hidden,wrap' \
--bind '?:toggle-preview'"

# Load fzf's Ctrl+R history search (fzf 0.48+ has `fzf --zsh`; older versions
# ship separate files). fzf also binds Ctrl+T and Alt+C; we give those keys
# back to zsh's defaults below so there's only one way to do each thing.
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
  bindkey '^T' transpose-chars
  bindkey '\ec' capitalize-word
  # fzf also takes over Tab. Give Tab back to plain zsh completion
  # (names in the current folder only, the way it was before).
  bindkey '^I' expand-or-complete
fi


# -----------------------------------------------------------------------------
# 6. Ctrl+F (files) and Ctrl+G (folders)
#
#    On an empty prompt they OPEN what you pick.
#    Partway through a command (e.g. `cp `) they PASTE its path instead.
#    When opening, the real command (cd, bat, vim, code, open) is typed out
#    and run for you, so it also lands in your history.
# -----------------------------------------------------------------------------
# Files that open in an app (Preview, etc.) rather than in the terminal.
_opens_in_app() {
  [[ ${1:e:l} == (png|jpg|jpeg|gif|webp|heic|bmp|tif|tiff|svg|ico|pdf|mp4|mov|mp3|wav|m4a|doc|docx|xls|xlsx|ppt|pptx|key|pages|numbers|zip|dmg) ]]
}

# Ctrl+F: find a file
_pick_file() {
  local out key file dir

  if [[ -n $BUFFER ]]; then
    file=$(__list_files | fzf --header 'Enter: paste path · Esc: cancel' \
             --preview "$_FILE_PREVIEW" --preview-window "$_PREVIEW_WINDOW")
    [[ -n $file ]] && LBUFFER+="${(q)file} "
    zle reset-prompt
    return
  fi

  out=$(__list_files | fzf --expect=ctrl-e,ctrl-g \
          --header 'Enter: open · Ctrl+E: vim · Ctrl+G: go to its folder' \
          --preview "$_FILE_PREVIEW" --preview-window "$_PREVIEW_WINDOW")
  key=${out%%$'\n'*}         # which key was pressed (empty = Enter)
  file=${out#*$'\n'}         # the file that was picked
  if [[ -z $out || -z $file ]]; then
    zle reset-prompt
    return
  fi

  dir=${file:h}
  case $key in
    ctrl-e) BUFFER="${EDITOR:-vim} ${(q)file}" ;;
    ctrl-g) BUFFER="cd ${(q)dir}" ;;
    *)
      if _opens_in_app "$file"; then
        BUFFER="open ${(q)file}"
      else
        BUFFER="${_BAT_CMD:-less} ${(q)file}"
      fi
      ;;
  esac
  zle accept-line
}
zle -N _pick_file
bindkey '^F' _pick_file

# Ctrl+G: find a folder
_pick_folder() {
  local dir

  if [[ -n $BUFFER ]]; then
    dir=$(__list_folders | fzf --header 'Enter: paste path · Esc: cancel' \
            --preview "$_FOLDER_PREVIEW" --preview-window "$_PREVIEW_WINDOW")
    [[ -n $dir ]] && LBUFFER+="${(q)dir} "
    zle reset-prompt
    return
  fi

  dir=$(__list_folders | fzf --header 'Enter: go there · Esc: cancel' \
          --preview "$_FOLDER_PREVIEW" --preview-window "$_PREVIEW_WINDOW")
  if [[ -z $dir ]]; then
    zle reset-prompt
    return
  fi

  BUFFER="cd ${(q)dir}"
  zle accept-line
}
zle -N _pick_folder
bindkey '^G' _pick_folder


# -----------------------------------------------------------------------------
# 7. Commands: fgrep and fk
# -----------------------------------------------------------------------------
# fgrep shadows the old `grep -F` command. Use `grep -F` for that.
unalias fgrep fk 2>/dev/null

# fgrep <text> [folder...]: search inside files.
#   Enter  read the file here, at the match (q to come back to the list)
#   Ctrl+E edit in vim at the match        Ctrl+G go to the file's folder
fgrep() {
  if (( $# == 0 )); then
    print -u2 "usage: fgrep <text> [folder...]"
    return 1
  fi

  # {1} is the file and {2} the line number ("path/to/file:42:matched text").
  local preview view
  if [[ -n $_BAT_CMD ]]; then
    preview="$_BAT_CMD --color=always --style=numbers --highlight-line {2} -- {1}"
    view="$_BAT_CMD --color=always --style=numbers --highlight-line {2} -- {1} | less -R +{2}g -j.3 > /dev/tty"
  else
    preview="cat -n -- {1}"
    view="less -N +{2}g -j.3 -- {1} > /dev/tty"
  fi

  local out
  out=$(rg --line-number --no-heading --color=always --smart-case \
           --hidden "${_RG_SKIP[@]}" -- "$@" |
        fzf --ansi --delimiter=: --expect=ctrl-g \
            --header 'Enter: view · Ctrl+E: vim · Ctrl+G: go to its folder' \
            --preview "$preview" \
            --preview-window "$_PREVIEW_WINDOW,+{2}+3/3,~3" \
            --bind "enter:execute($view)" \
            --bind 'ctrl-e:execute(${EDITOR:-vim} +{2} {1} < /dev/tty > /dev/tty)')

  # Ctrl+G: go to the folder of the highlighted match.
  if [[ ${out%%$'\n'*} == ctrl-g ]]; then
    local hit file
    hit=$(print -r -- "${out#*$'\n'}" | sed $'s/\x1b\\[[0-9;]*[mK]//g')
    file=${hit%%:*}
    cd -- "${file:h}"
  fi
  return 0
}

# fk [name]: find running program(s) and force-quit them (kill -9).
# Tab selects several. You're always asked y/N first.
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
# 8. Machine-specific settings (not in git): paths, keys, prompt
# -----------------------------------------------------------------------------
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"


# -----------------------------------------------------------------------------
# 9. zoxide: `z <part of a folder name>` jumps to folders you've visited.
#    zoxide's docs say to run this last. We drop its `zi` to keep things simple.
# -----------------------------------------------------------------------------
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
  unfunction zi 2>/dev/null
  unalias zi 2>/dev/null
fi

# Word jumping: Ctrl+arrows (Linux) and Option+arrows (Mac)
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

