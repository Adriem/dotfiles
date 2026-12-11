#!/bin/sh

cd "$(dirname "$0")"

for filename in *
do
  if [ "$filename" != "$(basename "$0")" ]
  then
      ln -fs "$(pwd)/$filename" ~/."$filename"
  fi
done

# Values that must not be committed live in ~/.gitconfig.sensitive, outside the
# repo, included from gitconfig. Only prompted for when missing, so re-runs keep it.
SENSITIVE=~/.gitconfig.sensitive

EMAIL=$(git config --file "$SENSITIVE" user.email 2> /dev/null)
if [ -n "$EMAIL" ]; then
  printf "\e[1;32mFound user.email in $SENSITIVE: \e[0m$EMAIL\n"
else
  while [ -z "$EMAIL" ]; do
    printf "Git user.email for this machine: "
    read -r EMAIL < /dev/tty || exit 1
  done
  git config --file "$SENSITIVE" user.email "$EMAIL"
  printf "\e[1;32mSaved user.email to $SENSITIVE\e[0m\n"
fi
