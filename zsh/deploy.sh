#!/bin/sh

check_zsh_installed() {
  ZSH_VERSION=`zsh --version 2> /dev/null`

  if [ $? -eq 0 ]; then
    printf "\e[1;32mFound zsh installation: \e[0m$ZSH_VERSION\n"
  else
    printf "\e[0;31mNo installation of zsh was found. Please, install zsh before running this script\e[0m\n"
    exit 1
  fi
}

check_homebrew_installed() {
  if command -v brew > /dev/null 2>&1; then
    BREW_VERSION=`brew --version | head -n 1`
    printf "\e[1;32mFound Homebrew installation: \e[0m$BREW_VERSION\n"
  else
    printf "\e[0;31mNo installation of Homebrew was found. Please, head to https://brew.sh/ and install Homebrew before running this script\e[0m\n"
    exit 1
  fi
}

install_zplug_if_required() {
  brew list zplug > /dev/null 2> /dev/null

  if [ $? -eq 0 ]; then
    printf "\e[1;32mFound zplug installation\e[0m\n"
  else
    printf "\e[1;33mNo installation of zplug was found. Installing it...\e[0m\n"
    brew install zplug > /dev/null

    if [ $? -eq 0 ]; then
      printf "\e[1;32mzplug installed successfully\e[0m\n"
    else
      printf "\e[0;31mzplug installation failed. Please, head to https://github.com/zplug/zplug and install it manually before running this script\e[0m\n"
      exit 1
    fi
  fi
}

check_zsh_installed
check_homebrew_installed
install_zplug_if_required

cd "$(dirname "$0")"

BLOCK_START="# ============ AUTOMATED DEPLOYMENT ============ #"
BLOCK_END="# ============ END OF AUTOMATED DEPLOYMENT ===== #"

# Replaces the automated block in place (or appends it if missing), keeping the
# rest of the file untouched, so the script can be re-run safely. Machine-specific
# lines go in the same file: above the block they run before these dotfiles,
# below it they run after them (and override them).
write_block() {
  touch "$1"
  BODY="$2" awk -v start="$BLOCK_START" -v end="$BLOCK_END" '
    $0 == start { print start; print ENVIRON["BODY"]; print end; skip = 1; done = 1; next }
    skip && $0 == end { skip = 0; next }
    skip { next }
    { print }
    END { if (!done) { print start; print ENVIRON["BODY"]; print end } }
  ' "$1" > "$1.tmp" && cat "$1.tmp" > "$1" && rm "$1.tmp"
}

# Symlinked rather than copied, so edits in this repo apply to new shells
# straight away (and the repo must stay where it is).
rm -rf ~/.zshrc-sources
mkdir ~/.zshrc-sources

for source in zprofile zshrc_zplug zshrc_system zshrc_aliases
do
  ln -fs "$(pwd)/$source" ~/.zshrc-sources/$source
done

write_block ~/.zprofile "source ~/.zshrc-sources/zprofile"
write_block ~/.zshrc "source ~/.zshrc-sources/zshrc_zplug
source ~/.zshrc-sources/zshrc_system
source ~/.zshrc-sources/zshrc_aliases"

printf "\n\e[1;32mDEPLOYMENT COMPLETED SUCCESSFULLY \e[0m\n"
