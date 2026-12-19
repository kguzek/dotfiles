#!/bin/sh

set -e

export GIT_TERMINAL_PROMPT=0

missing=''
for cmd in git curl zsh; do
  command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
done

if [ -n "$missing" ]; then
  echo "Missing required commands:$missing" >&2
  echo 'Please install them before running this script. Try one of the following commands, depending on your system:' >&2
  echo '# Arch Linux, Omarchy, Manjaro or similar' >&2
  echo "sudo pacman -S$missing" >&2
  echo '# Debian, Ubuntu, Raspberry Pi OS or similar' >&2
  echo "sudo apt update && sudo apt install$missing" >&2
  echo '# Fedora, CentOS, RHEL or similar' >&2
  echo "sudo dnf install$missing" >&2
  exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd -P)"
PARENT_DIR="$(dirname "$DOTFILES_DIR")"
SCRIPTS_DIR="${PARENT_DIR%/}/scripts"
DOTFILES_REMOTE="$(git -C "$DOTFILES_DIR" remote get-url origin)"
GIT_REPO_BASE="${DOTFILES_REMOTE%/*}"

if [ ! -d "$SCRIPTS_DIR" ]; then
  mkdir -p "$PARENT_DIR"
  git clone "$GIT_REPO_BASE/scripts.git" "$SCRIPTS_DIR"
fi

OMZ_DIR="${ZSH:-$HOME/.oh-my-zsh}"

if [ ! -d "$OMZ_DIR" ]; then
  omz_installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  ZSH="$OMZ_DIR" sh -c "$omz_installer" "" --unattended --keep-zshrc
fi

is_interactive() {
  [ -t 0 ] && [ -t 1 ] && [ -z "${CI:-}" ] && [ -z "${NONINTERACTIVE:-}" ]
}

get_login_shell() {
  user="$1"
  shell_path=''
  if command -v getent >/dev/null 2>&1; then
    shell_path="$(getent passwd "$user" 2>/dev/null | cut -d: -f7)"
  fi
  if [ -z "$shell_path" ] && command -v dscl >/dev/null 2>&1; then
    shell_path="$(dscl . -read "/Users/$user" UserShell 2>/dev/null | awk '{print $2}')"
  fi
  if [ -z "$shell_path" ] && [ -r /etc/passwd ]; then
    shell_path="$(awk -F: -v u="$user" '$1 == u {print $7; exit}' /etc/passwd)"
  fi
  printf '%s\n' "${shell_path:-${SHELL:-}}"
}

set_default_shell() {
  user="$(id -un)"
  current_shell="$(get_login_shell "$user")"
  if [ "$(basename -- "${current_shell:-${SHELL:-}}")" = 'zsh' ]; then
    return 0
  fi

  zsh_path="$(command -v zsh)"
  if ! grep -qxF "$zsh_path" /etc/shells; then
    zsh_path="$(grep '^/.*/zsh$' /etc/shells | head -n 1)"
  fi
  if [ ! -x "$zsh_path" ]; then
    echo 'Could not find an installed zsh listed in /etc/shells. Please change your default shell manually.' >&2
    return 1
  fi

  if [ "$(id -u)" -eq 0 ]; then
    chsh -s "$zsh_path" "$user" && return 0
  elif sudo -n chsh -s "$zsh_path" "$user" >/dev/null 2>&1; then
    return 0
  elif is_interactive; then
    chsh -s "$zsh_path" && return 0
  else
    echo "Skipping default shell change in non-interactive mode. To set it manually, run:" >&2
    echo "chsh -s $zsh_path" >&2
    return 0
  fi

  echo 'Could not change your default shell. Please run:' >&2
  echo "chsh -s $zsh_path" >&2
  return 1
}

shell_status=0
set_default_shell || shell_status=1

"$DOTFILES_DIR/bin/update-dotfiles"

exit "$shell_status"
