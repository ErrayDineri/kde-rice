# NeoGlass key bindings — word deletion + editor-style Shift selection.
# Remove this file to undo everything here.

# ---------- word deletion ----------
bindkey '^H'      backward-kill-word   # Ctrl+Backspace -> delete previous word
bindkey '^[^?'    backward-kill-word   # Alt+Backspace
bindkey '^[[3;5~' kill-word            # Ctrl+Suppr     -> delete next word
WORDCHARS=${WORDCHARS//[\/.\-_]/}      # stop at / . - _

# ---------- selection (like a text editor) ----------
# Shift+arrows: by character. Ctrl+Shift+arrows: by word. Shift+Home/End: to line edge.
# The selection is mirrored to the clipboard, so Konsole's Ctrl+Shift+C / Ctrl+Shift+V just work.

typeset -g _ng_last_copied=""

_ng_sync_clipboard() {
  ((REGION_ACTIVE)) || return
  local s=$(( MARK < CURSOR ? MARK : CURSOR )) e=$(( MARK > CURSOR ? MARK : CURSOR ))
  local sel=${BUFFER[s+1,e]}
  [[ -n $sel && $sel != $_ng_last_copied ]] || return
  _ng_last_copied=$sel
  print -rn -- "$sel" | wl-copy 2>/dev/null &!     # background: never blocks typing
}

_ng_select() {
  ((REGION_ACTIVE)) || zle set-mark-command
  zle "$1"
  _ng_sync_clipboard
}
_ng_deselect() { REGION_ACTIVE=0; zle "$1" }

for _w in backward-char forward-char backward-word forward-word beginning-of-line end-of-line; do
  eval "_ng_sel_$_w() { _ng_select $_w }; _ng_mv_$_w() { _ng_deselect $_w }"
  zle -N _ng_sel_$_w; zle -N _ng_mv_$_w
done
unset _w

bindkey '^[[1;2D' _ng_sel_backward-char      # Shift+Left
bindkey '^[[1;2C' _ng_sel_forward-char       # Shift+Right
bindkey '^[[1;6D' _ng_sel_backward-word      # Ctrl+Shift+Left
bindkey '^[[1;6C' _ng_sel_forward-word       # Ctrl+Shift+Right
bindkey '^[[1;2H' _ng_sel_beginning-of-line  # Shift+Home
bindkey '^[[1;2F' _ng_sel_end-of-line        # Shift+End

bindkey '^[[D'    _ng_mv_backward-char
bindkey '^[[C'    _ng_mv_forward-char
bindkey '^[OD'    _ng_mv_backward-char
bindkey '^[OC'    _ng_mv_forward-char
bindkey '^[[1;5D' _ng_mv_backward-word       # Ctrl+Left
bindkey '^[[1;5C' _ng_mv_forward-word        # Ctrl+Right
bindkey '^[[H'    _ng_mv_beginning-of-line
bindkey '^[[F'    _ng_mv_end-of-line

# Backspace / Suppr remove the selection when there is one
_ng_backspace() { if ((REGION_ACTIVE)); then zle kill-region; REGION_ACTIVE=0; else zle backward-delete-char; fi }
_ng_delete()    { if ((REGION_ACTIVE)); then zle kill-region; REGION_ACTIVE=0; else zle delete-char; fi }
zle -N _ng_backspace; zle -N _ng_delete
bindkey '^?'    _ng_backspace
bindkey '^[[3~' _ng_delete

# Typing or pasting over a selection replaces it
_ng_self_insert() {
  if ((REGION_ACTIVE)); then zle kill-region; REGION_ACTIVE=0; fi
  zle .self-insert
}
zle -N self-insert _ng_self_insert

_ng_paste() {
  if ((REGION_ACTIVE)); then zle kill-region; REGION_ACTIVE=0; fi
  zle .bracketed-paste
}
zle -N bracketed-paste _ng_paste

# Alt+X cuts the selection (it is already on the clipboard)
_ng_cut() { ((REGION_ACTIVE)) && { zle kill-region; REGION_ACTIVE=0 } }
zle -N _ng_cut
bindkey '^[x' _ng_cut

zle_highlight=(region:bg=#3b2f7a,fg=#ffffff paste:none)

# Ctrl+Shift+C (the NeoGlass keytab sends it as Alt+C when there is no mouse selection):
# copy the keyboard selection and clear the highlight — never acts as Ctrl+C.
_ng_copy() {
  if ((REGION_ACTIVE)); then
    _ng_last_copied=""; _ng_sync_clipboard; REGION_ACTIVE=0
  fi
}
zle -N _ng_copy
bindkey '^[c' _ng_copy        # Ctrl+Shift+C (keytab sends Alt+C) / Alt+C

# bat: cat never pages (config), but man pages still open in a pager
if (( $+commands[batcat] )); then
  export MANPAGER="sh -c 'col -bx | batcat -l man -p --paging=always'"
fi

# cat: Markdown / README files are rendered by bin/mdcat: glow (NeoGlass style, ~15 ms)
# plus linked local images drawn inline with chafa;
# everything else goes to bat. Piped output (cat x.md | grep) stays raw text.
# Use rcat for the real /usr/bin/cat.
if (( $+commands[batcat] )); then
  unalias cat 2>/dev/null
  _NG_GLOW_STYLE=$HOME/projects/kde-rice/glow/neoglass.json
  function cat {
    if [[ -t 1 && $# -gt 0 ]] && (( $+commands[glow] )); then
      local f all_md=1
      for f in "$@"; do
        [[ -f $f && ( ${f:l} == *.md || ${f:l} == *.markdown || ${${f:t}:l} == readme* ) ]] || { all_md=0; break; }
      done
      if (( all_md )); then
        local r=$HOME/projects/kde-rice/bin/mdcat
        if (( $# == 1 )); then COLUMNS=$COLUMNS LINES=$LINES $r "$1"; return; fi
        for f in "$@"; do     # header per file, like bat
          print -P "%F{#3d4a66}───%f %B${f:t}%b %F{#3d4a66}───%f"
          COLUMNS=$COLUMNS LINES=$LINES $r "$f"
        done
        return
      fi
    fi
    batcat "$@"
  }
fi

# History menu (Up arrow): load our copy of zsh-autocomplete's history-lines completion first,
# which doesn't append ';' to recalled commands. Re-check it after updating zsh-autocomplete.
fpath=($HOME/projects/kde-rice/shell/zsh-functions $fpath)
unfunction _autocomplete__history_lines 2>/dev/null; autoload -Uz _autocomplete__history_lines

# Completion / history menus: selected row in NeoGlass magenta instead of a white reverse-video bar
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS} 'ma=48;5;162;38;5;231;1'
