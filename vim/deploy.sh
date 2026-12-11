#!/bin/sh

cd "$(dirname "$0")"

ln -fs "$(pwd)/vimrc" ~/.vimrc

printf "\n\e[1;32mVIM DEPLOYMENT COMPLETED SUCCESSFULLY \e[0m\n"
