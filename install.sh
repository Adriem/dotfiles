#!/bin/bash
#
# Bootstraps a macOS machine with these dotfiles:
#   1. Installs Homebrew (asks for your password and confirmation)
#   2. Installs everything in the Brewfile, plus the optional packages you pick
#   3. Runs every <tool>/deploy.sh
#
# Safe to re-run. Run it directly from a terminal (./install.sh), not piped
# from curl: the Homebrew installer needs to read your answers from stdin.

set -euo pipefail

cd "$(dirname "$0")"
DOTFILES="$(pwd)"

info()  { printf "\n\e[1;34m==> %s\e[0m\n" "$1"; }
fail()  { printf "\e[0;31m%s\e[0m\n" "$1"; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "This script only supports macOS."
[ "$(id -u)" -ne 0 ]         || fail "Do not run this script as root or with sudo; you will be asked for your password when needed."
[ -t 0 ]                     || fail "Run this script from an interactive terminal (stdin is not a TTY), as Homebrew will ask for input."

# --- Optional packages --------------------------------------------------------

# "<brew|cask> <name> <deploy dir or -> <description>", one per line.
# The deploy dir is only deployed when the package is selected.
OPTIONAL_PACKAGES="
brew jq             -    JSON processor (used by the jq alias)
brew kubernetes-cli -    kubectl (used by the k alias)
brew mise           mise Node, Java and Python version manager
cask figma          -    Design tool
"

confirm() {
  local answer
  read -r -p "$1 [Y/n] " answer < /dev/tty
  case "$answer" in
    [nN]*) return 1 ;;
    *)     return 0 ;;
  esac
}

# Asked up front so the rest of the script can run unattended (apart from
# Homebrew's own prompts).
info "Choose optional packages"
SELECTED=""
while read -r kind name deploy description; do
  [ -n "$name" ] || continue
  if confirm "  Install $name ($description)?"; then
    SELECTED="$SELECTED$kind $name $deploy
"
  fi
done <<< "$OPTIONAL_PACKAGES"

# --- Homebrew -----------------------------------------------------------------

load_brew() {
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

load_brew
if command -v brew > /dev/null 2>&1; then
  info "Homebrew already installed: $(brew --version | head -n 1)"
else
  info "Installing Homebrew (you will be asked for your password and to press RETURN)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
  command -v brew > /dev/null 2>&1 || fail "Homebrew installation failed."
fi

# --- Packages -----------------------------------------------------------------

info "Installing Brewfile dependencies"
brew bundle --file="$DOTFILES/Brewfile"

OPTIONAL_DEPLOYS=""
while read -r kind name deploy; do
  [ -n "$name" ] || continue
  info "Installing $name"
  if [ "$kind" = "cask" ]; then
    brew list --cask "$name" > /dev/null 2>&1 || brew install --cask "$name"
  else
    brew list "$name" > /dev/null 2>&1 || brew install "$name"
  fi
  [ "$deploy" = "-" ] || OPTIONAL_DEPLOYS="$OPTIONAL_DEPLOYS $deploy"
done <<< "$SELECTED"

# --- Dotfiles -----------------------------------------------------------------

# Listed explicitly (rather than globbing) so the order is predictable.
for tool in gitconfig zsh vim hammerspoon $OPTIONAL_DEPLOYS nvim; do
  info "Deploying $tool"
  sh "$DOTFILES/$tool/deploy.sh"
done

# --- Manual steps -------------------------------------------------------------

info "Done. Remaining manual steps:"
cat <<'EOF'
  - Open a new terminal (or run `exec zsh -l`) to load the new shell config.
  - Open Hammerspoon and grant it Accessibility permissions
    (System Settings > Privacy & Security > Accessibility), and enable
    "Launch Hammerspoon at login" in its preferences.
  - Open nvim once: lazy.nvim installs the plugins, treesitter parsers and
    language servers on first launch.
EOF

case " $OPTIONAL_DEPLOYS " in
  *" mise "*) cat <<'EOF'
  - In IntelliJ, set Settings > Build Tools > Gradle > Gradle JVM to
    ~/.local/share/mise/installs/java/temurin-25
EOF
  ;;
esac
