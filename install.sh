#!/usr/bin/env bash
# ============================================================
#  Terminal Theme — v11.0
#  Theme created by VisaneYTB  (github.com/VisaneYTB)
#  Works on Termux and Linux (apt/dnf/pacman/zypper)
#  Install : bash install.sh
#  Usage   : theme (interactive menu)
# ============================================================

set -e

UPDATE_MODE=0
[ "$1" = "--update" ] && UPDATE_MODE=1

# ---------- OS DETECTION ----------
TT_OS="linux"
TT_PKG=""
TT_PREFIX=""
TT_APT_UPDATED=0
if [ -n "$TERMUX_VERSION" ] || [ -d /data/data/com.termux ]; then
    TT_OS="termux"
    TT_PREFIX="/data/data/com.termux/files/usr"
elif command -v apt >/dev/null 2>&1; then
    TT_OS="debian"; TT_PKG="apt"
elif command -v dnf >/dev/null 2>&1; then
    TT_OS="fedora"; TT_PKG="dnf"
elif command -v pacman >/dev/null 2>&1; then
    TT_OS="arch"; TT_PKG="pacman"
elif command -v zypper >/dev/null 2>&1; then
    TT_OS="suse"; TT_PKG="zypper"
fi

_tt_install() {
    local -a privilege=()
    if [ "$(id -u)" -ne 0 ]; then
        if command -v sudo >/dev/null 2>&1; then
            privilege=(sudo)
        else
            echo "✘ Root access is required to install packages (install sudo or run as root)." >&2
            return 1
        fi
    fi
    if [ "$TT_PKG" = "apt" ] && [ "$TT_APT_UPDATED" = 0 ]; then
        "${privilege[@]}" apt-get update || return 1
        TT_APT_UPDATED=1
    fi
    case $TT_PKG in
        apt)    "${privilege[@]}" apt-get install -y --no-install-recommends "$@" ;;
        dnf)    "${privilege[@]}" dnf install -y "$@" ;;
        pacman) "${privilege[@]}" pacman -S --needed --noconfirm "$@" ;;
        zypper) "${privilege[@]}" zypper --non-interactive install -y "$@" ;;
        *)      echo "✘ Unknown package manager — install manually: $*" >&2; return 1 ;;
    esac
}

echo "→ Detected: $TT_OS ${TT_PKG:+(pkg: $TT_PKG)}"

if [ "$UPDATE_MODE" = 1 ]; then
    echo "[1/5] Packages... (already installed, skipped)"
else
    echo "[1/5] Packages..."
    if [ "$TT_OS" = "termux" ]; then
        pkg update -y
        pkg install -y zsh git curl figlet toilet ncurses-utils unzip termux-api fastfetch
    else
        _tt_install zsh git curl || { echo "✘ Required packages could not be installed."; exit 1; }
        _tt_install figlet || echo "⚠ figlet is optional and was not installed."
        _tt_install toilet || echo "⚠ toilet is optional and was not installed."
        case $TT_PKG in
            apt)    _tt_install ncurses-bin || echo "⚠ ncurses-bin is optional and was not installed." ;;
            dnf|pacman) _tt_install ncurses || echo "⚠ ncurses is optional and was not installed." ;;
            zypper) _tt_install ncurses-utils || echo "⚠ ncurses-utils is optional and was not installed." ;;
        esac
        _tt_install unzip || echo "⚠ unzip is optional and was not installed."
        _tt_install fastfetch || echo "⚠ fastfetch is optional and was not installed."
        _tt_install aspell || echo "⚠ aspell is optional and was not installed."
    fi
fi

echo "[2/5] Oh My Zsh + plugins..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

PLUGINS="$HOME/.oh-my-zsh/custom/plugins"
mkdir -p "$PLUGINS"
for p in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    [ -d "$PLUGINS/$p" ] || git clone --depth 1 "https://github.com/zsh-users/$p" "$PLUGINS/$p"
done

echo "[3/5] Configuring ~/.zshrc..."
if [ -f "$HOME/.zshrc" ] && ! grep -q 'terminal-theme.conf' "$HOME/.zshrc"; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.backup.$(date +%s)"
    echo "     (old config saved as ~/.zshrc.backup.*)"
fi

cat > "$HOME/.zshrc" <<'ZSHRC_EOF'
# ============================================================
#  1) SETTINGS
# ============================================================
export PATH="$HOME/.local/bin:$PATH"
TT_CONF="$HOME/.terminal-theme.conf"
TT_PROFILES="$HOME/.terminal-theme.d"
TT_ALIASES="$HOME/.terminal-theme.aliases"
TT_QUOTES="$HOME/.terminal-theme.quotes"
TT_RMGUARD="$HOME/.terminal-theme.rmguard.zsh"

TT_VERSION="11.0"
TT_AUTHOR="VisaneYTB"
TT_REPO="VisaneYTB/terminal-theme"
TT_REPO_BRANCH="main"
TT_REPO_FILE="install.sh"
TT_INSTALLED="$HOME/.terminal-theme.installed.sh"

# --- OS detection (zsh side) ---
TT_OS="linux"
if [[ -n $TERMUX_VERSION || -d /data/data/com.termux ]]; then TT_OS="termux"; fi

typeset -a _tt_vars=(
  TT_TEXT TT_TAGLINE TT_FONT TT_GRADIENT TT_GRAD_DIR TT_GRAD_REV TT_SHAPE TT_MOTIF TT_ALIGN TT_LINECHAR
  TT_FRAME_WIDTH
  TT_LOGO TT_LOGO_POSITION TT_RANDOM_LOGO TT_ART_FILE TT_CASE TT_FILTER TT_SPACING TT_MARGIN_TOP TT_MARGIN_BOTTOM
  TT_BANNER_SHADOW TT_BANNER_SCANLINE
  TT_INFO TT_INFO_ITEMS TT_ANIM TT_BANNER_ON_START TT_STARTUP_CMD
  TT_USER TT_HOST TT_STYLE TT_SYMBOL TT_PROMPT_SEPARATOR TT_PROMPT_PREFIX TT_PROMPT_SUFFIX
  TT_CMD_NUM TT_EXIT_CODE
  TT_C_FRAME TT_C_USER TT_C_HOST TT_C_PATH TT_C_SYMBOL TT_C_GIT TT_C_ERR
  TT_BRACKETS TT_PATH_MODE TT_SHOW_TIME TT_TIME_FMT TT_SHOW_GIT TT_GIT_DIRTY
  TT_SHOW_STATUS TT_STATUS_CODE TT_ROOT_PREFIX TT_NEWLINE
  TT_SHOW_DURATION TT_DUR_MIN TT_SHOW_VENV TT_SHOW_JOBS TT_BOLD
  TT_HIST_SIZE TT_HIST_DEDUP TT_HIST_SHARE TT_AUTOCD TT_CORRECT TT_CASEINS TT_NOBEEP TT_SUGGEST_COLOR
  TT_PAD TT_VPAD TT_FRAME_COLOR TT_TAG_COLOR TT_INFO_COLOR
  TT_LS_THEME TT_VI_MODE TT_EDITOR TT_SCHEME
  TT_AUTOSUGGEST TT_SYNTAX_HL TT_COMPLETIONS TT_MENU_PREVIEW TT_RAW_MODE
  TT_HEADER_SIZE TT_FONT_SIZE TT_AUTO_UPDATE TT_SOUND TT_CURSOR_BLINK
  TT_TERM_OPACITY TT_TERM_PADDING TT_TERM_SCROLLBACK
  TT_CLEAR_BANNER TT_CLEAR_DELAY TT_NOTIFY_LONG TT_LONG_SEC TT_AUTOLS TT_AUTOLS_CMD
  TT_WELCOME_MSG TT_EXIT_MSG TT_CONFIRM_RM TT_PROMPT_TRANSIENT TT_DIR_COLOR
  TT_ALIAS_MARKERS TT_TIMESTAMP TT_HIST_IGNORE_SPACE
  TT_SHOW_BATTERY TT_SHOW_NETWORK TT_PROMPT_CHAR TT_PYTHON_VENV TT_SPELLCHECK
  TT_PROFILE_AUTO
)

_tt_defaults() {
  TT_TEXT=H4CK3R
  TT_TAGLINE=''
  TT_FONT=auto
  TT_GRADIENT=fire
  TT_GRAD_DIR=vertical
  TT_GRAD_REV=off
  TT_SHAPE=lines
  TT_MOTIF=none
  TT_ALIGN=center
  TT_LINECHAR='━'
  TT_FRAME_WIDTH=content
  TT_LOGO=none
  TT_LOGO_POSITION=above
  TT_RANDOM_LOGO=off
  TT_ART_FILE=''
  TT_CASE=normal
  TT_FILTER=none
  TT_SPACING=default
  TT_MARGIN_TOP=0
  TT_MARGIN_BOTTOM=1
  TT_BANNER_SHADOW=off
  TT_BANNER_SCANLINE=off
  TT_INFO=off
  TT_INFO_ITEMS='user date'
  TT_ANIM=off
  TT_BANNER_ON_START=on
  TT_STARTUP_CMD=''
  TT_USER=h4ck3r
  TT_HOST=terminal
  TT_STYLE=box
  TT_SYMBOL='❯❯❯'
  TT_PROMPT_SEPARATOR=''
  TT_PROMPT_PREFIX=''
  TT_PROMPT_SUFFIX=''
  TT_CMD_NUM=off
  TT_EXIT_CODE=off
  TT_C_FRAME=red
  TT_C_USER=magenta
  TT_C_HOST=cyan
  TT_C_PATH=white
  TT_C_SYMBOL=green
  TT_C_GIT=yellow
  TT_C_ERR=red
  TT_BRACKETS=on
  TT_PATH_MODE=full
  TT_SHOW_TIME=off
  TT_TIME_FMT='%H:%M'
  TT_SHOW_GIT=on
  TT_GIT_DIRTY=off
  TT_SHOW_STATUS=on
  TT_STATUS_CODE=off
  TT_ROOT_PREFIX=on
  TT_NEWLINE=off
  TT_SHOW_DURATION=off
  TT_DUR_MIN=3
  TT_SHOW_VENV=off
  TT_SHOW_JOBS=off
  TT_BOLD=off
  TT_HIST_SIZE=5000
  TT_HIST_DEDUP=on
  TT_HIST_SHARE=off
  TT_AUTOCD=off
  TT_CORRECT=off
  TT_CASEINS=on
  TT_NOBEEP=on
  TT_SUGGEST_COLOR=8
  TT_AUTOSUGGEST=on
  TT_SYNTAX_HL=on
  TT_COMPLETIONS=on
  TT_MENU_PREVIEW=on
  TT_RAW_MODE=off
  TT_PAD=1
  TT_VPAD=0
  TT_FRAME_COLOR=gradient
  TT_TAG_COLOR=auto
  TT_INFO_COLOR=244
  TT_LS_THEME=default
  TT_VI_MODE=off
  TT_EDITOR=auto
  TT_SCHEME=termux
  TT_HEADER_SIZE=default
  TT_FONT_SIZE=default
  TT_AUTO_UPDATE=off
  TT_SOUND=off
  TT_CURSOR_BLINK=on
  TT_TERM_OPACITY=100
  TT_TERM_PADDING=0
  TT_TERM_SCROLLBACK=2000
  TT_CLEAR_BANNER=on
  TT_CLEAR_DELAY=0
  TT_NOTIFY_LONG=off
  TT_LONG_SEC=30
  TT_AUTOLS=off
  TT_AUTOLS_CMD='ls --color=auto -F'
  TT_WELCOME_MSG=''
  TT_EXIT_MSG=''
  TT_CONFIRM_RM=off
  TT_PROMPT_TRANSIENT=off
  TT_DIR_COLOR=blue
  TT_ALIAS_MARKERS=on
  TT_TIMESTAMP=off
  TT_HIST_IGNORE_SPACE=on
  TT_SHOW_BATTERY=off
  TT_SHOW_NETWORK=off
  TT_PROMPT_CHAR='$'
  TT_PYTHON_VENV=off
  TT_SPELLCHECK=off
  TT_PROFILE_AUTO=off
}

_tt_save_to() {
  local v
  for v in $_tt_vars; do
    print -r -- "${v}=${(q)${(P)v}}"
  done > "$1"
}
_tt_save() { _tt_save_to "$TT_CONF"; }

