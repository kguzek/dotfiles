#!/bin/sh

set -e

export GIT_TERMINAL_PROMPT=0

if ! command -v zsh >/dev/null 2>&1; then
	echo 'Please install zsh before running this script. Try one of the following commands, depending on your system:' >&2
	echo '# Arch Linux, Omarchy, Manjaro or similar' >&2
	echo 'sudo pacman -S zsh' >&2
	echo '# Debian, Ubuntu, Raspberry Pi OS or similar' >&2
	echo 'sudo apt update && sudo apt install zsh' >&2
	echo '# Fedora, CentOS, RHEL or similar' >&2
	echo 'sudo dnf install zsh' >&2
	exit 1
fi

REPOS_DIR="$(dirname "$(cd "$(dirname "$0")" && pwd -P)")"
SCRIPTS_DIR="${REPOS_DIR%/}/scripts"
GIT_SERVER_HOST='git.guzek.uk'

if [ ! -d "$SCRIPTS_DIR" ]; then
  mkdir -p "$REPOS_DIR"
  git clone "https://$GIT_SERVER_HOST/kguzek/scripts.git" "$SCRIPTS_DIR"
fi

OMZ_DIR="${ZSH:-$HOME/.oh-my-zsh}"

if [ ! -d "$OMZ_DIR" ]; then
  omz_installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  ZSH="$OMZ_DIR" sh -c "$omz_installer" "" --unattended --keep-zshrc
fi

set_default_shell() {
  if [ "$(basename -- "${SHELL:-}")" = 'zsh' ]; then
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

  user="$(id -un)"
  if [ "$(id -u)" -eq 0 ]; then
    chsh -s "$zsh_path" "$user" && return 0
  else
    sudo -n chsh -s "$zsh_path" "$user" && return 0
  fi

  echo 'Could not change your default shell without a password prompt. Please run:' >&2
  echo "chsh -s $zsh_path" >&2
  return 1
}

if ! set_default_shell; then
  exit 1
fi

echo 'Installation complete. Please log out and log back in if your default shell was changed, then run ./bin/update-dotfiles'
