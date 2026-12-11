#! /bin/sh

cd "$(dirname "$0")"

# A real (non-symlink) config folder would otherwise get the link created inside it
if [ -e ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
  printf "\e[0;31m~/.config/nvim already exists and is not a symlink. Move it away and re-run this script\e[0m\n"
  exit 1
fi

mkdir -p ~/.config
# -n replaces an existing symlink instead of creating a new link inside the folder it points to
ln -fsn "$(pwd)" ~/.config/nvim

# mason installs vtsls (lsp.lua) with npm
# (checked through mise too, as its node is not on the PATH until a new shell starts)
if ! command -v npm > /dev/null 2>&1 && ! mise which npm > /dev/null 2>&1; then
  printf "\e[1;33mnpm was not found: mason will not be able to install the vtsls language server until node is installed\e[0m\n"
fi

printf "\n\e[1;32mNVIM DEPLOYMENT COMPLETED SUCCESSFULLY \e[0m\n"