_tt_load_file() {
  setopt localoptions extendedglob
  local ln name val
  [[ -r $1 ]] || return 1
  while IFS= read -r ln || [[ -n $ln ]]; do
    [[ $ln == (#b)(TT_[A-Z0-9_]##)=(*) ]] || continue
    name=$match[1]; val=$match[2]
    if (( ${_tt_vars[(Ie)$name]} )); then
      typeset -g "$name=${(j: :)${(Q)${(z)val}}}"
    fi
  done < "$1"
  return 0
}

# Migrate old termux-theme config
if [[ -f $HOME/.termux-theme.conf && ! -f $TT_CONF ]]; then
  cp "$HOME/.termux-theme.conf" "$TT_CONF" 2>/dev/null || true
fi

_tt_defaults
_tt_load_file "$TT_CONF"

# ============================================================
#  2) OH MY ZSH
# ============================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=()
if [[ $TT_RAW_MODE != on ]]; then
  plugins=(git)
  [[ $TT_COMPLETIONS == on ]] && plugins=(zsh-completions $plugins)
  [[ $TT_AUTOSUGGEST == on ]] && plugins+=(zsh-autosuggestions)
  [[ $TT_SYNTAX_HL   == on ]] && plugins+=(zsh-syntax-highlighting)
fi
[[ -f $ZSH/oh-my-zsh.sh ]] && source $ZSH/oh-my-zsh.sh

setopt PROMPT_SUBST
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

alias ll='ls -lah --color=auto'
alias ls='ls --color=auto'
_tt_admin() {
  if (( EUID == 0 )); then
    command "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    print -u2 -- "Root access is required; install sudo or run as root."
    return 1
  fi
}
_tt_update_system() {
  if [[ $TT_OS == termux ]]; then
    pkg update -y && pkg upgrade -y
  elif command -v apt-get >/dev/null 2>&1; then
    _tt_admin apt-get update && _tt_admin apt-get upgrade -y
  elif command -v dnf >/dev/null 2>&1; then
    _tt_admin dnf upgrade -y
  elif command -v pacman >/dev/null 2>&1; then
    _tt_admin pacman -Syu --noconfirm
  elif command -v zypper >/dev/null 2>&1; then
    _tt_admin zypper --non-interactive refresh && _tt_admin zypper --non-interactive update
  else
    print -u2 -- "No supported package manager was found."
    return 1
  fi
}
alias update='_tt_update_system'
[[ -f $TT_ALIASES ]] && source "$TT_ALIASES"

# ============================================================
#  3) COMMON TOOLS
# ============================================================
typeset -g _tt_in _tt_tmp _tt_delay='' _tt_restart=0 _tt_t0='' _tt_dur_s=''
typeset -ga _tt_fontlist _tt_colors _tt_logo

_tt_clean() { print -rn -- "$*" | tr -d '`\\"'; }
_tt_color_ok() {
  [[ $1 == (black|red|green|yellow|blue|magenta|cyan|white) ]] || [[ $1 == <0-255> ]]
}

_tt_commit() { _tt_save; _tt_set_gradient; _tt_build_prompt; _tt_apply_shell; }
_tt_toggle() { [[ ${(P)1} == on ]] && typeset -g "$1=off" || typeset -g "$1=on"; }

typeset -g _tt_ls_orig
typeset -A _tt_ls=(
  neon   "di=1;38;5;51:ln=1;38;5;213:so=38;5;201:pi=38;5;226:ex=1;38;5;46:bd=38;5;220:cd=38;5;220:su=38;5;196:sg=38;5;196:tw=1;38;5;51:ow=1;38;5;51:*.tar=38;5;208:*.gz=38;5;208:*.zip=38;5;208:*.7z=38;5;208:*.jpg=38;5;177:*.png=38;5;177:*.mp3=38;5;212:*.mp4=38;5;212:*.sh=1;38;5;46:*.py=38;5;227:*.md=38;5;250"
  retro  "di=1;32:ln=36:so=35:pi=33:ex=1;33:bd=33:cd=33:*.sh=1;32:*.py=32:*.md=2;32:*.zip=31:*.tar=31:*.gz=31"
  pastel "di=38;5;117:ln=38;5;183:so=38;5;218:pi=38;5;229:ex=38;5;157:bd=38;5;223:cd=38;5;223:*.sh=38;5;157:*.py=38;5;229:*.zip=38;5;216:*.tar=38;5;216:*.gz=38;5;216:*.md=38;5;250"
  mono   "di=1:ln=4:ex=1:so=7:pi=2"
  dracula "di=1;38;5;141:ln=38;5;117:so=38;5;212:pi=38;5;228:ex=1;38;5;84:*.sh=1;38;5;84:*.py=38;5;228"
  gruvbox "di=1;38;5;172:ln=38;5;108:ex=1;38;5;142:*.sh=38;5;142:*.md=38;5;223"
  tokyo   "di=1;38;5;111:ln=38;5;117:ex=1;38;5;84:*.sh=38;5;84:*.py=38;5;228"
)

_tt_apply_shell() {
  [[ $TT_RAW_MODE == on ]] && return
  [[ $TT_AUTOCD  == on ]] && setopt AUTO_CD  || unsetopt AUTO_CD
  [[ $TT_CORRECT == on ]] && setopt CORRECT  || unsetopt CORRECT
  [[ $TT_NOBEEP  == on ]] && setopt NO_BEEP  || setopt BEEP
  if [[ $TT_CASEINS == on ]]; then
    zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
  else
    zstyle -d ':completion:*' matcher-list
  fi
  HISTSIZE=$TT_HIST_SIZE; SAVEHIST=$TT_HIST_SIZE
  if [[ $TT_HIST_DEDUP == on ]]; then setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS
  else unsetopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS; fi
  [[ $TT_HIST_SHARE == on ]] && setopt SHARE_HISTORY || unsetopt SHARE_HISTORY
  [[ $TT_HIST_IGNORE_SPACE == on ]] && setopt HIST_IGNORE_SPACE || unsetopt HIST_IGNORE_SPACE
  [[ $TT_TIMESTAMP == on ]] && setopt EXTENDED_HISTORY || unsetopt EXTENDED_HISTORY
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$TT_SUGGEST_COLOR"
  : ${_tt_ls_orig=$LS_COLORS}
  if [[ $TT_LS_THEME != default && -n ${_tt_ls[$TT_LS_THEME]} ]]; then
    export LS_COLORS=${_tt_ls[$TT_LS_THEME]}
  elif [[ -n $_tt_ls_orig ]]; then
    export LS_COLORS=$_tt_ls_orig
  else
    unset LS_COLORS
  fi
  [[ -n $LS_COLORS ]] && zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
  if [[ $TT_VI_MODE == on ]]; then bindkey -v; KEYTIMEOUT=10; else bindkey -e; fi
  [[ $TT_EDITOR != auto ]] && export EDITOR=$TT_EDITOR VISUAL=$TT_EDITOR
  if [[ $TT_CLEAR_BANNER == on ]]; then
    alias clear='command clear && _tt_clear_hook'
  else
    unalias clear 2>/dev/null
  fi
  if [[ $TT_SPELLCHECK == on ]]; then
    alias spell='aspell check'
  else
    unalias spell 2>/dev/null
  fi
}

_tt_clear_hook() {
  [[ $TT_RAW_MODE == on || $TT_BANNER_ON_START == off ]] && return
  _tt_banner_draw
  [[ $TT_CLEAR_DELAY != 0 ]] && sleep $TT_CLEAR_DELAY
  return 0
}

# ============================================================
#  4) PROMPT
# ============================================================
typeset -a _tt_styles=(box round double heavy kali line classic min powerline lambda dual arrow bracket pill stars cyber vim robby fish powerlevel10k ohmyzsh sonic agnoster simple starship ohmyposh pure spaceship bullettrain gruvbox tokyonight catppuccin)

_tt_esc() { local s=$1; s=${s//\%/%%}; s=${s//\$/\\\$}; print -rn -- "$s"; }

_tt_git() {
  local b d=''
  b=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
  [[ -n $b ]] || return
  if [[ $TT_GIT_DIRTY == on ]] && [[ -n $(git status --porcelain --untracked-files=no 2>/dev/null | head -n 1) ]]; then d='*'; fi
  print -rn -- " %F{$TT_C_GIT}(${b//\%/%%}${d})%f"
}

_tt_venv() { [[ -n $VIRTUAL_ENV ]] && print -rn -- " %F{blue}(${VIRTUAL_ENV:t})%f"; }

zmodload zsh/datetime 2>/dev/null
autoload -Uz add-zsh-hook
_tt_preexec() { _tt_t0=$EPOCHSECONDS; }
_tt_precmd() {
  _tt_dur_s=''
  if [[ $TT_SHOW_DURATION == on && -n $_tt_t0 ]]; then
    local d=$(( EPOCHSECONDS - _tt_t0 )) s
    if (( d >= TT_DUR_MIN )); then
      if (( d >= 60 )); then s="$(( d / 60 ))m$(( d % 60 ))s"; else s="${d}s"; fi
      _tt_dur_s=" %F{244}${s}%f"
      if [[ $TT_NOTIFY_LONG == on ]] && (( d >= TT_LONG_SEC )) && command -v termux-notification >/dev/null 2>&1; then
        termux-notification --title "Terminal" --content "Commande longue ($s)" 2>/dev/null
      fi
    fi
  fi
  _tt_t0=''
}
add-zsh-hook preexec _tt_preexec
add-zsh-hook precmd _tt_precmd

_tt_build_prompt() {
  RPROMPT=''
  if [[ $TT_RAW_MODE == on ]]; then PROMPT='%F{white}%1~ %f'; return; fi

  local F=$TT_C_FRAME U=$TT_C_USER H=$TT_C_HOST P=$TT_C_PATH S=$TT_C_SYMBOL E=$TT_C_ERR
  local user=$(_tt_esc "$TT_USER") host=$(_tt_esc "$TT_HOST") sym=$(_tt_esc "$TT_SYMBOL")
  local dir
  case $TT_PATH_MODE in
    last)  dir='%1~' ;;
    two)   dir='%2~' ;;
    trunc) dir='%(4~|%-1~/…/%2~|%~)' ;;
    *)     dir='%~' ;;
  esac
  local tm='' root='' st='' gt='' ve='' jb='' du='' lb='' rb='' sep=':' nl=$'\n'
  local cn='' ec='' pre=$TT_PROMPT_PREFIX suf=$TT_PROMPT_SUFFIX psep=$TT_PROMPT_SEPARATOR

  [[ $TT_SHOW_TIME == left  ]] && tm="%F{$F}[%F{$P}%D{${TT_TIME_FMT}}%F{$F}] "
  [[ $TT_SHOW_TIME == right ]] && RPROMPT="%F{$F}%D{${TT_TIME_FMT}}%f"
  [[ $TT_ROOT_PREFIX == on  ]] && root='%(#.%F{red}#%f .)'
  if [[ $TT_SHOW_STATUS == on ]]; then
    st="%(?.. %F{$E}✘%f)"
    [[ $TT_STATUS_CODE == on ]] && st="%(?.. %F{$E}✘ %?%f)"
  fi
  [[ $TT_SHOW_JOBS == on     ]] && jb='%(1j. %F{cyan}⚙%j%f.)'
  [[ $TT_SHOW_VENV == on     ]] && ve='$(_tt_venv)'
  [[ $TT_SHOW_GIT == on      ]] && gt='$(_tt_git)'
  [[ $TT_SHOW_DURATION == on ]] && du='$_tt_dur_s'
  [[ $TT_BRACKETS == on      ]] && { lb='['; rb=']'; sep='-'; }
  [[ $TT_CMD_NUM == on       ]] && cn='%F{244}%h%f '
  [[ $TT_EXIT_CODE == on     ]] && ec='%(?..%F{$E}[%?]%f )'

  local uh="%F{$U}${user}%F{$F}@%F{$H}${host}"
  local pp="%F{$P}${dir}"
  local ex="${st}${jb}${ve}${gt}${du}"

  case $TT_STYLE in
    round)   PROMPT="${tm}${cn}%F{$F}╭──${lb}${uh}%F{$F}${rb}${sep}${lb}${pp}%F{$F}${rb}${ex}${nl}${root}%F{$F}╰──%F{$S}${sym} %f" ;;
    double)  PROMPT="${tm}${cn}%F{$F}╔══${lb}${uh}%F{$F}${rb}${sep}${lb}${pp}%F{$F}${rb}${ex}${nl}${root}%F{$F}╚══%F{$S}${sym} %f" ;;
    heavy)   PROMPT="${tm}${cn}%F{$F}┏━━${lb}${uh}%F{$F}${rb}${sep}${lb}${pp}%F{$F}${rb}${ex}${nl}${root}%F{$F}┗━━%F{$S}${sym} %f" ;;
    kali)    PROMPT="${tm}${cn}%F{$F}┌──(${uh}%F{$F})-[${pp}%F{$F}]${ex}${nl}${root}%F{$F}└─%F{$S}${sym} %f" ;;
    line)    PROMPT="${tm}${cn}${root}%F{$F}${lb}${uh}%F{$F}${rb}${sep}${lb}${pp}%F{$F}${rb}${ex} %F{$S}${sym} %f" ;;
    classic) PROMPT="${tm}${cn}${root}${uh}%F{$F}:${pp}${ex} %F{$S}${sym} %f" ;;
    min)     PROMPT="${tm}${cn}${root}${pp}${ex} %F{$S}${sym} %f" ;;
    lambda)  PROMPT="${tm}${cn}${root}%F{$U}λ ${pp}${ex} %F{$S}${sym} %f" ;;
    dual)    PROMPT="${tm}${cn}${root}${uh} %F{$F}in ${pp}${ex}${nl}%F{$S}${sym} %f" ;;
    arrow)   PROMPT="${tm}${cn}${root}${uh} %F{$F}➜ ${pp}${ex} %F{$S}${sym} %f" ;;
    bracket) PROMPT="${tm}${cn}${root}%F{$F}[%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F}] %F{$P}${dir}${ex} %F{$S}${sym} %f" ;;
    pill)    PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user} %k%K{$P}%F{black} ${dir} %k${ex} %F{$S}${sym} %f" ;;
    stars)   PROMPT="${tm}${cn}${root}%F{$U}★ ${pp}${ex} %F{$S}${sym} %f" ;;
    cyber)   PROMPT="${tm}${cn}${root}%F{$F}┌[%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F}]─[%F{$P}${dir}%F{$F}]${ex}${nl}%F{$F}└─%F{$S}${sym} %f" ;;
    vim)     PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F} ${pp}${ex} %F{$S}%# %f" ;;
    robby)   PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F} ${pp}${ex} %F{$S}λ %f" ;;
    fish)    PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F} ${pp}${ex}${nl}%F{$S}${sym} %f" ;;
    powerlevel10k) PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user} %k%K{$P}%F{black} ${dir} %k%F{$P}${ex} %F{$S}${sym} %f" ;;
    ohmyzsh) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host}%F{$F} ${pp}%F{$F} ${ex}%F{$S}➜ %f" ;;
    sonic)   PROMPT="${tm}${cn}${root}%F{$U}⚡ ${pp}%F{$F}@%F{$H}${host}${ex} %F{$S}${sym} %f" ;;
    agnoster) PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user}@${host} %k%K{$P}%F{black} ${dir} %k%F{$P}${ex} %F{$S}${sym} %f" ;;
    simple)  PROMPT="${tm}${cn}${root}${pp}%F{$F}${ex} %F{$S}\$ %f" ;;
    starship) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex}${nl}%F{$S}${sym} %f" ;;
    ohmyposh) PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user} %k%K{$P}%F{black} ${dir} %k%F{$P}${ex} %F{$S}${sym} %f" ;;
    pure)    PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex} %F{$S}${sym} %f" ;;
    spaceship) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex}%F{$S}➜ %f" ;;
    bullettrain) PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user}@${host} %k%K{$P}%F{black} ${dir} %k%F{$P}${ex} %F{$S}${sym} %f" ;;
    gruvbox) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex} %F{$S}${sym} %f" ;;
    tokyonight) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex} %F{$S}${sym} %f" ;;
    catppuccin) PROMPT="${tm}${cn}${root}%F{$U}${user}%F{$F}@%F{$H}${host} %F{$P}${dir}%F{$F}${ex} %F{$S}${sym} %f" ;;
    powerline)
      local pl=$'\ue0b0'
      PROMPT="${tm}${cn}${root}%K{$U}%F{black} ${user}@${host} %K{$P}%F{$U}${pl}%F{black} ${dir} %k%F{$P}${pl}%f${ex} %F{$S}${sym} %f" ;;
    *)       PROMPT="${tm}${cn}%F{$F}┌──${lb}${uh}%F{$F}${rb}${sep}${lb}${pp}%F{$F}${rb}${ex}${nl}${root}%F{$F}└──%F{$S}${sym} %f" ;;
  esac
  [[ -n $psep ]] && PROMPT="${psep}${PROMPT}"
  [[ -n $pre  ]] && PROMPT="${pre}${PROMPT}"
  [[ -n $suf  ]] && PROMPT="${PROMPT}${suf}"
  [[ $TT_BOLD == on ]] && PROMPT="%B${PROMPT}%b"
  [[ $TT_NEWLINE == on ]] && PROMPT=$nl$PROMPT
}

# ============================================================
#  5) BANNER — GRADIENTS
# ============================================================
typeset -a _tt_gnames=(fire ocean matrix rainbow sunset purple mono ice gold cyber blood forest candy vapor aurora lava toxic bubblegum steel rose mint sand galaxy pastel grape ember sky nord dracula gruvbox tokyo sakura cobalt amber coral lime copper twilight emerald dawn dusk storm plum teal bronze ruby jade indigo peach matrixgreen synthwave hacker cyberpunk retro neonpink darksoul)
typeset -A _tt_grads=(
  fire    "208 209 203 204 198 199 165 129"
  ocean   "27 33 39 45 51 87 123"
  matrix  "22 28 34 40 46 82 118"
  rainbow "196 202 208 226 46 51 21 129"
  sunset  "197 203 209 215 221 227"
  purple  "54 91 128 165 201 207 213"
  mono    "244 246 248 250 252 255"
  ice     "15 45 51 87 123 159 195"
  gold    "94 130 136 142 178 184 220"
  cyber   "201 165 129 93 57 51"
  blood   "52 88 124 160 196 203"
  forest  "22 28 34 70 106 142"
  candy   "213 219 225 195 159 123"
  vapor   "199 207 213 177 141 105 69 33"
  aurora  "22 28 35 41 48 49 45 39 63 99"
  lava    "52 88 124 160 196 202 208 214 220"
  toxic   "58 64 70 76 82 118 154 190"
  bubblegum "199 205 211 217 223 189 153 117"
  steel   "236 239 242 245 248 251 254"
  rose    "89 125 161 197 203 209 215"
  mint    "29 35 41 78 84 121 157 194"
  sand    "94 136 137 180 181 223 224 230"
  galaxy  "17 18 54 55 91 92 128 165 201"
  pastel  "217 223 229 193 157 123 153 183"
  grape   "53 90 127 164 171 177 183"
  ember   "88 130 166 202 208 214 220 226"
  sky     "17 24 31 38 45 81 117 153"
  nord    "59 66 73 109 110 111 117 153 188"
  dracula "54 91 128 141 177 212 219"
  gruvbox "58 94 130 136 142 172 178 184"
  tokyo   "17 54 91 105 111 141 147 189"
  sakura  "89 125 161 197 203 209 215 218"
  cobalt  "17 18 19 20 21 27 33 39 45"
  amber   "94 130 136 142 178 184 220 226"
  coral   "167 173 179 203 209 215 221"
  lime    "22 28 34 40 46 76 82 118"
  copper  "94 130 136 166 172 173 208"
  twilight "17 18 54 55 91 92 128 165 201"
  emerald "22 28 34 35 41 47 78 84"
  dawn    "17 18 19 20 26 27 33 39 45"
  dusk    "52 53 54 55 56 57 93 129"
  storm   "234 235 236 237 238 239 240 241 242"
  plum    "53 54 55 56 57 92 128 164 200"
  teal    "23 29 30 35 36 37 43 44 50"
  bronze  "58 94 130 136 137 173 179 215"
  ruby    "52 53 88 89 124 125 160 196 197"
  jade    "22 28 29 35 36 42 43 49 78"
  indigo  "17 18 54 55 56 57 61 62 63 69"
  peach   "95 131 137 173 179 215 216 222 223"
  matrixgreen "16 22 28 34 40 46 82 118 154"
  synthwave "53 89 125 161 197 213 219 225"
  hacker  "22 28 34 40 46 82 118 154 190"
  cyberpunk "201 207 213 219 225 189 153 117 81"
  retro   "94 130 136 142 178 184 220 226"
  neonpink "53 89 125 161 197 205 211 217 223"
  darksoul "232 233 234 235 236 237 238 239 240 241"
)

typeset -a _tt_quotes=(
  "Hack the planet" "Stay curious" "sudo make me a sandwich"
  "root@localhost:~#" "Code. Break. Learn. Repeat."
  "There is no place like 127.0.0.1" "Think different, hack different"
  "The quieter you become, the more you hear"
  "Talk is cheap. Show me the code." "It works on my machine"
  "Have you tried turning it off and on again?" "rm -rf doubts"
  "In code we trust" "Keep calm and ls -la"
  "Segmentation fault (core dumped)" "404: motivation not found"
  "Make it work, make it right, make it fast" "Eat. Sleep. Code. Repeat."
  "Build something worth sharing" "Small steps still move you forward"
  "Curiosity is a superpower" "One commit at a time"
  "Keep your ideas in motion" "Make today a little better"
  "The terminal is your canvas" "Create. Test. Improve."
  "Dream in pixels, think in systems" "Good things take iteration"
  "Stay humble, keep learning" "Make the complex feel simple"
  "A better prompt, a better day" "Ideas become real when you build"
  "Every expert started somewhere" "Progress beats perfection"
  "Code with purpose" "Turn coffee into possibilities"
  "Be the reason it works" "Keep your tools close and your goals closer"
  "Explore beyond the defaults" "Make room for a new idea"
  "Your next experiment starts now" "Build it, then make it beautiful"
  "A little creativity goes a long way" "Think clearly, ship kindly"
  "Stay focused on what matters" "The best feature is the one that helps"
  "Today is a good day to learn" "Keep the signal, lose the noise"
  "Let the good ideas flow" "Make every keystroke count"
  "From blank screen to bright idea" "There is always another way"
  "Be patient with the process" "Make tools that feel like yours"
  "Write less, express more" "Make your own kind of awesome"
  "A clean design clears the mind" "Keep building your momentum"
  "Find the fun in the details" "Stay curious about everything"
  "A fresh start is one command away" "The little details matter"
  "Bring your best ideas to life" "Less noise, more signal"
  "Think boldly, build carefully" "Make the interface yours"
  "Every problem has a path forward" "Good design feels effortless"
  "Create a little wonder" "Keep moving at your own pace"
  "Make space for experimentation" "Your setup, your rules"
  "Better tools make brighter days" "Keep it simple, keep it useful"
  "Build with care and curiosity" "A new idea can start anywhere"
  "Let your work speak clearly" "Make something you are proud of"
  "The next version starts here" "Stay open to better ideas"
  "Crafted one line at a time" "Keep your imagination online"
  "Progress is built, not found" "Make the ordinary feel special"
  "Take the scenic route through code" "Fresh ideas, clean terminal"
  "Keep learning, keep creating" "A good day to make something"
  "Turn your focus into momentum" "Built for curious minds"
  "Keep the colors, keep the calm" "One good idea can change everything"
  "Make your workspace inspiring" "Write code, make waves"
  "Today, make it yours" "Build a future you can use"
  "Every detail has a purpose" "Stay playful, stay precise"
  "The next step is yours" "Design a little delight"
  "Keep your creative spark alive" "A thoughtful touch goes far"
  "Make progress visible" "Keep calm and keep creating"
  "Open a terminal, open a possibility" "Good ideas deserve good tools"
  "Your curiosity brought you here" "Keep the craft alive"
  "Make it clear, make it count" "There is magic in the making"
  "A brighter prompt for brighter ideas" "Build something that feels right"
  "Keep trying different angles" "Let creativity do its thing"
  "One more tweak, one more win" "Make the useful beautiful"
  "Every line can be a new beginning" "Set your own rhythm"
  "Create boldly, refine gently" "The journey is part of the build"
  "Make today count in small ways" "Keep your mind in explore mode"
  "A focused mind makes great things" "Bring a little color to the command line"
  "Make room for happy accidents" "Build with intention"
  "Your next great idea is loading" "Keep the process enjoyable"
  "Do it well, then do it better" "A good tool gets out of your way"
  "Make something useful and kind" "Keep your perspective wide"
  "Think, make, share, repeat" "A thoughtful design lasts"
  "Every keystroke moves the story" "Keep making things better"
  "The best is still ahead" "Start where you are, build from there"
)

