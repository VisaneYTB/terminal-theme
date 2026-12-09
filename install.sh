#!/usr/bin/env bash
# Terminal Theme — Termux and Linux installer.
# Install: bash install.sh | Update: bash install.sh --update
set -Eeuo pipefail

VERSION=12.1
REPO=VisaneYTB/terminal-theme
UPDATE_MODE=0
[[ ${1:-} == --update ]] && UPDATE_MODE=1

if [[ -n ${TERMUX_VERSION:-} || -d /data/data/com.termux ]]; then
  OS=termux; PKG=pkg
elif command -v apt-get >/dev/null 2>&1; then OS=linux; PKG=apt
elif command -v dnf >/dev/null 2>&1; then OS=linux; PKG=dnf
elif command -v pacman >/dev/null 2>&1; then OS=linux; PKG=pacman
elif command -v zypper >/dev/null 2>&1; then OS=linux; PKG=zypper
else OS=linux; PKG=unknown
fi

install_packages() {
  local -a privilege=()
  if [[ $PKG != pkg && $(id -u) -ne 0 ]]; then
    if command -v sudo >/dev/null 2>&1; then privilege=(sudo)
    else echo 'Package installation needs root or sudo; install zsh, git and curl manually.' >&2; return 1
    fi
  fi
  case $PKG in
    pkg) pkg update -y; pkg install -y zsh git curl figlet || return 1 ;;
    apt) "${privilege[@]}" apt-get update && "${privilege[@]}" apt-get install -y zsh git curl figlet || return 1 ;;
    dnf) "${privilege[@]}" dnf install -y zsh git curl figlet || return 1 ;;
    pacman) "${privilege[@]}" pacman -Sy --needed --noconfirm zsh git curl figlet || return 1 ;;
    zypper) "${privilege[@]}" zypper --non-interactive install -y zsh git curl figlet || return 1 ;;
    *) echo 'Unsupported package manager; install zsh, git and curl manually.' >&2; return 1 ;;
  esac
}

if (( ! UPDATE_MODE )); then
  echo "Installing Terminal Theme on $OS ($PKG)..."
  install_packages
else
  echo 'Updating Terminal Theme (package installation skipped)...'
fi
command -v zsh >/dev/null 2>&1 || { echo 'zsh is required but was not found.' >&2; exit 1; }

# Optional Zsh plugins; the theme works without them.
PLUGIN_DIR="$HOME/.terminal-theme/plugins"
mkdir -p "$PLUGIN_DIR"
clone_plugin() {
  local repo=$1 dir=$2
  if [[ -d $dir/.git ]]; then git -C "$dir" pull --ff-only -q || true
  elif command -v git >/dev/null 2>&1; then git clone --depth 1 "https://github.com/$repo" "$dir" >/dev/null 2>&1 || true
  fi
}
clone_plugin zsh-users/zsh-autosuggestions "$PLUGIN_DIR/zsh-autosuggestions"
clone_plugin zsh-users/zsh-syntax-highlighting "$PLUGIN_DIR/zsh-syntax-highlighting"

if [[ -f $HOME/.zshrc ]] && ! grep -q 'terminal-theme: managed config' "$HOME/.zshrc"; then
  cp -p "$HOME/.zshrc" "$HOME/.zshrc.backup.$(date +%Y%m%d%H%M%S)"
  echo 'Saved the previous ~/.zshrc to a timestamped backup.'
fi

cat > "$HOME/.zshrc" <<'ZSHRC'
# terminal-theme: managed config — settings are stored in ~/.terminal-theme.conf
export PATH="$HOME/.local/bin:$PATH"
TT_CONF="$HOME/.terminal-theme.conf"
TT_ALIASES="$HOME/.terminal-theme.aliases"
TT_INSTALLED="$HOME/.terminal-theme.installed.sh"
TT_REPO="VisaneYTB/terminal-theme"
TT_VERSION="12.1"

