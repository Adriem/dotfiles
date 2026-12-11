#!/bin/sh

cd "$(dirname "$0")"

if ! command -v mise > /dev/null 2>&1; then
  printf "\e[0;31mmise was not found. Run 'brew install mise' before running this script\e[0m\n"
  exit 1
fi

mkdir -p ~/.config/mise
ln -fs "$(pwd)/config.toml" ~/.config/mise/config.toml

printf "\e[1;33mInstalling global mise tools...\e[0m\n"
mise install || exit 1

# Gradle does not look for JDKs in mise's install folder, so register the
# global JDK explicitly. Points at mise's `temurin-25` symlink, which follows
# patch upgrades. Appended (not overwritten) to keep any existing credentials.
JDK_PATH="${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/java/temurin-25"
GRADLE_PROPERTIES=~/.gradle/gradle.properties

if [ ! -d "$JDK_PATH" ]; then
  printf "\e[0;31mExpected JDK at $JDK_PATH but it does not exist\e[0m\n"
  exit 1
fi

mkdir -p ~/.gradle
touch "$GRADLE_PROPERTIES"
if grep -q '^org.gradle.java.installations.paths=' "$GRADLE_PROPERTIES"; then
  printf "\e[1;33morg.gradle.java.installations.paths already set in $GRADLE_PROPERTIES, leaving it as is\e[0m\n"
else
  echo "org.gradle.java.installations.paths=$JDK_PATH" >> "$GRADLE_PROPERTIES"
fi

printf "\n\e[1;32mMISE DEPLOYMENT COMPLETED SUCCESSFULLY \e[0m\n"