_tt_quote() {
  local -a q=("${_tt_quotes[@]}")
  [[ -r $TT_QUOTES ]] && q+=("${(@f)$(<$TT_QUOTES)}")
  q=("${(@)q:#}")
  REPLY=${q[RANDOM % $#q + 1]}
}

_tt_set_gradient() {
  local re='^[0-9]+( [0-9]+)+$'
  if [[ -n ${_tt_grads[$TT_GRADIENT]} ]]; then
    _tt_colors=(${=_tt_grads[$TT_GRADIENT]})
  elif [[ $TT_GRADIENT =~ $re ]]; then
    _tt_colors=(${=TT_GRADIENT})
  else
    TT_GRADIENT=fire
    _tt_colors=(${=_tt_grads[fire]})
  fi
}

# ============================================================
#  6) SHAPES & MOTIFS
# ============================================================
typeset -a _tt_shapes=(none lines box round double heavy ascii sides corners dots block hash stars wave dashed bracket corner doubleline arch tab cloud diamond heart shuriken needle snake zigzag hexagon octagon cyber tech glitch)
typeset -a _tt_anims=(off reveal slow fast matrix matrix+reveal)
typeset -a _tt_motifs=(none stars circuit matrix wave diamonds cyber dots arrows hearts lines sparkle crosses bars triangles hex binary rain fireflies dna)

_tt_motif_line() {
  local cols=${COLUMNS:-40} pattern out=''
  (( cols > 0 )) || cols=40
  case $TT_MOTIF in
    stars)    pattern=' ✦ · ✧ · ✦ · ' ;;
    circuit)  pattern='╞══╪══╪══╡' ;;
    matrix)   pattern=' 01 ░ 10 ▓ 11 ' ;;
    wave)     pattern=' ≈ ∿ ≋ ∿ ≈ ' ;;
    diamonds) pattern=' ◆◇◆◇◆◇ ' ;;
    cyber)    pattern='[//]--[::]--' ;;
    dots)     pattern=' • · • · • ' ;;
    arrows)   pattern=' → ← ↑ ↓ → ' ;;
    hearts)   pattern=' ♥ ♡ ♥ ♡ ♥ ' ;;
    lines)    pattern=' ─── ─── ─── ' ;;
    sparkle)  pattern=' ✨ · ✨ · ✨ ' ;;
    crosses)  pattern=' ✕ ┼ ✕ ┼ ✕ ' ;;
    bars)     pattern=' ▮▯▮▯▮ ' ;;
    triangles) pattern=' ▲▼▲▼▲ ' ;;
    hex)      pattern=' ⬡ ⬢ ⬡ ⬢ ⬡ ' ;;
    binary)   pattern=' 0101 1010 ' ;;
    rain)     pattern=' │ ║ │ ║ │ ' ;;
    fireflies) pattern=' · ✦ · ✧ · ' ;;
    dna)      pattern=' ╱╲╱╲╱╲ ' ;;
    *) return 0 ;;
  esac
  while (( ${#out} < cols )); do out+=$pattern; done
  out=${out[1,cols]}
  _tt_hgrad "$out"
  print -r -- "$REPLY"
}

_tt_shape_set() {
  typeset -g _s_framed=1 _s_topbot=1 _s_tl=┌ _s_tr=┐ _s_bl=└ _s_br=┘ _s_h=─ _s_v=│ _s_hb='' _s_vr=''
  case $1 in
    box) ;;
    round)   _s_tl=╭ _s_tr=╮ _s_bl=╰ _s_br=╯ ;;
    double)  _s_tl=╔ _s_tr=╗ _s_bl=╚ _s_br=╝ _s_h=═ _s_v=║ ;;
    heavy)   _s_tl=┏ _s_tr=┓ _s_bl=┗ _s_br=┛ _s_h=━ _s_v=┃ ;;
    ascii)   _s_tl=+ _s_tr=+ _s_bl=+ _s_br=+ _s_h=- _s_v='|' ;;
    dots)    _s_tl=◆ _s_tr=◆ _s_bl=◆ _s_br=◆ _s_h=· _s_v=· ;;
    sides)   _s_topbot=0 _s_v=┃ ;;
    corners) _s_h=' ' _s_v=' ' ;;
    block)   _s_tl=▛ _s_tr=▜ _s_bl=▙ _s_br=▟ _s_h=▀ _s_hb=▄ _s_v=▌ _s_vr=▐ ;;
    hash)    _s_tl='#' _s_tr='#' _s_bl='#' _s_br='#' _s_h='#' _s_v='#' ;;
    stars)   _s_tl='*' _s_tr='*' _s_bl='*' _s_br='*' _s_h='*' _s_v='*' ;;
    wave)    _s_tl=≈ _s_tr=≈ _s_bl=≈ _s_br=≈ _s_h=≈ _s_v=' ' ;;
    dashed)  _s_tl=╭ _s_tr=╮ _s_bl=╰ _s_br=╯ _s_h=╌ _s_v=╎ ;;
    bracket) _s_tl='[' _s_tr=']' _s_bl='[' _s_br=']' _s_h='=' _s_v='|' ;;
    corner)  _s_tl=┌ _s_tr=┐ _s_bl=└ _s_br=┘ _s_h=' ' _s_v=' ' ;;
    doubleline) _s_tl=╔ _s_tr=╗ _s_bl=╚ _s_br=╝ _s_h=═ _s_v=║ ;;
    arch)    _s_tl=╭ _s_tr=╮ _s_bl=└ _s_br=┘ _s_h=─ _s_v=│ ;;
    tab)     _s_tl=╭ _s_tr=╮ _s_bl=└ _s_br=┘ _s_h=─ _s_v=│ ;;
    cloud)   _s_tl=☁ _s_tr=☁ _s_bl=☁ _s_br=☁ _s_h=☁ _s_v=☁ ;;
    diamond) _s_tl=◇ _s_tr=◇ _s_bl=◇ _s_br=◇ _s_h=─ _s_v=│ ;;
    heart)   _s_tl=♥ _s_tr=♥ _s_bl=♥ _s_br=♥ _s_h=─ _s_v=♥ ;;
    shuriken) _s_tl=✦ _s_tr=✦ _s_bl=✦ _s_br=✦ _s_h=─ _s_v=✦ ;;
    needle)  _s_tl=┌ _s_tr=┐ _s_bl=└ _s_br=┘ _s_h=┄ _s_v=┆ ;;
    snake)   _s_tl=╭ _s_tr=╮ _s_bl=╰ _s_br=╯ _s_h=～ _s_v=│ ;;
    zigzag)  _s_tl=╱ _s_tr=╲ _s_bl=╲ _s_br=╱ _s_h=╱ _s_v=╲ ;;
    hexagon) _s_tl=⬡ _s_tr=⬡ _s_bl=⬡ _s_br=⬡ _s_h=─ _s_v=│ ;;
    octagon) _s_tl=⯃ _s_tr=⯄ _s_bl=⯃ _s_br=⯄ _s_h=─ _s_v=│ ;;
    cyber)   _s_tl=┏ _s_tr=┓ _s_bl=┗ _s_br=┛ _s_h=━ _s_v=┃ ;;
    tech)    _s_tl=╔ _s_tr=╗ _s_bl=╚ _s_br=╝ _s_h=═ _s_v=║ ;;
    glitch)  _s_tl=▓ _s_tr=▓ _s_bl=▓ _s_br=▓ _s_h=▒ _s_v=░ ;;
    *)       _s_framed=0 ;;
  esac
  [[ -n $_s_hb ]] || _s_hb=$_s_h
  [[ -n $_s_vr ]] || _s_vr=$_s_v
}

# ============================================================
#  7) LOGOS (grands, complexes)
# ============================================================
typeset -a _tt_logo_names=(none skull skull2 dragon phoenix wolf robot demon angel ninja astronaut cat heart terminal matrix alien tux ghost penguin worm daemon crown fire rocket eye atom coffee orbit file)

_tt_logo_get() {
  setopt localoptions extendedglob
  _tt_logo=()
  case $1 in
    skull) _tt_logo=(
'        ______'
'      .-"      "-.'
'     /            \'
'    |              |'
'    |,  .-.  .-.  ,|'
'    | )(_o/  \o_)( |'
'    |/     /\     \|'
'    (_     ^^     _)'
'     \__|IIIIII|__/'
'      | \IIIIII/ |'
'      \          /'
'       `--------`'
    ) ;;
    skull2) _tt_logo=(
'     .-"""-.'
'    /       \'
'   |  O   O  |'
'   |    ^    |'
'   |   ---   |'
'   |  |||||  |'
'   |  |||||  |'
'    \       /'
'     `-----`'
    ) ;;
    dragon) _tt_logo=(
'           /\___/\'
'          (  o o  )'
'          (  =^=  )'
'           (----)'
'          /|    |\'
'         / |    | \'
'        /  |    |  \'
'       /   |    |   \'
'      /    |    |    \'
'     /     |    |     \'
'    /      |    |      \'
'   /       |    |       \'
'  /        |    |        \'
' /_________|____|_________\'
    ) ;;
    phoenix) _tt_logo=(
'         /\   /\'
'        /  \ /  \'
'       / /\ \ /\ \'
'      / /  \ V /  \ \'
'     / /    \ /    \ \'
'    / /      V      \ \'
'   / /      / \      \ \'
'  / /      /   \      \ \'
' / /      /     \      \ \'
'/ /______/       \______\ \'
'|________________________|'
    ) ;;
    wolf) _tt_logo=(
'      /\                  /\'
'     /  \                /  \'
'    /    \______________/    \'
'   /                         \'
'  |    /\              /\     |'
'  |   /  \            /  \    |'
'  |  /    \    /\    /    \   |'
'  | /      \  /  \  /      \  |'
'  |/        \/    \/        \ |'
'  |          \    /          |'
'   \          \  /          /'
'    \          \/          /'
'     \                    /'
'      \__________________/'
    ) ;;
    robot) _tt_logo=(
'       .---.'
'      /_____\'
'      |     |'
'      | o o |'
'      |  ^  |'
'      | --- |'
'      |_____|'
'    ___|   |___'
'   /   |   |   \'
'  /    |___|    \'
' /     |   |     \'
'|      |   |      |'
'|______|   |______|'
'       |   |'
'      _|   |_'
'     |_______|'
    ) ;;
    demon) _tt_logo=(
'    /\        /\'
'   /  \      /  \'
'  /    \    /    \'
' /      \  /      \'
'/        \/        \'
'|                  |'
'|   /\        /\   |'
'|  /  \      /  \  |'
'| |    |    |    | |'
'| | () |    | () | |'
'| |    |    |    | |'
'|  \  /  /\  \  /  |'
'|   \/  /  \  \/   |'
'|      /____\      |'
' \    /      \    /'
'  \  /        \  /'
'   \/          \/'
    ) ;;
    angel) _tt_logo=(
'       /\'
'      /  \'
'     /    \'
'    /______\'
'   |        |'
'   | o    o |'
'   |   __   |'
'   |  \__/  |'
'   |        |'
'  /|        |\'
' / |        | \'
'/  |        |  \'
'   |        |'
'   |        |'
'   |________|'
    ) ;;
    ninja) _tt_logo=(
'        _____'
'       /     \'
'      | () () |'
'      |   ^   |'
'      |  ---  |'
'       \_____/'
'        |   |'
'      __|   |__'
'     /  |   |  \'
'    /   |   |   \'
'   /    |   |    \'
'  /     |   |     \'
' /      |   |      \'
'/_______|   |_______\'
'        |   |'
'       /     \'
    ) ;;
    astronaut) _tt_logo=(
'      ______'
'     /      \'
'    /  .--.  \'
'   |  /    \  |'
'   | | O  O | |'
'   | |  __  | |'
'   | | /  \ | |'
'   |  \____/  |'
'    \        /'
'     \______/'
'      |    |'
'    __|    |__'
'   /  |    |  \'
'  /   |    |   \'
' /    |    |    \'
'|_____|____|_____|'
    ) ;;
    cat) _tt_logo=(
'      /\_____/\'
'     /  o   o  \'
'    ( ==  ^  == )'
'     )         ('
'    (           )'
'   ( (  )   (  ) )'
'  (__(__)___(__)__)'
    ) ;;
    heart) _tt_logo=(
'   .:::.   .:::.'
'  :::::::.:::::::'
'  :::::::::::::::'
'  `:::::::::::::'
'    `:::::::::'
'      `:::::'
'        `:'
    ) ;;
    terminal) _tt_logo=(
' ______________'
'|  ____________  |'
'||            || |'
'||  >_         || |'
'||            || |'
'||            || |'
'||____________|| |'
'|______________|'
'  \\__________/'
    ) ;;
    matrix) _tt_logo=(
'  010010  110101'
'  101101  010010'
'  001011  101100'
'  110100  011010'
'  010101  101010'
'  101010  010101'
'  011001  100110'
'  100110  011001'
    ) ;;
    alien) _tt_logo=(
'      .-"""-.'
'     /       \'
'    |  o   o  |'
'    |    ^    |'
'    |  \___/  |'
'     \       /'
'      `-----`'
'     /|     |\'
'    / |     | \'
'   /  |     |  \'
'  /   |     |   \'
' /____|_____|____\'
    ) ;;
    tux) _tt_logo=(
'        .--.'
'       |o_o |'
'       |:_/ |'
'      //   \ \'
'     (|     | )'
'    /'\_   _/`\'
'    \___)=(___/'
    ) ;;
    ghost) _tt_logo=(
'    .-"""-.'
'   /       \'
'  |  O   O  |'
'  |    ^    |'
'  |   ---   |'
'  |         |'
'  |  |   |  |'
'  |  |   |  |'
'  |  |   |  |'
'  |  |   |  |'
'  |__|   |__|'
'   /         \'
'  /  /     \  \'
' /  /       \  \'
    ) ;;
    penguin) _tt_logo=(
'     ______'
'    /  __  \'
'   |  /  \  |'
'   | | () | |'
'   |  \__/  |'
'   |        |'
'   |  ____  |'
'   | |    | |'
'   | |    | |'
'   | |____| |'
'    \______/'
'     /    \'
'    /      \'
    ) ;;
    worm) _tt_logo=(
'    __'
'   (  )'
'   (  )'
'   (  )'
'   (  )'
'   (  )'
'   (__)'
'   /  \'
'  /    \'
' /      \'
    ) ;;
    daemon) _tt_logo=(
'   .-""-.'
'  /  o o \'
' |   /\   |'
' |  /  \  |'
' |  \  /  |'
' |   \/   |'
' |  ----  |'
'  \      /'
'   `----`'
'   /|  |\'
'  / |  | \'
' /__|__|__\'
    ) ;;
    crown) _tt_logo=(
'   /\    /\    /\'
'  /  \  /  \  /  \'
' /    \/    \/    \'
'|                  |'
'|                  |'
'|                  |'
' \                /'
'  \______________/'
    ) ;;
    fire) _tt_logo=(
'      /\'
'     /  \'
'    / /\ \'
'   / /  \ \'
'  / /    \ \'
' / /      \ \'
'/ /        \ \'
'|/          \|'
'|            |'
'|            |'
' \          /'
'  \________/'
    ) ;;
    file)
      [[ -r $TT_ART_FILE ]] || return
      local -a raw=("${(@f)$(<$TT_ART_FILE)}")
      local x
      for x in "${(@)raw[1,30]}"; do
        x=${x//$'\t'/    }; x=${x//$'\r'/}; x=${x%%[[:space:]]#}
        _tt_logo+=("${x[1,$2]}")
      done ;;
    rocket) _tt_logo=(
'       /\'
'      /  \'
'     |    |'
'     |    |'
'    /|    |\'
'   /_|____|_\'
'     /    \'
'    /______\'
'      /  \'
'     /____\'
'       ||'
'       ||'
    ) ;;
    eye) _tt_logo=(
'       .-""""-.'
'     .'  .--.  `.'
'    /   /    \   \'
'   |   |  ()  |   |'
'    \   \    /   /'
'     `._ `--` _.`'
'        `----`'
    ) ;;
    atom) _tt_logo=(
'       .---.'
'     .'  |  `.'
'    /  .-+- .  \'
'   |  (  *  )  |'
'    \  `-+-`  /'
'     `.  |  .`'
'       `---`'
    ) ;;
    coffee) _tt_logo=(
'       ( ('
'        ) )'
'     ........'
'     |      |]'
'     \      /'
'      `----`'
'     COFFEE'
    ) ;;
    orbit) _tt_logo=(
'        .'
'     .-' '-.'
'   .'  .-.  `.'
'  /   ( * )   \'
'  |    `-'    |'
'   \         /'
'    `.     .`'
'      `---`'
    ) ;;
  esac
}