# Existing visual defaults/theme are intentionally preserved.
TT_TEXT=H4CK3R
TT_STYLE=box
TT_COLOR=green
TT_BANNER=on
TT_GIT=on
TT_HIST_SIZE=5000
TT_AUTOSUGGEST=on
TT_SYNTAX=on
[[ -r $TT_CONF ]] && source "$TT_CONF"

TT_PLUGIN_DIR="$HOME/.terminal-theme/plugins"
if [[ $TT_AUTOSUGGEST == on && -r $TT_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source "$TT_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
if [[ $TT_SYNTAX == on && -r $TT_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source "$TT_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
[[ -r $TT_ALIASES ]] && source "$TT_ALIASES"

HISTSIZE=$TT_HIST_SIZE
SAVEHIST=$TT_HIST_SIZE
HISTFILE="$HOME/.zsh_history"
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt PROMPT_SUBST

_tt_save() {
  umask 077
  {
    printf 'TT_TEXT=%q\n' "$TT_TEXT"
    printf 'TT_STYLE=%q\n' "$TT_STYLE"
    printf 'TT_COLOR=%q\n' "$TT_COLOR"
    printf 'TT_BANNER=%q\n' "$TT_BANNER"
    printf 'TT_GIT=%q\n' "$TT_GIT"
    printf 'TT_HIST_SIZE=%q\n' "$TT_HIST_SIZE"
    printf 'TT_AUTOSUGGEST=%q\n' "$TT_AUTOSUGGEST"
    printf 'TT_SYNTAX=%q\n' "$TT_SYNTAX"
  } > "$TT_CONF"
}

_tt_safe_prompt_text() { REPLY=${1//\%/%%}; }
_tt_git_branch() {
  [[ $TT_GIT == on ]] || return 0
  command -v git >/dev/null 2>&1 || return 0
  local branch
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || return 0
  print -r -- " %F{yellow}(${branch})%f"
}
_tt_build_prompt() {
  local user host
  _tt_safe_prompt_text "$USER"; user=$REPLY
  _tt_safe_prompt_text "${HOST%%.*}"; host=$REPLY
  local info="%F{$TT_COLOR}${user}@${host}%f:%F{blue}%~%f\$(_tt_git_branch)"
  case $TT_STYLE in
    minimal) PROMPT="${info} %(?.%F{green}❯.%F{red}❯)%f " ;;
    kali) PROMPT="%F{red}┌──(%f${info}%F{red})%f\n%F{red}└─%f❯ " ;;
    arrow) PROMPT="${info} %F{$TT_COLOR}➜%f " ;;
    classic) PROMPT="${info} %F{$TT_COLOR}\$%f " ;;
    *) PROMPT="%F{$TT_COLOR}┌─[%f${info}%F{$TT_COLOR}]%f\n%F{$TT_COLOR}└─❯%f " ;;
  esac
  RPROMPT=''
}
_tt_banner() {
  [[ $TT_BANNER == on ]] || return 0
  if command -v figlet >/dev/null 2>&1; then
    figlet -w "${COLUMNS:-80}" -- "$TT_TEXT" 2>/dev/null || print -r -- "$TT_TEXT"
  else
    print -r -- "== $TT_TEXT =="
  fi
}
_tt_preview_prompt() {
  _tt_build_prompt
  print -P -- '\nPreview (example):'
  print -P -- "$PROMPT"
}
_tt_preview_banner() {
  print -P -- '\nBanner preview:'
  _tt_banner
}
_tt_apply() {
  HISTSIZE=$TT_HIST_SIZE
  SAVEHIST=$TT_HIST_SIZE
  _tt_build_prompt
  _tt_save
}
_tt_read() { print -n -- "${1:-Choice > }"; read -r REPLY || REPLY=0; }
_tt_pause() { print -n 'Press Enter to continue...'; read -r _ || true; }
_tt_title() { print -P -- "\n%F{cyan}=== $1 ===%f"; }

_tt_alias_valid() { [[ $1 =~ '^[A-Za-z_][A-Za-z0-9_]*$' ]]; }
_tt_alias_add() {
  local name=$1 value=$2
  if ! _tt_alias_valid "$name" || [[ -z $value ]]; then
    print -u2 'Invalid alias name or empty command.'
    return 1
  fi
  mkdir -p "${TT_ALIASES:h}" || return 1
  _tt_alias_remove_file_entry "$name" || return 1
  printf 'alias %s=%q\n' "$name" "$value" >> "$TT_ALIASES" || return 1
  alias "$name=$value"
  print "Alias '$name' saved."
}
_tt_alias_remove_file_entry() {
  local name=$1 tmp="${TMPDIR:-/tmp}/terminal-theme-aliases.$$.tmp"
  [[ -f $TT_ALIASES ]] || return 0
  grep -v -E "^alias ${name}=" "$TT_ALIASES" > "$tmp" || [[ $? == 1 ]] || { rm -f "$tmp"; return 1; }
  mv "$tmp" "$TT_ALIASES"
}
_tt_alias_delete() {
  local name=$1
  _tt_alias_valid "$name" || { print -u2 'Invalid alias name.'; return 1; }
  _tt_alias_remove_file_entry "$name" || return 1
  unalias "$name" 2>/dev/null || true
  print "Alias '$name' removed."
}
_tt_menu_aliases() {
  while true; do
    clear
    _tt_title 'ALIASES'
    print '1) Add or replace an alias'
    print '2) Remove an alias'
    print '3) List saved aliases'
    print '0) Back'
    _tt_read
    case $REPLY in
      1)
        _tt_read 'Alias name (letters, numbers, underscore) > '; local name=$REPLY
        _tt_read 'Command to run > '; local value=$REPLY
        _tt_alias_add "$name" "$value" || true
        _tt_pause ;;
      2)
        _tt_read 'Alias name to remove > '
        _tt_alias_delete "$REPLY" || true
        _tt_pause ;;
      3)
        if [[ -s $TT_ALIASES ]]; then cat "$TT_ALIASES"; else print 'No custom aliases saved.'; fi
        _tt_pause ;;
      0|'') break ;;
    esac
  done
}

