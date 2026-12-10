# NeoGlass — two-line glass prompt (cyan / violet).
#   ╭─ [ 🐍 venv 3.12 ] user in ~/path on ⎇ branch ✓   took 3.4s   (pill only inside a Python venv)
#   ╰─❯
# One git call per prompt, no external tools.

setopt prompt_subst
zmodload zsh/datetime 2>/dev/null

typeset -g _ng_cmd_start=0 _ng_took="" _ng_git="" _ng_venv="" _ng_venv_for=""
# the venv is shown by the prompt's pill instead of activate's plain "(name) " prefix
export VIRTUAL_ENV_DISABLE_PROMPT=1

_ng_preexec() { _ng_cmd_start=$EPOCHREALTIME }

_ng_precmd() {
  # command duration (only shown when > 2s)
  _ng_took=""
  if (( _ng_cmd_start > 0 )); then
    local d=$(( EPOCHREALTIME - _ng_cmd_start ))
    if (( d >= 2 )); then
      local t
      if (( d >= 60 )); then t=$(LC_ALL=C printf '%dm%02ds' $((d/60)) $((d%60)))
      else t=$(LC_ALL=C printf '%.1fs' $d); fi
      _ng_took="  %F{#6b7688}took%f %F{#ffc85a}$t%f"
    fi
    _ng_cmd_start=0
  fi

  # Python venv pill: name + version from pyvenv.cfg, re-read only when the venv changes
  if [[ $VIRTUAL_ENV != $_ng_venv_for ]]; then
    _ng_venv_for=$VIRTUAL_ENV _ng_venv=""
    if [[ -n $VIRTUAL_ENV ]]; then
      local name=${VIRTUAL_ENV_PROMPT:-${VIRTUAL_ENV:t}} ver="" cfg
      name=${${${name# }%% }#\(}; name=${name%\)*}
      [[ $name == .venv || $name == venv ]] && name=${VIRTUAL_ENV:h:t}
      for cfg in ${(f)"$(<$VIRTUAL_ENV/pyvenv.cfg)"}; do
        [[ $cfg == version*=* ]] && { ver=${${cfg#*= }%.*}; break; }
      done 2>/dev/null
      [[ -n $ver ]] && ver=" %F{#8a93a8}$ver%f"
      _ng_venv="%F{#ff7dd0}[%f 🐍 %F{#e2f0fa}$name%f$ver %F{#ff7dd0}]%f "
    fi
  fi

  # git: branch + dirty count, single fast call
  _ng_git=""
  local out branch line n=0 ahead=0 behind=0
  out=$(git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null) || return
  for line in ${(f)out}; do
    case $line in
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '# branch.ab '*)   local ab=(${=line#\# branch.ab }); ahead=${ab[1]#+}; behind=${ab[2]#-} ;;
      '#'*) ;;
      *) (( n++ )) ;;
    esac
  done
  [[ $branch == '(detached)' ]] && branch=$(git rev-parse --short HEAD 2>/dev/null)
  local st
  if (( n == 0 )); then st='%F{#40e6aa}✓%f'; else st="%F{#ffc85a}±$n%f"; fi
  (( ahead ))  && st+=" %F{#00e5ff}↑$ahead%f"
  (( behind )) && st+=" %F{#a78bfa}↓$behind%f"
  _ng_git=" %F{#6b7688}on%f %F{#a78bfa}⎇ $branch%f $st"
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _ng_preexec
add-zsh-hook precmd  _ng_precmd

PROMPT='%F{#00e5ff}╭─%f ${_ng_venv}%F{#a78bfa}%n%f %F{#6b7688}in%f %F{#00e5ff}%~%f${_ng_git}${_ng_took}
%(?.%F{#00e5ff}.%F{#ff5582})╰─❯%f '
RPROMPT=''