# ============================================================
#  8) RENDER HELPERS
# ============================================================
_tt_line() {
  local cols=$1 i idx out="" n=${#_tt_colors}
  for ((i=0; i<cols; i++)); do
    idx=$(( i * n / cols + 1 ))
    out+=$'\e[38;5;'"${_tt_colors[idx]}"'m'"$TT_LINECHAR"
  done
  print -r -- "$out"$'\e[0m'
}

_tt_out() { print -r -- "$1"; [[ -n $_tt_delay ]] && sleep $_tt_delay; }

_tt_hgrad() {
  local t=$1 out='' i idx nc=$#_tt_colors len=${#1}
  for (( i=1; i<=len; i++ )); do
    [[ ${t[i]} == ' ' ]] && { out+=' '; continue; }
    idx=$(( (i-1) * nc / len + 1 ))
    out+=$'\e[38;5;'${_tt_colors[idx]}'m'${t[i]}
  done
  REPLY=$out$'\e[0m'
}

_tt_color_row() {
  local t=$1 r=$2 nr=$3 w=$4 out='' ch i idx nc=$#_tt_colors
  case $TT_GRAD_DIR in
    horizontal|diagonal)
      for (( i=1; i<=${#t}; i++ )); do
        ch=${t[i]}
        [[ $ch == ' ' ]] && { out+=' '; continue; }
        if [[ $TT_GRAD_DIR == horizontal ]]; then
          idx=$(( (i-1) * nc / w + 1 ))
        else
          idx=$(( ((i-1) + r*2) * nc / (w + nr*2) + 1 ))
        fi
        (( idx > nc )) && idx=nc
        out+=$'\e[38;5;'${_tt_colors[idx]}'m'$ch
      done
      REPLY=$out$'\e[0m' ;;
    *)
      idx=$(( r * nc / nr + 1 )); (( idx > nc )) && idx=nc
      REPLY=$'\e[38;5;'${_tt_colors[idx]}'m'$t$'\e[0m' ;;
  esac
}

_tt_render() {
  local cols=$1 f out l w txt=$TT_TEXT
  local -a fonts sp fl
  case $TT_CASE in upper) txt=${(U)txt} ;; lower) txt=${(L)txt} ;; esac
  [[ -n $txt ]] || return
  if [[ $TT_FONT == auto ]]; then
    fonts=(mono12 mono9 pagga future smblock big smslant standard slant doh shadow)
  else
    fonts=($TT_FONT mono12 mono9 pagga future smblock big smslant standard slant doh shadow)
  fi
  case $TT_SPACING in smush) sp=(-S) ;; kern) sp=(-k) ;; wide) sp=(-W) ;; overlap) sp=(-o) ;; esac
  [[ -n $TT_FILTER && $TT_FILTER != none ]] && fl=(-F $TT_FILTER)
  if command -v toilet >/dev/null 2>&1; then
    for f in $fonts; do
      out=$(toilet -f "$f" -w $cols $sp $fl -- "$txt" 2>/dev/null | sed 's/[[:space:]]*$//')
      [[ -n $out ]] || continue
      w=0
      for l in "${(@f)out}"; do (( ${#l} > w )) && w=${#l}; done
      (( w <= cols )) && { print -r -- "$out"; return; }
    done
  fi
  figlet -w $cols -f small -- "$txt" 2>/dev/null || print -r -- "$txt"
}

_tt_info_string() {
  local it v h acc='' max=${1:-999}
  local -a out=()
  for it in ${=TT_INFO_ITEMS}; do
    v=''
    case $it in
      greet)  h=$(date +%H); h=$(( 10#$h ))
              if (( h < 12 )); then v="Good morning"; elif (( h < 18 )); then v="Good afternoon"; else v="Good evening"; fi
              v+=" $TT_USER" ;;
      user)   v="$TT_USER@$TT_HOST" ;;
      date)   v=$(date '+%a %d %b') ;;
      time)   v=$(date '+%H:%M') ;;
      uptime) v=$(uptime -p 2>/dev/null | sed 's/^up //') ;;
      ram)    v=$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{if (t) printf "%d/%d Mo",(t-a)/1024,t/1024}' /proc/meminfo 2>/dev/null) ;;
      disk)   v=$(df -h "$HOME" 2>/dev/null | awk 'NR==2{print $3"/"$2}') ;;
      arch)   v=$(uname -m) ;;
      battery) v=$(termux-battery-status 2>/dev/null | grep -o '"percentage": *[0-9]*' | grep -o '[0-9]*')
               [[ -n $v ]] && v="🔋 ${v}%" ;;
    esac
    [[ -n $v ]] || continue
    if [[ -z $acc ]]; then
      acc=$v
    elif (( ${#acc} + 3 + ${#v} <= max )); then
      acc+=" • $v"
    fi
  done
  print -rn -- "$acc"
}

_tt_c256() {
  case $1 in
    black) REPLY=0 ;; red) REPLY=1 ;; green) REPLY=2 ;; yellow) REPLY=3 ;;
    blue) REPLY=4 ;; magenta) REPLY=5 ;; cyan) REPLY=6 ;; white) REPLY=7 ;;
    *) REPLY=$1 ;;
  esac
}

_tt_border() {
  if [[ $TT_FRAME_COLOR == gradient || -z $TT_FRAME_COLOR ]]; then
    _tt_hgrad "$1"
  else
    _tt_c256 $TT_FRAME_COLOR
    REPLY=$'\e[38;5;'${REPLY}'m'$1$'\e[0m'
  fi
}