_tt_menu_update() {
  while true; do
    clear
    _tt_title 'UPDATE'
    print '1) Update installed Zsh plugins'
    print '2) Check/install Terminal Theme update'
    print '0) Back'
    _tt_read
    case $REPLY in
      1)
        for d in "$TT_PLUGIN_DIR"/*(N/); do
          [[ -d $d/.git ]] && { print -- "Updating ${d:t}..."; git -C "$d" pull --ff-only || true; }
        done
        _tt_pause ;;
      2)
        local tmp="${TMPDIR:-/tmp}/terminal-theme-update.$$.sh"
        mkdir -p "${TMPDIR:-/tmp}"
        if curl -fsSL --max-time 25 "https://raw.githubusercontent.com/$TT_REPO/main/install.sh" -o "$tmp" &&
           head -n 1 "$tmp" | grep -q '^#!' && grep -q 'terminal-theme: managed config' "$tmp"; then
          if [[ -r $TT_INSTALLED ]] && cmp -s "$tmp" "$TT_INSTALLED"; then
            print 'Terminal Theme is already up to date.'
          else
            _tt_read 'Install the downloaded update? [y/N] '
            if [[ $REPLY == (y|Y|yes) ]]; then
              bash "$tmp" --update && print 'Update installed; restart Zsh to apply it.'
            else print 'Update cancelled.'; fi
          fi
        else print -u2 'Could not download or validate the update.'; fi
        rm -f "$tmp"
        _tt_pause ;;
      0|'') break ;;
    esac
  done
}

_tt_menu_prompt() {
  while true; do
    clear
    _tt_title 'PROMPT CUSTOMIZATION'
    print "1) Style: $TT_STYLE"
    print "2) Color: $TT_COLOR"
    print "3) Git branch: $TT_GIT"
    print '4) Preview current prompt'
    print '0) Back'
    _tt_read
    case $REPLY in
      1)
        _tt_title 'PROMPT STYLE'
        print '1) box  2) minimal  3) kali  4) arrow  5) classic'
        _tt_read
        case $REPLY in 1) TT_STYLE=box ;; 2) TT_STYLE=minimal ;; 3) TT_STYLE=kali ;; 4) TT_STYLE=arrow ;; 5) TT_STYLE=classic ;; *) continue ;; esac
        _tt_apply; _tt_preview_prompt; _tt_pause ;;
      2)
        _tt_title 'PROMPT COLOR'
        print '1) green  2) cyan  3) magenta  4) yellow  5) white'
        _tt_read
        case $REPLY in 1) TT_COLOR=green ;; 2) TT_COLOR=cyan ;; 3) TT_COLOR=magenta ;; 4) TT_COLOR=yellow ;; 5) TT_COLOR=white ;; *) continue ;; esac
        _tt_apply; _tt_preview_prompt; _tt_pause ;;
      3) [[ $TT_GIT == on ]] && TT_GIT=off || TT_GIT=on; _tt_apply; _tt_preview_prompt; _tt_pause ;;
      4) _tt_preview_prompt; _tt_pause ;;
      0|'') break ;;
    esac
  done
}

_tt_menu_settings() {
  while true; do
    clear
    _tt_title 'SETTINGS'
    print "1) Banner at startup: $TT_BANNER"
    print "2) Autosuggestions: $TT_AUTOSUGGEST"
    print "3) Syntax highlighting: $TT_SYNTAX"
    print "4) History size: $TT_HIST_SIZE"
    print '5) Manage aliases'
    print '0) Back'
    _tt_read
    case $REPLY in
      1) [[ $TT_BANNER == on ]] && TT_BANNER=off || TT_BANNER=on; _tt_apply; _tt_preview_banner; _tt_pause ;;
      2) [[ $TT_AUTOSUGGEST == on ]] && TT_AUTOSUGGEST=off || TT_AUTOSUGGEST=on; _tt_apply; print 'Restart Zsh to reload plugin changes.'; _tt_pause ;;
      3) [[ $TT_SYNTAX == on ]] && TT_SYNTAX=off || TT_SYNTAX=on; _tt_apply; print 'Restart Zsh to reload plugin changes.'; _tt_pause ;;
      4) _tt_read 'History size (positive number) > '
         if [[ $REPLY == <1-999999> ]]; then TT_HIST_SIZE=$REPLY; _tt_apply; fi ;;
      5) _tt_menu_aliases ;;
      0|'') break ;;
    esac
  done
}
_tt_menu_banner() {
  _tt_read 'Banner text (empty keeps current) > '
  if [[ -n $REPLY ]]; then TT_TEXT=${REPLY//[\\\`\$]/}; _tt_apply; fi
  _tt_preview_banner
  _tt_pause
}

_tt_menu_main() {
  while true; do
    clear
    _tt_title "TERMINAL THEME v$TT_VERSION"
    print '2) Banner'
    print '3) Prompt'
    print '4) Settings'
    print '5) Update'
    print '0) Quit'
    _tt_read
    case $REPLY in
      2) _tt_menu_banner ;;
      3) _tt_menu_prompt ;;
      4) _tt_menu_settings ;;
      5) _tt_menu_update ;;
      0|'') break ;;
    esac
  done
  clear
  _tt_banner
  _tt_build_prompt
}

# Apply stored prompt settings on every interactive shell startup.
_tt_build_prompt
[[ -o interactive ]] && _tt_banner
alias theme='_tt_menu_main'
ZSHRC

mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/theme" <<'WRAPPER'
#!/bin/sh
exec zsh -i -c '_tt_menu_main'
WRAPPER
chmod 755 "$HOME/.local/bin/theme"
cp "$0" "$HOME/.terminal-theme.installed.sh" 2>/dev/null || true

if (( ! UPDATE_MODE )); then
  echo 'Terminal Theme installed. Restart the terminal or run: exec zsh'
else
  echo 'Terminal Theme updated. Restart Zsh to apply the changes.'
fi
echo 'Open the menu by typing: theme'