# ============================================================
#  9) BANNER DRAW
# ============================================================
_tt_banner_draw() {
  local cols=${COLUMNS:-0}
  (( cols > 0 )) || cols=$(tput cols 2>/dev/null || echo 40)

  _tt_set_gradient
  [[ $TT_GRAD_REV == on ]] && _tt_colors=(${(Oa)_tt_colors})

  _tt_shape_set $TT_SHAPE
  local px=$TT_PAD vp=$TT_VPAD
  local avail=$cols
  if (( _s_framed )); then
    avail=$(( cols - 2 - 2 * px ))
    (( avail < 8 )) && { _s_framed=0; avail=$cols; }
  fi

  local art='' l i
  [[ -n $TT_TEXT ]] && art=$(_tt_render $avail)
  local -a lines=()
  [[ -n $art ]] && lines=("${(@f)art}")
  for (( i=1; i<=$#lines; i++ )); do
    (( ${#lines[i]} > avail )) && lines[i]=${lines[i][1,avail]}
  done
  while (( $#lines )) && [[ -z "${lines[1]// /}" ]]; do shift lines; done
  while (( $#lines )) && [[ -z "${lines[-1]// /}" ]]; do lines[-1]=(); done

  # Random logo
  local logo_name=$TT_LOGO
  if [[ $TT_RANDOM_LOGO == on && $TT_LOGO != none ]]; then
    local -a _ll=(${_tt_logo_names:#none})
    logo_name=${_ll[RANDOM % $#_ll + 1]}
  fi
  _tt_logo_get $logo_name $avail
  for (( i=1; i<=$#_tt_logo; i++ )); do
    (( ${#_tt_logo[i]} > avail )) && _tt_logo[i]=${_tt_logo[i][1,avail]}
  done
  (( $#lines || $#_tt_logo )) || return

  local tag=$TT_TAGLINE info=''
  [[ $tag == @random ]] && { _tt_quote; tag=$REPLY; }
  tag=${tag[1,avail]}
  [[ $TT_INFO == on ]] && { info=$(_tt_info_string $avail); info=${info[1,avail]}; }

  local W=0 lw=0 tw=0 off n
  for l in "${_tt_logo[@]}"; do (( ${#l} > lw )) && lw=${#l}; done
  for l in "${lines[@]}";    do (( ${#l} > tw )) && tw=${#l}; done
  for n in $lw $tw ${#tag} ${#info}; do (( n > W )) && W=$n; done
  if (( _s_framed )) && [[ $TT_FRAME_WIDTH == terminal ]]; then
    W=$avail
  fi

  local -a all=()
  # Logo position
  case $TT_LOGO_POSITION in
    below)
      off=$(( (W - tw) / 2 ))
      for l in "${lines[@]}"; do all+=("${(l:$off:)}${l}"); done
      (( $#_tt_logo && $#lines )) && all+=("")
      off=$(( (W - lw) / 2 ))
      for l in "${_tt_logo[@]}"; do all+=("${(l:$off:)}${l}"); done ;;
    *)
      off=$(( (W - lw) / 2 ))
      for l in "${_tt_logo[@]}"; do all+=("${(l:$off:)}${l}"); done
      (( $#_tt_logo && $#lines )) && all+=("")
      off=$(( (W - tw) / 2 ))
      for l in "${lines[@]}"; do all+=("${(l:$off:)}${l}"); done ;;
  esac

  local -a body
  local nr=$#all i=0 tp tcol icol
  for l in "${all[@]}"; do
    l=${(r:$W:)l}
    _tt_color_row "$l" $i $nr $W
    body+=("$REPLY")
    i=$(( i + 1 ))
  done
  if [[ $TT_TAG_COLOR == auto || -z $TT_TAG_COLOR ]]; then tcol=${_tt_colors[-1]}
  else _tt_c256 $TT_TAG_COLOR; tcol=$REPLY; fi
  _tt_c256 $TT_INFO_COLOR; icol=$REPLY
  if [[ -n $tag ]]; then
    tp=$(( (W - ${#tag}) / 2 ))
    l="${(l:$tp:)}${tag}"; l=${(r:$W:)l}
    body+=($'\e[1;38;5;'${tcol}'m'"$l"$'\e[0m')
  fi
  if [[ -n $info ]]; then
    tp=$(( (W - ${#info}) / 2 ))
    l="${(l:$tp:)}${info}"; l=${(r:$W:)l}
    body+=($'\e[38;5;'${icol}'m'"$l"$'\e[0m')
  fi

  # Scanline effect
  if [[ $TT_BANNER_SCANLINE == on ]]; then
    local -a sl=()
    for l in "${body[@]}"; do sl+=("$l"); sl+=($'\e[2m'"${(l:$W::─:)}"$'\e[0m'); done
    body=("${sl[@]}")
  fi

  local fw=$W; (( _s_framed )) && fw=$(( W + 2 + 2 * px ))
  local pad
  case $TT_ALIGN in
    left)  pad=0 ;;
    right) pad=$(( cols - fw )) ;;
    *)     pad=$(( (cols - fw) / 2 )) ;;
  esac
  (( pad < 0 )) && pad=0
  local sp=${(l:$pad:)}

  repeat $TT_MARGIN_TOP echo
  [[ $TT_MOTIF != none ]] && _tt_motif_line
  [[ $TT_SHAPE == lines ]] && _tt_line $cols
  if (( _s_framed )); then
    local nn=$(( W + 2 * px )) hb hbb ps blank k lc rc z=$'\e[0m'
    local -a vb=()
    hb=${(l:$nn::x:)};  hb=${hb//x/$_s_h}
    hbb=${(l:$nn::x:)}; hbb=${hbb//x/$_s_hb}
    ps=${(l:$px:)}
    blank=${(l:$W:)}
    if [[ $TT_FRAME_COLOR == gradient || -z $TT_FRAME_COLOR ]]; then
      lc=$'\e[38;5;'${_tt_colors[1]}'m'; rc=$'\e[38;5;'${_tt_colors[-1]}'m'
    else
      _tt_c256 $TT_FRAME_COLOR; lc=$'\e[38;5;'${REPLY}'m'; rc=$lc
    fi
    for (( k=0; k<vp; k++ )); do vb+=("$blank"); done
    if (( _s_topbot )); then _tt_border "${_s_tl}${hb}${_s_tr}"; _tt_out "${sp}${REPLY}"; fi
    for l in "${vb[@]}" "${body[@]}" "${vb[@]}"; do
      _tt_out "${sp}${lc}${_s_v}${z}${ps}${l}${ps}${rc}${_s_vr}${z}"
    done
    if (( _s_topbot )); then _tt_border "${_s_bl}${hbb}${_s_br}"; _tt_out "${sp}${REPLY}"; fi
  else
    for l in "${body[@]}"; do _tt_out "${sp}${l}"; done
  fi
  [[ $TT_SHAPE == lines ]] && _tt_line $cols
  [[ $TT_MOTIF != none ]] && _tt_motif_line
  repeat $TT_MARGIN_BOTTOM echo
}

_tt_intro_matrix() {
  local cols=${COLUMNS:-0} rows=${LINES:-0} f c line chars='01abcdef$#@%&*+=<>' n
  (( cols > 0 )) || cols=$(tput cols 2>/dev/null || echo 40)
  (( rows > 0 )) || rows=$(tput lines 2>/dev/null || echo 20)
  (( rows > 18 )) && rows=18
  n=${#chars}
  for (( f=0; f<rows; f++ )); do
    line=''
    for (( c=0; c<cols; c++ )); do
      if (( RANDOM % 4 == 0 )); then
        line+=$'\e[38;5;'$(( 22 + (RANDOM % 5) * 6 ))'m'${chars[RANDOM % n + 1]}
      else
        line+=' '
      fi
    done
    print -r -- "$line"$'\e[0m'
    sleep 0.04
  done
  sleep 0.2; clear
}

_tt_run_startup() {
  [[ -n $TT_STARTUP_CMD && $TT_RAW_MODE != on ]] && eval "$TT_STARTUP_CMD"
}

_tt_play_banner() {
  case $TT_ANIM in matrix|matrix+reveal) _tt_intro_matrix ;; esac
  case $TT_ANIM in
    reveal|matrix+reveal) _tt_delay=0.05 ;;
    slow) _tt_delay=0.12 ;;
    fast) _tt_delay=0.02 ;;
  esac
  _tt_banner_draw
  _tt_delay=''
}

banner() {
  [[ $TT_RAW_MODE == on || $TT_BANNER_ON_START == off ]] && return
  if [[ $1 == -q ]]; then _tt_banner_draw; return; fi
  _tt_play_banner
  _tt_run_startup
}

# ============================================================
# 10) FONTS
# ============================================================
_tt_fonts() {
  local d f
  _tt_fontlist=()
  d="$PREFIX/share/figlet"
  [[ -d $d ]] || d="/usr/share/figlet"
  if [[ -d $d ]]; then
    for f in "$d"/*.tlf(N) "$d"/*.flf(N); do _tt_fontlist+=("${f:t:r}"); done
  fi
  _tt_fontlist=(${(ou)_tt_fontlist})
}

_tt_font_preview() {
  local f=$1 cols=${COLUMNS:-40} txt=${2:-$TT_TEXT}
  (( cols > 0 )) || cols=40
  echo -e "\e[1;36m── ${f} ──\e[0m"
  if command -v toilet >/dev/null 2>&1; then
    toilet -f "$f" -w $cols -- "$txt" 2>/dev/null || echo "(font unavailable)"
  else
    figlet -w $cols -f "$f" -- "$txt" 2>/dev/null || echo "(font unavailable)"
  fi
}

_tt_font_gallery() {
  local f i=1 idx
  local -a cur=(mono12 mono9 pagga future smblock big smslant standard slant doh shadow term bigmono12 smmono12 emboss circle letter banner3-D banner3 bigfig thick)
  local -a ok=()
  _tt_fonts; clear
  echo -e "\e[1;36m── Font gallery (prévisualisation) ──\e[0m\n"
  for f in $cur; do
    (( ${_tt_fontlist[(Ie)$f]} )) || continue
    ok+=($f)
    printf '\e[1;32m%2d)\e[0m ' $i
    _tt_font_preview $f "Sample ABC123"
    echo
    i=$(( i + 1 ))
  done
  _tt_ask "Numéro pour appliquer (Entrée = retour) > "
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#ok )); then
    TT_FONT=${ok[_tt_in]}; _tt_commit
    echo -e "\n✔ Font appliquée : $TT_FONT"; sleep 1
  fi
}

_tt_menu_font() {
  while true; do
    clear
    _tt_head "BANNER FONT"
    _tt_item 1 "Choisir dans la liste" "$TT_FONT"
    _tt_item 2 "Galerie (preview)" ""
    _tt_item 3 "Prévisualiser une police" ""
    _tt_item 4 "Auto (meilleur choix)" ""
    echo -e "  \e[2mAperçu police actuelle:\e[0m"
    [[ $TT_FONT != auto ]] && _tt_font_preview "$TT_FONT" "Preview" || \
      _tt_font_preview "mono9" "Preview"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_pick_font ;;
      2) _tt_font_gallery ;;
      3) _tt_ask "Nom > "; clear; [[ -n $_tt_in ]] && _tt_font_preview "$_tt_in"; _tt_pause ;;
      4) TT_FONT=auto; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_pick_font() {
  local i cc=$(( ${COLUMNS:-40} / 20 ))
  (( cc < 1 )) && cc=1
  _tt_fonts; clear
  echo -e "\e[1;36m── Available fonts ──\e[0m"
  for (( i=1; i<=$#_tt_fontlist; i++ )); do
    printf '%3d) %-16s' $i ${_tt_fontlist[i]}
    (( i % cc == 0 )) && echo
  done
  echo
  _tt_ask "Numéro ou nom (Entrée = annuler) > "
  [[ -z $_tt_in ]] && return
  if [[ $_tt_in == <-> ]]; then
    (( _tt_in >= 1 && _tt_in <= $#_tt_fontlist )) || return
    TT_FONT=${_tt_fontlist[_tt_in]}
  elif (( ${_tt_fontlist[(Ie)$_tt_in]} )); then
    TT_FONT=$_tt_in
  else
    echo "Unknown font."; sleep 1; return
  fi
  clear; _tt_font_preview "$TT_FONT" "Preview: $TT_TEXT"
  _tt_ask "Appliquer cette police ? [Y/n] > "
  [[ $_tt_in == (n|N|no) ]] && return
  _tt_commit
}

# ============================================================
# 11) PRESETS
# ============================================================
typeset -a _tt_presets=(termux hacker hackerpro kali matrix neon sunset ice gold minimal skull retro dracula nord gruvbox tokyo solarized cyberpunk vaporwave synthwave pastel forest ocean ember lava ghost rocket cat alien tux heart paper ubuntu midnight sakura cobalt amber cyberpunk2077 bladerunner tron hackergreen matrixrain nordaurora draculapro gruvboxdark tokyonight catppuccin rosepine kanagawa everforest solarizeddark solarizedlight synthwave84 outrun neoncity darkknight ironman hulk spiderman retroterminal ambertcrt greencrt random randcolors randbanner)
typeset -g _tt_pscheme=''

_tt_p() {
  TT_GRADIENT=$1 TT_GRAD_DIR=$2 TT_SHAPE=$3 TT_STYLE=$4 TT_SYMBOL=$5
  TT_C_FRAME=$6 TT_C_USER=$7 TT_C_HOST=$8 TT_C_PATH=$9 TT_C_SYMBOL=${10}
  [[ -n ${11} ]] && TT_LOGO=${11}
  _tt_pscheme=${12}
}

_tt_preset() {
  _tt_pscheme=''
  case $1 in
    randcolors|randbanner) ;;
    *) TT_LOGO=none; TT_GRAD_REV=off; TT_CASE=normal; TT_FILTER=none; TT_LINECHAR='━' ;;
  esac
  case $1 in
    termux)     _tt_p mono     vertical   none    classic '$'   white green white white green '' termux ;;
    hacker)     _tt_p fire     vertical   lines   box     '❯❯❯' red magenta cyan white green ''     h4ck3r ;;
    hackerpro)  _tt_p cyber    diagonal   heavy   powerline '⚡' 201 46 51 white 46 '' cyberpunk ;;
    ubuntu)     _tt_p ember    horizontal round   classic '❯'   130 208 214 255 202 '' '' ;;
    midnight)   _tt_p galaxy   diagonal   double  dual    'λ'   54 129 165 255 201 '' tokyo ;;
    sakura)     _tt_p rose     horizontal round   round   '✿'   197 213 218 255 219 cat catppuccin ;;
    cobalt)     _tt_p ocean    vertical   heavy   kali    '➜'   27 33 39 255 51 '' oceanic ;;
    amber)      _tt_p gold     diagonal   double  classic '$'   136 178 220 255 220 '' gruvbox ;;
    kali)       _tt_p ocean    horizontal round   kali    '$'   33  75  45  white 39   ''     '' ;;
    matrix)     _tt_p matrix   vertical   box     box     '❯'   34  46  40  120   46   ''     matrix ;;
    neon)       _tt_p cyber    horizontal double  round   '➜'   201 213 51  255   129  ''     '' ;;
    sunset)     _tt_p sunset   diagonal   heavy   round   '▶'   203 215 221 255   209  ''     '' ;;
    ice)        _tt_p ice      horizontal corners classic '❯'   45  51  123 255   87   ''     '' ;;
    gold)       _tt_p gold     vertical   double  double  '»'   178 220 136 255   184  ''     '' ;;
    minimal)    _tt_p mono     vertical   none    min     '❯'   244 250 250 255   46   ''     '' ;;
    skull)      _tt_p blood    vertical   heavy   double  '☠'   124 196 203 255   196  skull  h4ck3r ;;
    retro)      _tt_p forest   vertical   box     classic '>'   34  40  70  156   46   terminal matrix ;;
    dracula)    _tt_p purple   horizontal round   round   '❯'   141 212 117 253   84   ''     dracula ;;
    nord)       _tt_p sky      horizontal round   classic '❯'   110 111 117 253   108  ''     nord ;;
    gruvbox)    _tt_p ember    vertical   box     line    '➜'   172 214 108 223   142  ''     gruvbox ;;
    tokyo)      _tt_p vapor    diagonal   round   round   '❯'   105 141 111 189   114  ''     tokyo ;;
    solarized)  _tt_p sky      vertical   lines   classic '$'   33  136 37  245   64   ''     solarized ;;
    cyberpunk)  _tt_p cyber    horizontal heavy   double  '▶'   201 226 51  255   201  ''     cyberpunk ;;
    vaporwave)  _tt_p vapor    horizontal dashed  round   '✦'   213 177 87  225   219  ''     synthwave ;;
    synthwave)  _tt_p sunset   diagonal   block   double  '➤'   199 213 51  255   227  ''     synthwave ;;
    pastel)     _tt_p pastel   horizontal round   round   '❯'   183 218 159 255   157  ''     catppuccin ;;
    forest)     _tt_p forest   vertical   dots    box     '➜'   65  107 108 187   71   ''     everforest ;;
    ocean)      _tt_p ocean    horizontal double  double  '≫'   39  45  81  255   51   ''     oceanic ;;
    ember)      _tt_p ember    vertical   heavy   line    '▶'   166 208 214 255   202  ''     monokai ;;
    lava)       _tt_p lava     vertical   heavy   double  '▶'   160 202 220 255   196  ''     ayu ;;
    ghost)      _tt_p mono     vertical   round   classic '∴'   250 255 245 252   255  ghost  github ;;
    rocket)     _tt_p sky      vertical   box     kali    '$'   75  81  117 255   39   rocket onedark ;;
    cat)        _tt_p candy    horizontal dashed  min     '➜'   218 213 159 255   219  cat    rosepine ;;
    alien)      _tt_p toxic    vertical   sides   round   '⌁'   118 154 82  255   46   alien  matrix ;;
    tux)        _tt_p steel    vertical   box     classic '$'   244 255 220 250   220  tux    github ;;
    heart)      _tt_p rose     vertical   round   round   '♥'   197 211 218 255   197  heart  catppuccin ;;
    paper)      _tt_p "17 18 19 20 21 27" vertical box classic '$' 240 25 30 238 124 '' solarized-light ;;
    cyberpunk2077) _tt_p cyberpunk horizontal heavy double '▶' 201 226 51 255 201 robot cyberpunk ;;
    bladerunner)   _tt_p synthwave diagonal block  double '➤' 199 213 51 255 227 '' synthwave ;;
    tron)          _tt_p cyber    horizontal tech  double '⚡' 51 201 159 255 51 robot cyberpunk ;;
    hackergreen)   _tt_p matrixgreen vertical lines box '❯' 46 82 40 118 46 '' matrix ;;
    matrixrain)    _tt_p matrix   vertical  heavy double '❯' 34 46 40 120 46 matrix matrix ;;
    nordaurora)    _tt_p aurora   diagonal  round  round '❯' 110 111 117 253 108 '' nord ;;
    draculapro)    _tt_p dracula  horizontal heavy double '❯' 141 212 117 253 84 '' dracula ;;
    gruvboxdark)   _tt_p gruvbox  vertical  box   line '➜' 172 214 108 223 142 '' gruvbox ;;
    tokyonight)    _tt_p tokyo    diagonal  round round '❯' 105 141 111 189 114 '' tokyo ;;
    catppuccin)    _tt_p pastel   horizontal round round '❯' 183 218 159 255 157 '' catppuccin ;;
    rosepine)      _tt_p rose     horizontal round round '✿' 197 213 218 255 219 cat rosepine ;;
    kanagawa)      _tt_p aurora   vertical  heavy double '❯' 109 110 111 253 108 '' kanagawa ;;
    everforest)    _tt_p forest   vertical  dots  box '➜' 65 107 108 187 71 '' everforest ;;
    solarizeddark) _tt_p sky      vertical  lines classic '$' 33 136 37 245 64 '' solarized ;;
    solarizedlight) _tt_p "17 18 19 20 21 27" vertical box classic '$' 240 25 30 238 124 '' solarized-light ;;
    synthwave84)   _tt_p synthwave horizontal heavy double '➤' 199 213 51 255 227 '' synthwave ;;
    outrun)        _tt_p neonpink horizontal heavy double '➤' 213 177 87 225 219 '' synthwave ;;
    neoncity)      _tt_p cyberpunk vertical tech double '⚡' 201 226 51 255 201 '' cyberpunk ;;
    darkknight)    _tt_p darksoul vertical heavy double '🦇' 236 240 244 250 252 '' '' ;;
    ironman)       _tt_p fire     horizontal round double '✦' 196 208 220 255 202 '' '' ;;
    hulk)          _tt_p lime     horizontal heavy double '✚' 22 46 82 118 46 '' '' ;;
    spiderman)     _tt_p ruby     diagonal  heavy double '✷' 52 88 124 160 196 '' '' ;;
    retroterminal) _tt_p retro    vertical  ascii classic '$' 94 130 136 142 178 '' terminal matrix ;;
    ambertcrt)     _tt_p amber    vertical  box   classic '❯' 136 178 184 220 178 '' terminal '' ;;
    greencrt)      _tt_p matrixgreen vertical lines classic '❯' 46 82 40 118 46 '' terminal matrix ;;
    random)
      local -a dr=(vertical horizontal diagonal) lg=(none ${_tt_logo_names:#none})
      local -a sy=('❯❯❯' '❯' '➜' 'λ' '$' '»' '▶' '⚡' '➤' '≫' '∴') co=(red green yellow blue magenta cyan 33 45 51 82 129 165 196 201 208 220)
      TT_GRADIENT=${_tt_gnames[RANDOM % $#_tt_gnames + 1]}
      TT_GRAD_DIR=${dr[RANDOM % $#dr + 1]}
      TT_SHAPE=${_tt_shapes[RANDOM % $#_tt_shapes + 1]}
      TT_LOGO=${lg[RANDOM % $#lg + 1]}
      TT_STYLE=${_tt_styles[RANDOM % ($#_tt_styles - 1) + 1]}
      TT_SYMBOL=${sy[RANDOM % $#sy + 1]}
      TT_C_FRAME=${co[RANDOM % $#co + 1]}; TT_C_USER=${co[RANDOM % $#co + 1]}
      TT_C_HOST=${co[RANDOM % $#co + 1]};  TT_C_SYMBOL=${co[RANDOM % $#co + 1]}
      TT_C_PATH=white ;;
    randcolors)
      local -a sy=('❯❯❯' '❯' '➜' 'λ' '$' '»' '▶' '⚡' '➤' '≫' '∴') co=(red green yellow blue magenta cyan 33 45 51 82 129 165 196 201 208 220)
      TT_SYMBOL=${sy[RANDOM % $#sy + 1]}
      TT_C_FRAME=${co[RANDOM % $#co + 1]}; TT_C_USER=${co[RANDOM % $#co + 1]}
      TT_C_HOST=${co[RANDOM % $#co + 1]};  TT_C_SYMBOL=${co[RANDOM % $#co + 1]} ;;
    randbanner)
      local -a dr=(vertical horizontal diagonal) lg=(none ${_tt_logo_names:#none})
      TT_GRADIENT=${_tt_gnames[RANDOM % $#_tt_gnames + 1]}
      TT_GRAD_DIR=${dr[RANDOM % $#dr + 1]}
      TT_SHAPE=${_tt_shapes[RANDOM % $#_tt_shapes + 1]}
      TT_LOGO=${lg[RANDOM % $#lg + 1]} ;;
    *) return 1 ;;
  esac
  TT_RAW_MODE=off; TT_BANNER_ON_START=on
}

_tt_demo() {
  local p
  echo "Ctrl-C to stop."; sleep 1
  {
    for p in $_tt_presets; do
      [[ $p == rand* ]] && continue
      _tt_preset $p; _tt_set_gradient; _tt_build_prompt
      clear; echo -e "\e[1;36m── $p ──\e[0m"; _tt_banner_draw; print -P -- "$PROMPT"; echo
      sleep 1.6
    done
  } always {
    _tt_defaults; _tt_load_file "$TT_CONF"; _tt_commit
  }
}

# ============================================================
# 12) TERMUX / LINUX: colors, font, keys, behavior
# ============================================================
typeset -a _tt_schemes=(termux h4ck3r dracula nord gruvbox tokyo matrix solarized solarized-light catppuccin catppuccin-mocha catppuccin-latte onedark monokai rosepine everforest github synthwave cyberpunk kanagawa ayu oceanic material nightowl palenight)

_tt_scheme() {
  case $1 in
    termux)    reply=(000000 ffffff ffffff  000000 cd0000 00cd00 cdcd00 0000ee cd00cd 00cdcd e5e5e5  7f7f7f ff0000 00ff00 ffff00 5c5cff ff00ff 00ffff ffffff) ;;
    h4ck3r)    reply=(2b2f3a e6e6e6 00ff88  1b1d26 ff5555 50fa7b f1fa8c 6272ff ff79c6 8be9fd e6e6e6  6b7280 ff6e6e 69ff94 ffffa5 7d8bff ff92df a4ffff ffffff) ;;
    dracula)   reply=(282a36 f8f8f2 f8f8f2  21222c ff5555 50fa7b f1fa8c bd93f9 ff79c6 8be9fd f8f8f2  6272a4 ff6e6e 69ff94 ffffa5 d6acff ff92df a4ffff ffffff) ;;
    nord)      reply=(2e3440 d8dee9 88c0d0  3b4252 bf616a a3be8c ebcb8b 81a1c1 b48ead 88c0d0 e5e9f0  4c566a bf616a a3be8c ebcb8b 81a1c1 b48ead 8fbcbb eceff4) ;;
    gruvbox)   reply=(282828 ebdbb2 fe8019  282828 cc241d 98971a d79921 458588 b16286 689d6a a89984  928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c ebdbb2) ;;
    tokyo)     reply=(1a1b26 c0caf5 c0caf5  15161e f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff a9b1d6  414868 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff c0caf5) ;;
    matrix)    reply=(000000 00ff41 00ff41  0a0a0a ff3b3b 00ff41 d7ff00 008f11 00b86b 00ffd5 b7ffb7  0d3b12 ff6b6b 39ff14 f0ff6b 00c040 4dffb0 7dffe8 eaffea) ;;
    solarized) reply=(002b36 839496 93a1a1  073642 dc322f 859900 b58900 268bd2 d33682 2aa198 eee8d5  002b36 cb4b16 586e75 657b83 839496 6c71c4 93a1a1 fdf6e3) ;;
    solarized-light) reply=(fdf6e3 657b83 586e75  073642 dc322f 859900 b58900 268bd2 d33682 2aa198 eee8d5  002b36 cb4b16 586e75 657b83 839496 6c71c4 93a1a1 fdf6e3) ;;
    catppuccin) reply=(1e1e2e cdd6f4 f5e0dc  45475a f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 bac2de  585b70 f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 a6adc8) ;;
    catppuccin-mocha) reply=(1e1e2e cdd6f4 f5e0dc  45475a f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 bac2de  585b70 f38ba8 a6e3a1 f9e2af 89b4fa f5c2e7 94e2d5 a6adc8) ;;
    catppuccin-latte) reply=(eff1f5 4c4f69 dc8a78  5c5f77 d20f39 40a02b df8e1d 1e66f5 ea76cb 179299 acb0be  6c6f85 d20f39 40a02b df8e1d 1e66f5 ea76cb 179299 bcc0cc) ;;
    onedark)    reply=(282c34 abb2bf 528bff  3f4451 e06c75 98c379 e5c07b 61afef c678dd 56b6c2 abb2bf  4f5666 e06c75 98c379 e5c07b 61afef c678dd 56b6c2 ffffff) ;;
    monokai)    reply=(272822 f8f8f2 f8f8f0  272822 f92672 a6e22e f4bf75 66d9ef ae81ff a1efe4 f8f8f2  75715e f92672 a6e22e f4bf75 66d9ef ae81ff a1efe4 f9f8f5) ;;
    rosepine)   reply=(191724 e0def4 e0def4  26233a eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4  6e6a86 eb6f92 31748f f6c177 9ccfd8 c4a7e7 ebbcba e0def4) ;;
    everforest) reply=(2d353b d3c6aa d3c6aa  475258 e67e80 a7c080 dbbc7f 7fbbb3 d699b6 83c092 d3c6aa  475258 e67e80 a7c080 dbbc7f 7fbbb3 d699b6 83c092 d3c6aa) ;;
    github)     reply=(0d1117 c9d1d9 58a6ff  484f58 ff7b72 3fb950 d29922 58a6ff bc8cff 39c5cf b1bac4  6e7681 ffa198 56d364 e3b341 79c0ff d2a8ff 56d4dd f0f6fc) ;;
    synthwave)  reply=(262335 ffffff f92aad  262335 fe4450 72f1b8 fede5d 03edf9 ff7edb 36f9f6 ffffff  495495 fe4450 72f1b8 f97e72 03edf9 ff7edb 36f9f6 ffffff) ;;
    cyberpunk)  reply=(0b0c10 00ff9c ff00c8  0b0c10 ff2a6d 05ffa1 f9f002 01c5ff ff00c8 00f0ff d1f7ff  3a3f5a ff6e9c 5cffc4 fff75e 5ad7ff ff5cde 7cf9ff ffffff) ;;
    kanagawa)   reply=(1f1f28 dcd7ba c8c093  090618 c34043 76946a c0a36e 7e9cd8 957fb8 6a9589 c8c093  727169 e82424 98bb6c e6c384 7fb4ca 938aa9 7aa89f dcd7ba) ;;
    ayu)        reply=(0a0e14 b3b1ad e6b450  01060e ea6c73 91b362 f9af4f 53bdfa fae994 90e1c6 c7c7c7  686868 f07178 c2d94c ffb454 59c2ff ffee99 95e6cb ffffff) ;;
    oceanic)    reply=(1b2b34 c0c5ce c0c5ce 1b2b34 ec5f67 99c794 fac863 6699cc c594c5 5fb3b3 c0c5ce 65737e ec5f67 99c794 fac863 6699cc c594c5 5fb3b3 d8dee9) ;;
    material)   reply=(263238 eef1f4 eef1f4 263238 f07178 c3e88d ffcb6b 82aaff c792ea 89ddff eef1f4 546e7a f07178 c3e88d ffcb6b 82aaff c792ea 89ddff ffffff) ;;
    nightowl)   reply=(011627 d6deeb 80a4c2 011627 ef5350 22da6e addb67 82aaff c792ea 21c7a8 ffffff 575656 ef5350 22da6e ffeb95 82aaff c792ea 7fdbca ffffff) ;;
    palenight)  reply=(292d3e a6accd a6accd 292d3e f07178 c3e88d ffcb6b 82aaff c792ea 89ddff d0d0d0 676e95 f78c6c c3e88d ffcb6b 82aaff c792ea 89ddff ffffff) ;;
    *) return 1 ;;
  esac
}

_tt_scheme_apply() {
  if [[ $TT_OS != termux ]]; then
    print -u2 -- "Terminal color schemes can only be applied through Termux."
    return 1
  fi
  _tt_scheme "$1" || { print -u2 -- "Unknown color scheme: $1"; return 1; }
  local -a colors=("${reply[@]}")
  (( $#colors == 19 )) || { print -u2 -- "Invalid color data for scheme: $1"; return 1; }
  local file="$HOME/.termux/colors.properties" i
  mkdir -p "$HOME/.termux" || return 1
  {
    print -r -- "background=#${colors[1]}"
    print -r -- "foreground=#${colors[2]}"
    print -r -- "cursor=#${colors[3]}"
    for (( i=4; i<=19; i++ )); do
      print -r -- "color$(( i - 4 ))=#${colors[i]}"
    done
  } > "$file" || return 1
  if ! command -v termux-reload-settings >/dev/null 2>&1; then
    print -u2 -- "Scheme saved, but termux-reload-settings is unavailable."
    return 1
  fi
  termux-reload-settings || { print -u2 -- "Could not reload Termux settings."; return 1; }
  TT_SCHEME=$1
  _tt_save
}

# ============================================================
# 15) MAINTENANCE
# ============================================================
_tt_self_update() {
  local url="https://raw.githubusercontent.com/$TT_REPO/$TT_REPO_BRANCH/$TT_REPO_FILE"
  local tmp="${TMPDIR:-/tmp}/tt-update.$$.sh"
  mkdir -p "${tmp:h}"
  echo "Checking repository $TT_REPO ..."
  if ! curl -fsSL --max-time 25 -o "$tmp" "$url"; then
    rm -f "$tmp"
    echo "✘ Cannot read the repository (connection? private repo or wrong name?)"
    echo "  $url"
    return 1
  fi
  if ! head -n 1 "$tmp" | grep -q '^#!' || ! grep -q 'ZSHRC_EOF' "$tmp"; then
    rm -f "$tmp"; echo "✘ The repository file is not a valid install.sh."; return 1
  fi
  if [[ -f $TT_INSTALLED && "$(sha256sum < "$tmp")" == "$(sha256sum < "$TT_INSTALLED")" ]]; then
    rm -f "$tmp"
    echo "✔ You are already up to date (v$TT_VERSION). No update available."
    return 0
  fi
  if [[ -f $TT_INSTALLED ]]; then
    echo "● An update is available."
  else
    echo "● Installed version unknown: update offered as a precaution."
  fi
  echo "  It will replace your current version (your settings are kept)."
  _tt_ask "Install the update? [y/N] > "
  if [[ $_tt_in != (y|Y|yes) ]]; then
    rm -f "$tmp"; echo "Cancelled."; return 0
  fi
  if bash "$tmp" --update; then
    rm -f "$tmp"
    _tt_restart=1
    echo "✔ Update installed. The shell will restart."
  else
    rm -f "$tmp"
    echo "✘ The update failed. Your current version is kept."
    return 1
  fi
}

_tt_update() {
  local d
  for d in $ZSH/custom/plugins/zsh-*(N/); do
    echo "→ ${d:t}"; git -C "$d" pull --ff-only -q 2>&1 | tail -n 1
  done
  if [[ -d $ZSH/.git ]]; then echo "→ oh-my-zsh"; git -C "$ZSH" pull --ff-only -q 2>&1 | tail -n 1; fi
  echo "✔ Done."
}

_tt_doctor() {
  local c d
  for c in zsh git curl toilet figlet unzip tput fastfetch aspell; do
    if command -v $c >/dev/null 2>&1; then printf ' \e[1;32m✔\e[0m %s\n' $c
    else printf ' \e[1;31m✘\e[0m %s\n' $c; fi
  done
  if [[ $TT_OS == termux ]]; then
    for c in termux-reload-settings termux-battery-status; do
      if command -v $c >/dev/null 2>&1; then printf ' \e[1;32m✔\e[0m %s\n' $c
      else printf ' \e[1;31m✘\e[0m %s\n' $c; fi
    done
  fi
  for d in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    if [[ -d $ZSH/custom/plugins/$d ]]; then printf ' \e[1;32m✔\e[0m plugin %s\n' $d
    else printf ' \e[1;31m✘\e[0m plugin %s\n' $d; fi
  done
  echo
  echo "OS detected: $TT_OS"
  echo "Install a missing one: pkg install NAME (Termux) / apt install NAME (Linux)"
}

_tt_uninstall() {
  local -a b=($HOME/.zshrc.backup.*(N))
  if (( ! $#b )); then echo "No ~/.zshrc.backup.* backup found."; return 1; fi
  echo "Most recent backup: ${b[-1]}"
  _tt_ask "Restore the old .zshrc? (yes/no) > "
  [[ $_tt_in == (yes|y) ]] || { echo "Cancelled."; return 1; }
  cp "${b[-1]}" "$HOME/.zshrc" && echo "✔ Restored. To go back to bash: chsh -s bash then restart."
}

# ============================================================
# 16) MENUS — components
# ============================================================
_tt_ask() { print -rn -- $'\e[1;33m'"${1:-Choice > }"$'\e[0m'; read -r _tt_in || _tt_in=0; }
_tt_pause() { print -rn -- $'\e[2mPress Enter...\e[0m'; read -r _ || true; }

_tt_head() {
  local t=$1 w=50
  (( ${COLUMNS:-50} < 52 )) && w=$(( ${COLUMNS:-50} - 2 ))
  local bar=${(l:$w::═:)}
  local p=$(( (w - ${#t}) / 2 )) q=$(( w - (w - ${#t}) / 2 - ${#t} ))
  printf '\e[1;36m╔%s╗\n║\e[1;35m%*s%s%*s\e[1;36m║\n╚%s╝\e[0m\n' "$bar" $p '' "$t" $q '' "$bar"
}

_tt_item() {
  local col=33 txt=$3
  case $3 in on) col=32; txt='● on' ;; off) col=31; txt='○ off' ;; esac
  printf '  \e[1;32m%2s)\e[0m %-20s \e[1;%sm%s\e[0m\n' "$1" "$2" $col "$txt"
}

_tt_choose() {
  local var=$1 title=$2; shift 2
  local -a o=("$@")
  local i cur=${(P)var} maxl=0 per=1 mark
  for i in $o; do (( ${#i} > maxl )) && maxl=${#i}; done
  (( maxl <= 6 )) && per=4
  echo -e "\n\e[1;36m── ${title} ──\e[0m"
  for (( i=1; i<=$#o; i++ )); do
    mark=''; [[ ${o[i]} == $cur ]] && mark='*'
    if [[ ${o[i]} == $cur ]]; then printf ' \e[1;32m%2d)\e[1;33m %-8s\e[0m' $i "${o[i]}${mark}"
    else printf ' \e[1;32m%2d)\e[0m %-8s' $i "${o[i]}"; fi
    (( i % per == 0 || per == 1 )) && echo
  done
  (( per > 1 && $#o % per != 0 )) && echo
  echo -e "  \e[1;31m 0)\e[0m Cancel"
  _tt_ask
  [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#o )) || return 1
  local pick=${o[_tt_in]}
  if [[ $pick == 'other…' ]]; then
    _tt_ask "Value > "
    [[ -n $_tt_in ]] || return 1
    pick=$(_tt_clean "$_tt_in")
  fi
  typeset -g "$var=$pick"
}

_tt_toggle_menu() {
  local title=$1 pre=$2; shift 2
  local -a items=("$@")
  local i lab var
  while true; do
    clear
    [[ $pre != - ]] && $pre
    _tt_head "$title"
    for (( i=1; i<=$#items; i++ )); do
      lab=${items[i]%%|*}; var=${items[i]##*|}
      _tt_item $i "$lab" "${(P)var}"
    done
    echo -e "  \e[1;31m 0)\e[0m Back"
    _tt_ask
    [[ $_tt_in == (0|q|"") ]] && break
    [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#items )) || continue
    var=${items[_tt_in]##*|}
    _tt_toggle $var
    case $var in TT_AUTOSUGGEST|TT_SYNTAX_HL|TT_COMPLETIONS|TT_RAW_MODE|TT_CLEAR_BANNER) _tt_restart=1 ;; esac
    _tt_commit
  done
}

_tt_pv_banner() { [[ $TT_MENU_PREVIEW == on ]] && _tt_banner_draw; }
_tt_pv_prompt() { echo -e "\e[2mPreview:\e[0m"; print -P -- "$PROMPT"; echo; }

_tt_palette() {
  local i
  for (( i=0; i<16; i++ )); do
    printf '\e[48;5;%dm %3d \e[0m' $i $i
    (( (i+1) % 8 == 0 )) && echo
  done
  echo -e "\e[2mnames: black red green yellow blue magenta cyan white  |  or 0-255\e[0m"
}

_tt_show() {
  local v
  for v in $_tt_vars; do printf '  %-20s %s\n' $v "${(P)v}"; done
}

# ============================================================
# 17) MENUS — menu principal
# ============================================================
_tt_menu_main() {
  local raw=''
  _tt_restart=0
  while true; do
    clear
    _tt_head "TERMINAL CUSTOMIZATION"
    printf '  \e[2mTheme created by \e[0m\e[1;35m%s\e[0m\e[2m • v%s • github.com/%s\e[0m\n' "$TT_AUTHOR" "$TT_VERSION" "$TT_AUTHOR"
    printf '  \e[2mOS: %s\e[0m\n\n' "$TT_OS"
    [[ $TT_RAW_MODE == on ]] && raw='RAW MODE' || raw=''
    _tt_item 1 "Themes prédéfinis" ""
    _tt_item 2 "Banner" "$TT_TEXT"
    _tt_item 3 "Prompt" "$TT_STYLE"
    _tt_item 4 "Settings" ""
    _tt_item 5 "Profiles" ""
    _tt_item 6 "Outils" "$raw"
    echo -e "  \e[1;31m 0)\e[0m Quitter"
    echo
    _tt_ask
    case $_tt_in in
      1) _tt_menu_presets ;;
      2) _tt_menu_banner ;;
      3) _tt_menu_prompt ;;
      4) _tt_menu_settings ;;
      5) _tt_menu_profiles ;;
      6) _tt_menu_tools ;;
      0|q|"") break ;;
    esac
  done
  if (( _tt_restart )); then
    _tt_ask "Apply now (restarts the shell)? [Y/n] "
    [[ $_tt_in == (n|N|no) ]] || exec zsh
  else
    clear; banner -q
  fi
}

# ============================================================
#  MENU SETTINGS
# ============================================================
_tt_menu_settings() {
  while true; do
    clear
    _tt_head "SETTINGS"
    local n_alias=0
    [[ -f $TT_ALIASES ]] && n_alias=$(grep -c '^alias ' "$TT_ALIASES" 2>/dev/null || echo 0)
    [[ -z $n_alias ]] && n_alias=0
    _tt_item 1  "Plugins interactifs" ""
    _tt_item 2  "Shell & comportement" ""
    _tt_item 3  "Historique" "$TT_HIST_SIZE"
    _tt_item 4  "Aliases & packs" "$n_alias"
    _tt_item 5  "Couleurs ls" "$TT_LS_THEME"
    _tt_item 6  "Éditeur par défaut" "$TT_EDITOR"
    _tt_item 7  "Terminal" ""
    _tt_item 8  "Commande de démarrage" "${TT_STARTUP_CMD:+oui}"
    _tt_item 9  "Couleur suggestion" "$TT_SUGGEST_COLOR"
    _tt_item 10 "Taille police" "$TT_FONT_SIZE"
    _tt_item 11 "Taille en-tête" "$TT_HEADER_SIZE"
    _tt_item 12 "Mise à jour auto" "$TT_AUTO_UPDATE"
    _tt_item 13 "Son terminal" "$TT_SOUND"
    _tt_item 14 "Curseur clignotant" "$TT_CURSOR_BLINK"
    _tt_item 15 "Bannière sur clear" "$TT_CLEAR_BANNER"
    _tt_item 16 "Notif cmd longue" "$TT_NOTIFY_LONG"
    _tt_item 17 "ls auto après cd" "$TT_AUTOLS"
    _tt_item 18 "Sécurité (rm -rf)" "$TT_CONFIRM_RM"
    _tt_item 19 "Message de bienvenue" "${TT_WELCOME_MSG:+oui}"
    _tt_item 20 "Couleur dossier" "$TT_DIR_COLOR"
    _tt_item 21 "Correcteur orthographique" "$TT_SPELLCHECK"
    _tt_item 22 "Afficher batterie (prompt)" "$TT_SHOW_BATTERY"
    _tt_item 23 "Afficher réseau (prompt)" "$TT_SHOW_NETWORK"
    _tt_item 24 "Auto profil par dossier" "$TT_PROFILE_AUTO"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_toggle_menu "PLUGINS INTERACTIFS" - \
           "Autosuggestion|TT_AUTOSUGGEST" "Coloration syntaxe|TT_SYNTAX_HL" \
           "Complétions étendues|TT_COMPLETIONS" "Banner au démarrage|TT_BANNER_ON_START" \
           "Preview dans menus|TT_MENU_PREVIEW" ;;
      2) _tt_menu_shell_adv ;;
      3) _tt_menu_history ;;
      4) _tt_menu_aliases ;;
      5) _tt_choose TT_LS_THEME "ls colors" default neon retro pastel mono dracula gruvbox tokyo \
           && { _tt_commit; clear; ls --color=auto -F "$HOME" | head -n 14; echo; _tt_pause; } ;;
      6) _tt_choose TT_EDITOR "Éditeur (pkg install NAME si manquant)" auto nano vim nvim micro emacs && _tt_commit ;;
      7) _tt_menu_terminal ;;
      8) _tt_menu_startup ;;
      9) _tt_choose TT_SUGGEST_COLOR "Couleur suggestion (0-255)" 8 240 244 248 33 45 70 'other…' \
           && { [[ $TT_SUGGEST_COLOR == <0-255> ]] && _tt_commit || TT_SUGGEST_COLOR=8; } ;;
      10) _tt_choose TT_FONT_SIZE "Taille police terminal" default small medium large && \
            { _tt_apply_terminal_font; } ;;
      11) _tt_choose TT_HEADER_SIZE "Taille en-tête" default small large && _tt_commit ;;
      12) _tt_toggle TT_AUTO_UPDATE; _tt_commit ;;
      13) _tt_toggle TT_SOUND; _tt_commit; _tt_apply_sound ;;
      14) _tt_toggle TT_CURSOR_BLINK; _tt_commit; _tt_apply_cursor_blink ;;
      15) _tt_toggle TT_CLEAR_BANNER; _tt_commit
          _tt_ask "Effacer maintenant pour tester ? [Y/n] "
          [[ $_tt_in == (n|N|no) ]] || clear ;;
      16) _tt_toggle TT_NOTIFY_LONG; _tt_commit ;;
      17) _tt_toggle TT_AUTOLS; _tt_commit ;;
      18) _tt_toggle TT_CONFIRM_RM; _tt_commit; _tt_install_rm_guard ;;
      19) _tt_ask "Message de bienvenue (vide = aucun) > "
          TT_WELCOME_MSG=$(_tt_clean "$_tt_in"); _tt_commit ;;
      20) _tt_choose TT_DIR_COLOR "Couleur dossier" blue cyan green magenta yellow white 33 45 51 201 && _tt_commit ;;
      21) _tt_toggle TT_SPELLCHECK; _tt_commit; _tt_apply_shell ;;
      22) _tt_toggle TT_SHOW_BATTERY; _tt_commit ;;
      23) _tt_toggle TT_SHOW_NETWORK; _tt_commit ;;
      24) _tt_toggle TT_PROFILE_AUTO; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_shell_adv() {
  _tt_toggle_menu "SHELL & COMPORTEMENT" - \
    "Auto-cd|TT_AUTOCD" "Auto-correction|TT_CORRECT" \
    "Complétion insensible casse|TT_CASEINS" "Pas de beep|TT_NOBEEP" \
    "Mode vi|TT_VI_MODE" "Ignore espaces historique|TT_HIST_IGNORE_SPACE" \
    "Timestamp historique|TT_TIMESTAMP" "Prompt transient|TT_PROMPT_TRANSIENT" \
    "Marqueurs alias packs|TT_ALIAS_MARKERS"
}

_tt_menu_history() {
  while true; do
    clear
    _tt_head "HISTORIQUE"
    _tt_item 1 "Taille" "$TT_HIST_SIZE"
    _tt_item 2 "Dédoublonnage" "$TT_HIST_DEDUP"
    _tt_item 3 "Partage entre sessions" "$TT_HIST_SHARE"
    _tt_item 4 "Ignorer espaces" "$TT_HIST_IGNORE_SPACE"
    _tt_item 5 "Timestamp" "$TT_TIMESTAMP"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_ask "Taille > "; [[ $_tt_in == <-> ]] && { TT_HIST_SIZE=$_tt_in; _tt_commit; } ;;
      2) _tt_toggle TT_HIST_DEDUP; _tt_commit ;;
      3) _tt_toggle TT_HIST_SHARE; _tt_commit ;;
      4) _tt_toggle TT_HIST_IGNORE_SPACE; _tt_commit ;;
      5) _tt_toggle TT_TIMESTAMP; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_alias_add() {
  local name=$1 command_text=$2
  [[ $name =~ '^[A-Za-z_][A-Za-z0-9_-]*$' && -n $command_text ]] || {
    print -u2 -- "Invalid alias name or empty command."
    return 1
  }
  mkdir -p "${TT_ALIASES:h}" || return 1
  _tt_alias_del_name "$name" || return 1
  print -r -- "alias ${name}=${(q)command_text}" >> "$TT_ALIASES" || return 1
  alias "$name=$command_text"
}

_tt_alias_del_name() {
  local name=$1 tmp
  [[ $name =~ '^[A-Za-z_][A-Za-z0-9_-]*$' ]] || return 1
  if [[ -f $TT_ALIASES ]]; then
    tmp="${TMPDIR:-/tmp}/terminal-theme-aliases.$$.tmp"
    grep -v "^alias ${name}=" "$TT_ALIASES" > "$tmp" || [[ $? -eq 1 ]] || {
      rm -f "$tmp"
      return 1
    }
    mv "$tmp" "$TT_ALIASES"
  fi
  unalias "$name" 2>/dev/null || true
}

_tt_alias_pack_specs() {
  case $1 in
    git) _tt_pack_specs=(gs 'git status' ga 'git add' gc 'git commit' gp 'git push' gl 'git log --oneline --graph --decorate') ;;
    nav) _tt_pack_specs=(up 'cd ..' up2 'cd ../..' croot 'cd /' cprev 'cd -') ;;
    safe) _tt_pack_specs=(please 'sudo' cpv 'cp -iv' mvv 'mv -iv' rmv 'rm -iv') ;;
    termux) _tt_pack_specs=(pkgup 'pkg update && pkg upgrade' pki 'pkg install' pks 'pkg search') ;;
    network) _tt_pack_specs=(myip 'curl -fsS https://api.ipify.org' ports 'ss -tuln' pingg 'ping -c 4 8.8.8.8') ;;
    system) _tt_pack_specs=(dfh 'df -h' mem 'free -h' sysinfo 'uname -a') ;;
    archive) _tt_pack_specs=(untar 'tar -xvf' targz 'tar -czvf' zipdir 'zip -r') ;;
    python) _tt_pack_specs=(py 'python3' venv 'python3 -m venv .venv' pipup 'python3 -m pip install --upgrade pip') ;;
    *) print -u2 -- "Unknown alias pack: $1"; return 1 ;;
  esac
}

_tt_alias_pack() {
  local i
  typeset -ga _tt_pack_specs
  _tt_alias_pack_specs "$1" || return 1
  for (( i=1; i<=$#_tt_pack_specs; i+=2 )); do
    _tt_alias_add "${_tt_pack_specs[i]}" "${_tt_pack_specs[i+1]}" || return 1
  done
  print -r -- "Alias pack '$1' added."
}

_tt_alias_pack_del() {
  local i
  typeset -ga _tt_pack_specs
  _tt_alias_pack_specs "$1" || return 1
  for (( i=1; i<=$#_tt_pack_specs; i+=2 )); do
    _tt_alias_del_name "${_tt_pack_specs[i]}" || return 1
  done
  print -r -- "Alias pack '$1' removed."
}

_tt_menu_aliases() {
  while true; do
    clear
    _tt_head "ALIASES & PACKS"
    _tt_item 1 "Ajouter un alias" ""
    _tt_item 2 "Supprimer un alias" ""
    _tt_item 3 "Lister les aliases" ""
    _tt_item 4 "Ajouter un pack" ""
    _tt_item 5 "Supprimer un pack" ""
    _tt_item 6 "Marqueurs de packs" "$TT_ALIAS_MARKERS"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_ask "Nom > "; local n=$_tt_in
         [[ -n $n ]] && { _tt_ask "Commande > "; _tt_alias_add "$n" "$_tt_in" && echo "✔"; sleep 1; } ;;
      2) _tt_ask "Nom > "; [[ -n $_tt_in ]] && { _tt_alias_del_name "$_tt_in" && echo "✔"; sleep 1; } ;;
      3) clear; echo -e "\e[1;36m── Aliases ──\e[0m"; [[ -f $TT_ALIASES ]] && cat "$TT_ALIASES" || echo "(vide)"; _tt_pause ;;
      4) _tt_ask "Pack (git/nav/safe/termux/network/system/archive/python) > "
         [[ -n $_tt_in ]] && { _tt_alias_pack "$_tt_in"; sleep 1; } ;;
      5) _tt_ask "Pack > "; [[ -n $_tt_in ]] && { _tt_alias_pack_del "$_tt_in"; sleep 1; } ;;
      6) _tt_toggle TT_ALIAS_MARKERS; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_startup() {
  _tt_ask "Commande au démarrage (vide = aucune) > "
  TT_STARTUP_CMD=$(_tt_clean "$_tt_in"); _tt_commit
  echo "✔ Commande: ${TT_STARTUP_CMD:-none}"; sleep 1
}

_tt_menu_terminal() {
  if [[ $TT_OS != termux ]]; then
    echo "Terminal colors, fonts, and extra keys require Termux's terminal API."
    _tt_pause
    return
  fi
  while true; do
    clear
    _tt_head "TERMINAL"
    _tt_item 1 "Couleurs (schemes)" "$TT_SCHEME"
    _tt_item 2 "Nerd Font" "$([[ -f $HOME/.termux/font.ttf || -f $HOME/.local/share/fonts/*.ttf ]] && echo installed || echo default)"
    _tt_item 3 "Curseur" "$(_tt_tprop_get terminal-cursor-style)"
    _tt_item 4 "Extra keys" ""
    _tt_item 5 "Comportement" ""
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_menu_schemes ;;
      2) _tt_menu_termfont ;;
      3) _tt_tprop_choice terminal-cursor-style "Curseur" block underline bar ;;
      4) _tt_menu_extrakeys ;;
      5) _tt_menu_termbehavior ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_schemes() {
  local i=1 s
  clear; _tt_head "TERMINAL COLORS"
  for s in $_tt_schemes; do
    printf ' \e[1;32m%2d)\e[0m %s\n' $i $s
    i=$(( i + 1 ))
  done
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_schemes )); then
    if _tt_scheme_apply "${_tt_schemes[$_tt_in]}"; then
      echo "✔ Applied: ${_tt_schemes[$_tt_in]}"
      sleep 1
    fi
  fi
}

_tt_tprop() {
  [[ $TT_OS == termux ]] || { print -u2 -- "Terminal properties are only available in Termux."; return 1; }
  local key=$1 value=$2 file="$HOME/.termux/termux.properties"
  local tmp="${TMPDIR:-/tmp}/terminal-theme-properties.$$.tmp"
  [[ $key =~ '^[A-Za-z0-9-]+$' && $value != *$'\n'* ]] || {
    print -u2 -- "Invalid terminal property."
    return 1
  }
  mkdir -p "$HOME/.termux" || return 1
  if [[ -f $file ]]; then
    awk -v key="$key" '$0 !~ "^[[:space:]]*" key "[[:space:]]*=" { print }' "$file" > "$tmp" || {
      rm -f "$tmp"
      return 1
    }
  else
    : > "$tmp" || return 1
  fi
  print -r -- "$key = $value" >> "$tmp" || { rm -f "$tmp"; return 1; }
  mv "$tmp" "$file" || { rm -f "$tmp"; return 1; }
  command -v termux-reload-settings >/dev/null 2>&1 || {
    print -u2 -- "Property saved, but termux-reload-settings is unavailable."
    return 1
  }
  termux-reload-settings || { print -u2 -- "Could not reload Termux settings."; return 1; }
}

_tt_tprop_get() {
  [[ $TT_OS == termux ]] || return 1
  local key=$1 file="$HOME/.termux/termux.properties"
  [[ -r $file ]] || return 0
  awk -F= -v key="$key" '
    {
      name=$1
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", name)
      if (name == key) {
        value=$2
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      }
    }
    END { print value }
  ' "$file"
}

_tt_tprop_choice() {
  local key=$1 title=$2 i
  shift 2
  local -a options=("$@")
  print -r -- "\n── $title ──"
  for (( i=1; i<=$#options; i++ )); do
    printf ' %2d) %s\n' $i "${options[i]}"
  done
  _tt_ask "Choice (0 = cancel) > "
  [[ $_tt_in == <-> ]] && (( $_tt_in >= 1 && $_tt_in <= $#options )) || return 1
  _tt_tprop "$key" "${options[$_tt_in]}"
}

_tt_menu_termfont() {
  local i=1 n
  clear; _tt_head "NERD FONTS"
  for n in $_tt_nerdfonts; do
    printf ' \e[1;32m%2d)\e[0m %s\n' $i $n
    i=$(( i + 1 ))
  done
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_nerdfonts )); then
    _tt_font_install ${_tt_nerdfonts[_tt_in]}
    _tt_pause
  fi
}

_tt_menu_extrakeys() {
  local i=1 k
  clear; _tt_head "EXTRA KEYS"
  for k in $_tt_xnames; do
    printf ' \e[1;32m%2d)\e[0m %s\n' $i $k
    i=$(( i + 1 ))
  done
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_xnames )); then
    k=${_tt_xnames[_tt_in]}
    _tt_tprop extra-keys "${_tt_xkeys[$k]}"
    echo "✔ extra-keys = $k"; sleep 1
  fi
}

_tt_menu_termbehavior() {
  _tt_tprop_choice back-key "Back key" back escape
  _tt_tprop_choice terminal-cursor-blink-rate "Blink rate" 0 300 500 700 1000
}

_tt_apply_terminal_font() {
  if [[ $TT_OS != termux ]]; then _tt_commit; return; fi
  local f=$HOME/.termux/termux.properties
  [[ -f $f ]] || : > "$f"
  case $TT_FONT_SIZE in
    small)  _tt_tprop font-size 12 ;;
    medium) _tt_tprop font-size 16 ;;
    large)  _tt_tprop font-size 20 ;;
    *)      sed -i '/^font-size/d' "$f" 2>/dev/null ;;
  esac
  termux-reload-settings 2>/dev/null || true
  _tt_commit
}
_tt_apply_sound() {
  _tt_tprop bell-character $([[ $TT_SOUND == on ]] && echo beep || echo ignore)
}
_tt_apply_cursor_blink() {
  _tt_tprop terminal-cursor-blink-rate $([[ $TT_CURSOR_BLINK == on ]] && echo 500 || echo 0)
}

_tt_install_rm_guard() {
  if [[ $TT_CONFIRM_RM == on ]]; then
    cat > "$TT_RMGUARD" <<'RMEOF'
rm() {
  if [[ "$1" == -rf* || "$1" == -fr* || "$1" == -r* || "$1" == -f* ]]; then
    print -n "⚠  Confirmer '$*' ? [y/N] "
    read -r reply
    [[ $reply == (y|Y|yes) ]] || { echo "Annulé."; return 1; }
  fi
  command rm "$@"
}
RMEOF
    grep -q 'terminal-theme.rmguard' "$HOME/.zshrc" 2>/dev/null || \
      echo '[[ -f ~/.terminal-theme.rmguard.zsh ]] && source ~/.terminal-theme.rmguard.zsh' >> "$HOME/.zshrc"
  else
    [[ -f $TT_RMGUARD ]] && rm -f "$TT_RMGUARD"
  fi
}

# ============================================================
#  THEMES MENU
# ============================================================
_tt_swatch() {
  local c out='' n=0
  for c in ${=_tt_grads[$TT_GRADIENT]:-$TT_GRADIENT}; do out+=$'\e[48;5;'${c}'m '; n=$(( n + 1 )); done
  out+=$'\e[0m'
  (( n < 10 )) && out+=${(l:$(( 10 - n )):)}
  REPLY=$out
}

_tt_menu_presets() {
  local i=1 p
  clear; _tt_head "THEMES"
  echo
  {
    for p in $_tt_presets; do
      if [[ $p == rand* ]]; then
        printf '  \e[1;32m%2d)\e[0m %-13s \e[2m%s\e[0m\n' $i $p "(random)"
      else
        _tt_preset $p; _tt_swatch
        printf '  \e[1;32m%2d)\e[0m %-13s %s \e[2m%s\e[0m\n' $i $p "$REPLY" "$TT_SHAPE/$TT_STYLE${_tt_pscheme:+ +$_tt_pscheme}"
      fi
      i=$(( i + 1 ))
    done
  } always {
    _tt_defaults; _tt_load_file "$TT_CONF"; _tt_set_gradient; _tt_build_prompt
  }
  echo -e "   \e[1;32m d)\e[0m Diaporama de tous les thèmes"
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  [[ $_tt_in == (d|D) ]] && { _tt_demo; return; }
  [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_presets )) || return
  _tt_preset ${_tt_presets[_tt_in]} || return
  _tt_commit; clear; _tt_banner_draw; print -P -- "$PROMPT"; echo
  if [[ -n $_tt_pscheme ]]; then
    _tt_ask "Appliquer aussi les couleurs \"$_tt_pscheme\" ? [y/N] "
    if [[ $_tt_in == (y|Y|yes) ]]; then
      _tt_scheme_apply "$_tt_pscheme" && echo "✔ Scheme applied."
      sleep 1
    fi
  else
    _tt_pause
  fi
}

# ============================================================
#  BANNER MENU
# ============================================================
_tt_menu_banner() {
  while true; do
    clear
    _tt_pv_banner
    _tt_head "BANNER"
    _tt_item 1  "Texte" "$TT_TEXT"
    _tt_item 2  "Police" "$TT_FONT"
    _tt_item 3  "Logo" "$TT_LOGO"
    _tt_item 4  "Position logo" "$TT_LOGO_POSITION"
    _tt_item 5  "Logo aléatoire" "$TT_RANDOM_LOGO"
    _tt_item 6  "Tagline" "${TT_TAGLINE:-none}"
    _tt_item 7  "Info" "$TT_INFO"
    _tt_item 8  "Gradient" "${TT_GRADIENT[1,14]}"
    _tt_item 9  "Forme / cadre" "$TT_SHAPE"
    _tt_item 10 "Alignement" "$TT_ALIGN"
    _tt_item 11 "Effets & marges" ""
    _tt_item 12 "Animation" "$TT_ANIM"
    _tt_item 13 "Au démarrage" "$TT_BANNER_ON_START"
    _tt_item 14 "Couleurs & cadre" ""
    _tt_item 15 "Motif décoratif" "$TT_MOTIF"
    _tt_item 16 "Scanline CRT" "$TT_BANNER_SCANLINE"
    _tt_item 17 "Largeur du cadre (contenu/terminal)" "$TT_FRAME_WIDTH"
    _tt_item p  "Preview dans menus" "$TT_MENU_PREVIEW"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_ask "Nouveau texte (vide = aucun) > "
         TT_TEXT=$(_tt_clean "$_tt_in"); _tt_commit ;;
      2) _tt_menu_font ;;
      3) _tt_menu_logo ;;
      4) _tt_choose TT_LOGO_POSITION "Position logo" above below && _tt_commit ;;
      5) _tt_toggle TT_RANDOM_LOGO; _tt_commit ;;
      6) _tt_menu_tagline ;;
      7) _tt_menu_info ;;
      8) _tt_menu_gradients ;;
      9) _tt_menu_shape ;;
      10) _tt_choose TT_ALIGN "Alignement" left center right && _tt_commit ;;
      11) _tt_menu_effects ;;
      12) _tt_menu_anim ;;
      13) _tt_toggle TT_BANNER_ON_START; _tt_commit ;;
      14) _tt_menu_bcolors ;;
      15) _tt_choose TT_MOTIF "Motif décoratif" $_tt_motifs && _tt_commit ;;
      16) _tt_toggle TT_BANNER_SCANLINE; _tt_commit ;;
      17) _tt_choose TT_FRAME_WIDTH "Largeur du cadre" content terminal && _tt_commit ;;
      p) _tt_toggle TT_MENU_PREVIEW; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_tagline() {
  local nq=0
  [[ -r $TT_QUOTES ]] && nq=$(grep -c . "$TT_QUOTES")
  clear; _tt_head "TAGLINE"
  _tt_item 1 "Saisir une tagline" "${TT_TAGLINE:-none}"
  _tt_item 2 "Citation aléatoire" ""
  _tt_item 3 "Aucune" ""
  _tt_item 4 "Ajouter une citation" "$nq"
  echo -e "  \e[1;31m 0)\e[0m Retour"
  _tt_ask
  case $_tt_in in
    1) _tt_ask "Tagline > "; TT_TAGLINE=$(_tt_clean "$_tt_in"); _tt_commit ;;
    2) TT_TAGLINE=@random; _tt_commit ;;
    3) TT_TAGLINE=''; _tt_commit ;;
    4) _tt_ask "Citation > "
       [[ -n $_tt_in ]] && { print -r -- "$(_tt_clean "$_tt_in")" >> "$TT_QUOTES"; TT_TAGLINE=@random; _tt_commit; echo "✔ Ajoutée (mode aléatoire activé)."; sleep 1; } ;;
  esac
}

_tt_menu_logo() {
  _tt_choose TT_LOGO "Logo" $_tt_logo_names || return
  if [[ $TT_LOGO == file ]]; then
    _tt_ask "Chemin du fichier texte (ASCII art) > "
    if [[ -r $_tt_in ]]; then TT_ART_FILE=$_tt_in
    else echo "Unreadable file."; TT_LOGO=none; sleep 1; fi
  fi
  _tt_commit
}

_tt_menu_info() {
  local -a all=(greet user date time uptime ram disk arch battery) cur new
  local -A lab=(greet "Salutation" user "user@machine" date "Date" time "Heure" uptime "Uptime" ram "Mémoire" disk "Stockage" arch "Architecture" battery "Batterie")
  local i it x
  while true; do
    clear
    _tt_pv_banner
    _tt_head "INFO LINE"
    _tt_item 1 "Afficher la ligne" "$TT_INFO"
    for (( i=1; i<=$#all; i++ )); do
      it=${all[i]}
      _tt_item $(( i + 1 )) "${lab[$it]}" "$([[ " $TT_INFO_ITEMS " == *" $it "* ]] && echo on || echo off)"
    done
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    [[ $_tt_in == (0|q|"") ]] && break
    if [[ $_tt_in == 1 ]]; then _tt_toggle TT_INFO
    elif [[ $_tt_in == <-> ]] && (( $_tt_in >= 2 && $_tt_in <= $#all + 1 )); then
      it=${all[_tt_in - 1]}
      cur=(${=TT_INFO_ITEMS}); new=()
      if (( ${cur[(Ie)$it]} )); then cur=(${cur:#$it}); else cur+=($it); fi
      for x in $all; do (( ${cur[(Ie)$x]} )) && new+=($x); done
      TT_INFO_ITEMS="${new[*]}"
      (( $#new )) && TT_INFO=on
    else continue
    fi
    _tt_commit
  done
}

_tt_menu_effects() {
  while true; do
    clear
    _tt_pv_banner
    _tt_head "EFFETS & MARGES"
    _tt_item 1  "Casse du texte" "$TT_CASE"
    _tt_item 2  "Filtre (toilet)" "$TT_FILTER"
    _tt_item 3  "Espacement lettres" "$TT_SPACING"
    _tt_item 4  "Direction gradient" "$TT_GRAD_DIR"
    _tt_item 5  "Inverser gradient" "$TT_GRAD_REV"
    _tt_item 6  "Caractère de ligne" "$TT_LINECHAR"
    _tt_item 7  "Marge haute" "$TT_MARGIN_TOP"
    _tt_item 8  "Marge basse" "$TT_MARGIN_BOTTOM"
    _tt_item 9  "Padding interne cadre" "$TT_PAD"
    _tt_item 10 "Hauteur interne cadre" "$TT_VPAD"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_choose TT_CASE "Casse" normal upper lower && _tt_commit ;;
      2) _tt_choose TT_FILTER "Filtre" none border flip flop 180 && _tt_commit ;;
      3) _tt_choose TT_SPACING "Espacement" default smush kern wide overlap && _tt_commit ;;
      4) _tt_choose TT_GRAD_DIR "Direction gradient" vertical horizontal diagonal && _tt_commit ;;
      5) _tt_toggle TT_GRAD_REV; _tt_commit ;;
      6) _tt_choose TT_LINECHAR "Caractère ligne (forme \"lines\")" ━ ─ ═ ▄ ▀ ░ ▒ ≈ ~ · ✦ ◆ '=' '-' '*' 'other…' \
           && { TT_LINECHAR=${TT_LINECHAR[1]}; _tt_commit; } ;;
      7) _tt_choose TT_MARGIN_TOP "Marge haute (lignes vides)" 0 1 2 3 4 5 && _tt_commit ;;
      8) _tt_choose TT_MARGIN_BOTTOM "Marge basse (lignes vides)" 0 1 2 3 4 5 && _tt_commit ;;
      9) _tt_choose TT_PAD "Espaces gauche/droite dans cadre" 0 1 2 3 4 && _tt_commit ;;
      10) _tt_choose TT_VPAD "Lignes vides haut/bas dans cadre" 0 1 2 3 && _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_fixcolor() {
  local v=${(P)1}
  [[ -n $3 && $v == $3 ]] && return 0
  _tt_color_ok "$v" && return 0
  typeset -g "$1=$2"; return 1
}

_tt_menu_bcolors() {
  while true; do
    clear
    _tt_pv_banner
    _tt_head "COULEURS & CADRE"
    _tt_item 1 "Couleur cadre" "$TT_FRAME_COLOR"
    _tt_item 2 "Couleur tagline" "$TT_TAG_COLOR"
    _tt_item 3 "Couleur info" "$TT_INFO_COLOR"
    echo -e "  \e[2mgradient / auto = couleurs du gradient ; sinon nom ou 0-255\e[0m"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_choose TT_FRAME_COLOR "Couleur cadre" gradient white red green yellow blue magenta cyan 244 208 51 201 'other…' \
           && { _tt_fixcolor TT_FRAME_COLOR gradient gradient; _tt_commit; } ;;
      2) _tt_choose TT_TAG_COLOR "Couleur tagline" auto white red green yellow blue magenta cyan 244 208 51 201 'other…' \
           && { _tt_fixcolor TT_TAG_COLOR auto auto; _tt_commit; } ;;
      3) _tt_choose TT_INFO_COLOR "Couleur info" 244 240 248 white cyan green yellow 208 'other…' \
           && { _tt_fixcolor TT_INFO_COLOR 244; _tt_commit; } ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_anim() {
  _tt_choose TT_ANIM "Animation de démarrage" $_tt_anims || return
  _tt_commit
  [[ $TT_ANIM == off ]] && return
  clear; _tt_play_banner; _tt_pause
}

_tt_menu_shape() {
  local s i=1 old=$TT_SHAPE
  clear; _tt_head "BANNER SHAPE"
  echo
  for s in $_tt_shapes; do
    _tt_shape_set $s
    printf ' \e[1;32m%2d)\e[0m %-10s ' $i $s
    if (( _s_framed )); then
      if (( _s_topbot )); then
        printf '%s%s%s%s%s%s%s\n' "$_s_tl" "$_s_h" "$_s_h" "$_s_h" "$_s_h" "$_s_h" "$_s_tr"
        printf '            %s ABC %s\n' "$_s_v" "$_s_vr"
        printf '            %s%s%s%s%s%s%s\n' "$_s_bl" "$_s_hb" "$_s_hb" "$_s_hb" "$_s_hb" "$_s_hb" "$_s_br"
      else
        printf '%s ABC %s\n' "$_s_v" "$_s_vr"
      fi
    elif [[ $s == lines ]]; then
      printf '%s\n            ABC\n            %s\n' "${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}" "${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}${TT_LINECHAR}"
    else
      echo "ABC"
    fi
    i=$(( i + 1 ))
  done
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_shapes )); then
    TT_SHAPE=${_tt_shapes[_tt_in]}; _tt_commit
  else
    TT_SHAPE=$old
  fi
}

_tt_menu_gradients() {
  local i=1 n c out
  clear; _tt_head "GRADIENT"
  echo
  for n in $_tt_gnames; do
    out=''
    for c in ${=_tt_grads[$n]}; do out+=$'\e[48;5;'${c}'m  '; done
    printf ' \e[1;32m%2d)\e[0m %-11s %s\e[0m\n' $i $n "$out"
    i=$(( i + 1 ))
  done
  printf ' \e[1;32m%2d)\e[0m custom (codes 0-255)\n' $i
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#_tt_gnames )); then
    TT_GRADIENT=${_tt_gnames[_tt_in]}
  elif [[ $_tt_in == $i ]]; then
    _tt_ask "Codes (ex: 196 46 21 129) > "
    _tt_grad_custom "$_tt_in" || { echo "Invalid gradient."; sleep 1; return; }
  else
    return
  fi
  _tt_commit
}

_tt_grad_custom() {
  local re='^[0-9]+( [0-9]+)+$'
  [[ $1 =~ $re ]] || return 1
  TT_GRADIENT=$1; return 0
}

# ============================================================
#  PROMPT MENU
# ============================================================
_tt_menu_prompt() {
  while true; do
    clear
    _tt_pv_prompt
    _tt_head "PROMPT"
    _tt_item 1 "Nom d'utilisateur" "$TT_USER"
    _tt_item 2 "Nom d'hôte" "$TT_HOST"
    _tt_item 3 "Style" "$TT_STYLE"
    _tt_item 4 "Symbole" "$TT_SYMBOL"
    _tt_item 5 "Couleurs" ""
    _tt_item 6 "Affichage chemin" "$TT_PATH_MODE"
    _tt_item 7 "Heure (position)" "$TT_SHOW_TIME"
    _tt_item 8 "Format heure" "$TT_TIME_FMT"
    _tt_item 9 "Éléments (git, durée…)" ""
    _tt_item 10 "Préfixe/Suffixe/Séparateur" ""
    _tt_item 11 "Numéro de commande" "$TT_CMD_NUM"
    _tt_item 12 "Code de sortie" "$TT_EXIT_CODE"
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_ask "Nom d'utilisateur > ";  [[ -n $_tt_in ]] && { TT_USER=$(_tt_clean "$_tt_in"); _tt_commit; } ;;
      2) _tt_ask "Nom d'hôte > "; [[ -n $_tt_in ]] && { TT_HOST=$(_tt_clean "$_tt_in"); _tt_commit; } ;;
      3) _tt_menu_style ;;
      4) _tt_choose TT_SYMBOL "Symbole" '❯❯❯' '❯' '➜' 'λ' '$' '#' '»' '▶' '⚡' '☠' '>>>' '✦' '➤' '▸' '⟩' '≫' '➔' '☯' '∴' '♥' '~>' '⌁' 'other…' && _tt_commit ;;
      5) _tt_menu_colors ;;
      6) _tt_choose TT_PATH_MODE "Chemin (full=~/a/b/c  last=c  two=b/c  trunc=~/…/b/c)" full last two trunc && _tt_commit ;;
      7) _tt_choose TT_SHOW_TIME "Heure" off left right && _tt_commit ;;
      8) _tt_choose TT_TIME_FMT "Format (strftime)" '%H:%M' '%H:%M:%S' '%I:%M %p' '%d/%m %H:%M' 'other…' && _tt_commit ;;
      9) _tt_toggle_menu "ÉLÉMENTS DU PROMPT" _tt_pv_prompt \
           "Crochets [ ]|TT_BRACKETS" "Branche git|TT_SHOW_GIT" "Git modifié *|TT_GIT_DIRTY" \
           "Marque erreur ✘|TT_SHOW_STATUS" "… avec code|TT_STATUS_CODE" "Préfixe root #|TT_ROOT_PREFIX" \
           "Durée commande|TT_SHOW_DURATION" "Env venv|TT_SHOW_VENV" "Jobs arrière-plan|TT_SHOW_JOBS" \
           "Texte gras|TT_BOLD" "Ligne vide avant|TT_NEWLINE" ;;
      10) _tt_menu_prompt_sep ;;
      11) _tt_toggle TT_CMD_NUM; _tt_commit ;;
      12) _tt_toggle TT_EXIT_CODE; _tt_commit ;;
      0|"") break ;;
    esac
  done
}

_tt_menu_prompt_sep() {
  clear; _tt_head "PRÉFIXE / SUFFIXE / SÉPARATEUR"
  _tt_item 1 "Préfixe" "${TT_PROMPT_PREFIX:-none}"
  _tt_item 2 "Suffixe" "${TT_PROMPT_SUFFIX:-none}"
  _tt_item 3 "Séparateur" "${TT_PROMPT_SEPARATOR:-none}"
  echo -e "  \e[1;31m 0)\e[0m Retour"
  _tt_ask
  case $_tt_in in
    1) _tt_ask "Préfixe (vide = aucun) > "; TT_PROMPT_PREFIX=$(_tt_clean "$_tt_in"); _tt_commit ;;
    2) _tt_ask "Suffixe (vide = aucun) > "; TT_PROMPT_SUFFIX=$(_tt_clean "$_tt_in"); _tt_commit ;;
    3) _tt_ask "Séparateur (vide = aucun) > "; TT_PROMPT_SEPARATOR=$(_tt_clean "$_tt_in"); _tt_commit ;;
  esac
}

_tt_menu_style() {
  local s i=1 old=$TT_STYLE nl=$'\n'
  clear; _tt_head "PROMPT STYLE"
  echo
  for s in $_tt_styles; do
    TT_STYLE=$s; _tt_build_prompt
    printf ' \e[1;32m%2d)\e[0m %s\n' $i $s
    print -P -- "    ${PROMPT//$nl/$nl    }"
    echo
    i=$(( i + 1 ))
  done
  echo -e "  \e[2mpowerline : nécessite une Nerd Font (Terminal → Font)\e[0m"
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  if [[ $_tt_in == <-> ]] && (( $_tt_in >= 1 && $_tt_in <= $#_tt_styles )); then
    TT_STYLE=${_tt_styles[_tt_in]}
  else
    TT_STYLE=$old
  fi
  _tt_commit
}

_tt_menu_colors() {
  local var
  clear; _tt_head "PROMPT COLORS"
  _tt_item 1 "Cadre" "$TT_C_FRAME"
  _tt_item 2 "Utilisateur" "$TT_C_USER"
  _tt_item 3 "Hôte" "$TT_C_HOST"
  _tt_item 4 "Dossier" "$TT_C_PATH"
  _tt_item 5 "Symbole" "$TT_C_SYMBOL"
  _tt_item 6 "Git" "$TT_C_GIT"
  _tt_item 7 "Erreur ✘" "$TT_C_ERR"
  echo -e "  \e[1;31m 0)\e[0m Annuler"
  _tt_ask
  case $_tt_in in
    1) var=TT_C_FRAME ;; 2) var=TT_C_USER ;; 3) var=TT_C_HOST ;; 4) var=TT_C_PATH ;;
    5) var=TT_C_SYMBOL ;; 6) var=TT_C_GIT ;; 7) var=TT_C_ERR ;; *) return ;;
  esac
  echo; _tt_palette
  _tt_ask "Couleur > "
  if _tt_color_ok "$_tt_in"; then
    typeset -g "$var=$_tt_in"; _tt_commit
  else
    echo "Invalid color."; sleep 1
  fi
}

# ============================================================
#  PROFILES MENU
# ============================================================
_tt_profile_path() {
  local name=$1
  [[ $name =~ '^[A-Za-z0-9_-]+$' ]] || {
    print -u2 -- "Invalid profile name. Use letters, numbers, hyphens, or underscores."
    return 1
  }
  REPLY="$TT_PROFILES/$name.conf"
}

_tt_profile_save() {
  _tt_profile_path "$1" || return 1
  mkdir -p "$TT_PROFILES" || return 1
  _tt_save_to "$REPLY" || return 1
  print -r -- "Profile saved: $1"
}

_tt_profile_list() {
  local file
  for file in "$TT_PROFILES"/*.conf(N); do
    print -r -- "${file:t:r}"
  done
}

_tt_profile_load() {
  _tt_profile_path "$1" || return 1
  [[ -r $REPLY ]] || { print -u2 -- "Profile not found: $1"; return 1; }
  _tt_defaults
  _tt_load_file "$REPLY" || return 1
  _tt_commit
  print -r -- "Profile loaded: $1"
}

_tt_profile_del() {
  _tt_profile_path "$1" || return 1
  [[ -f $REPLY ]] || { print -u2 -- "Profile not found: $1"; return 1; }
  rm -f -- "$REPLY"
  print -r -- "Profile deleted: $1"
}

_tt_profile_auto_load() {
  [[ $TT_PROFILE_AUTO == on ]] || return 0
  local dir=$PWD
  while [[ -n $dir ]]; do
    if [[ -r $dir/.terminal-theme.conf ]]; then
      _tt_load_file "$dir/.terminal-theme.conf" || return 1
      _tt_set_gradient
      _tt_build_prompt
      _tt_apply_shell
      return 0
    fi
    [[ $dir == / ]] && break
    dir=${dir:h}
  done
}

_tt_export() {
  _tt_ask "Fichier d'export > "
  [[ -n $_tt_in ]] || return 1
  cp "$TT_CONF" "$_tt_in" || { print -u2 -- "Could not export configuration."; return 1; }
  print -r -- "Configuration exported to $_tt_in"
}

_tt_import() {
  [[ -r $1 ]] || { print -u2 -- "Configuration file is not readable: $1"; return 1; }
  _tt_load_file "$1" || { print -u2 -- "Could not read configuration: $1"; return 1; }
  _tt_commit
  print -r -- "Configuration imported."
}

_tt_menu_profiles() {
  local i p
  while true; do
    clear
    _tt_head "PROFILES"
    _tt_item 1 "Sauvegarder le profil actuel" ""
    _tt_item 2 "Charger un profil" ""
    _tt_item 3 "Supprimer un profil" ""
    _tt_item 4 "Lister les profils" ""
    _tt_item 5 "Exporter la config" ""
    _tt_item 6 "Importer une config" ""
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) _tt_ask "Nom > "; [[ -n $_tt_in ]] && _tt_profile_save "$_tt_in"; sleep 1 ;;
      2) clear; echo -e "\e[1;36m── Profils ──\e[0m"
         i=1; local -a pl=(${(f)"$(_tt_profile_list)"})
         for p in $pl; do printf ' %2d) %s\n' $i $p; i=$(( i + 1 )); done
         [[ $#pl == 0 ]] && echo "(vide)"
         _tt_ask; [[ $_tt_in == <-> ]] && (( _tt_in >= 1 && _tt_in <= $#pl )) && _tt_profile_load ${pl[_tt_in]}
         sleep 1 ;;
      3) _tt_ask "Nom > "; [[ -n $_tt_in ]] && _tt_profile_del "$_tt_in"; sleep 1 ;;
      4) clear; _tt_profile_list | head -50; _tt_pause ;;
      5) _tt_export; _tt_pause ;;
      6) _tt_ask "Fichier > "; [[ -n $_tt_in ]] && _tt_import "$_tt_in"; _tt_pause ;;
      0|"") break ;;
    esac
  done
}

# ============================================================
#  TOOLS MENU
# ============================================================
_tt_menu_tools() {
  while true; do
    clear
    _tt_head "OUTILS"
    _tt_item 1 "Diagnostic (doctor)" ""
    _tt_item 2 "Mettre à jour les plugins" ""
    _tt_item 3 "Mettre à jour Terminal Theme" ""
    _tt_item 4 "Restaurer ancien .zshrc" ""
    _tt_item 5 "Voir la config (TT_*)" ""
    echo -e "  \e[1;31m 0)\e[0m Retour"
    _tt_ask
    case $_tt_in in
      1) clear; _tt_doctor; _tt_pause ;;
      2) clear; _tt_update; _tt_pause ;;
      3) _tt_self_update; _tt_pause ;;
      4) _tt_uninstall; _tt_pause ;;
      5) clear; _tt_show; _tt_pause ;;
      0|"") break ;;
    esac
  done
}

# ============================================================
#  BOOT
# ============================================================
_tt_profile_auto_load
if [[ $TT_BANNER_ON_START == on && -z $TT_SUPPRESS_BANNER ]]; then
  banner
fi
if [[ -n $TT_WELCOME_MSG ]]; then
  print -P -- "%F{cyan}${TT_WELCOME_MSG}%f"
fi

alias theme='_tt_menu_main'

# ============================================================
#  END OF ZSHRC
# ============================================================
ZSHRC_EOF

# ---------- install command wrapper ----------
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/theme" <<'WRAP'
#!/usr/bin/env bash
exec zsh -i -c '_tt_menu_main'
WRAP
chmod +x "$HOME/.local/bin/theme"

# Save installed copy for self-update
cp "$0" "$HOME/.terminal-theme.installed.sh" 2>/dev/null || true
cp "$0" "$HOME/.termux-theme.installed.sh" 2>/dev/null || true

# Default shell → zsh
if [ "$UPDATE_MODE" = 0 ]; then
    if command -v chsh >/dev/null 2>&1; then
        zsh_path=$(command -v zsh)
        chsh -s "$zsh_path" 2>/dev/null || echo "⚠ Could not change shell automatically. Run: chsh -s $zsh_path"
    fi
fi

echo "[4/5] Done."
echo "[5/5] ✔ Terminal Theme v11.0 installed."
echo
echo "→ Restart Termux/terminal or run: exec zsh"
echo "→ Then type: theme"

