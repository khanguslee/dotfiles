#!/bin/bash
# Set up a new Mac. Safe to run more than once.
#   ./install.sh           install everything
#   ./install.sh configs   only copy the config files

cd "$(dirname "$0")" || exit 1

STAMP=$(date +%Y%m%d-%H%M%S)
FAILED=()

log() { echo "--- $*"; }

# Copy $1 to $2. An existing, different file is renamed to a backup first.
install_file() {
  local src=$1 dest=$2
  if [ -e "$dest" ] && cmp -s "$src" "$dest"; then
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.backup-$STAMP" || { FAILED+=("back up $dest"); return; }
    log "Backed up $dest to $dest.backup-$STAMP"
  fi
  cp "$src" "$dest" || { FAILED+=("copy $dest"); return; }
  log "Installed $dest"
}

install_gitconfig() {
  local name email tmp
  name=$(git config --global user.name)
  email=$(git config --global user.email)
  if [ -t 0 ]; then
    [ -n "$name" ] || read -r -p "Git user name: " name
    [ -n "$email" ] || read -r -p "Git email: " email
  fi
  tmp=$(mktemp)
  cp .gitconfig "$tmp"
  [ -z "$name" ] || git config --file "$tmp" user.name "$name"
  [ -z "$email" ] || git config --file "$tmp" user.email "$email"
  install_file "$tmp" "$HOME/.gitconfig"
  rm -f "$tmp"
}

copy_configs() {
  local support="$HOME/Library/Application Support"
  install_file .zshrc "$HOME/.zshrc"
  install_file .zprofile "$HOME/.zprofile"
  install_file .p10k.zsh "$HOME/.p10k.zsh"
  install_file .tool-versions "$HOME/.tool-versions"
  install_gitconfig
  install_file atuin/config.toml "$HOME/.config/atuin/config.toml"
  install_file karabiner/karabiner.json "$HOME/.config/karabiner/karabiner.json"
  install_file editor/vscode-settings.json "$support/Code/User/settings.json"
  install_file editor/cursor-settings.json "$support/Cursor/User/settings.json"
  install_file editor/cursor-keybindings.json "$support/Cursor/User/keybindings.json"
}

install_homebrew() {
  if ! command -v brew >/dev/null && [ ! -x /opt/homebrew/bin/brew ]; then
    log "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  command -v brew >/dev/null || { echo "Homebrew is not installed. Stopping."; exit 1; }
}

install_oh_my_zsh() {
  [ -d "$HOME/.oh-my-zsh" ] && return
  log "Installing oh-my-zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
    || FAILED+=("oh-my-zsh")
}

install_runtimes() {
  command -v asdf >/dev/null || { FAILED+=("asdf runtimes"); return; }
  log "Installing language runtimes"
  local plugin
  for plugin in $(awk '!/^#/ && NF {print $1}' .tool-versions); do
    asdf plugin list 2>/dev/null | grep -qx "$plugin" || asdf plugin add "$plugin" || FAILED+=("asdf plugin $plugin")
  done
  # Run from $HOME so that ~/.tool-versions is used
  (cd "$HOME" && asdf install) || FAILED+=("asdf install")
}

install_extensions() {
  local cli=$1 list=$2 extension
  command -v "$cli" >/dev/null || { FAILED+=("$cli extensions"); return; }
  log "Installing $cli extensions"
  while read -r extension; do
    [ -n "$extension" ] || continue
    "$cli" --install-extension "$extension" </dev/null || FAILED+=("$cli extension $extension")
  done <"$list"
}

if [ "$1" = "configs" ]; then
  copy_configs
else
  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Run 'xcode-select --install' first, then run this script again."
    exit 1
  fi
  install_homebrew
  log "Installing Homebrew packages and apps"
  # --adopt takes over apps that are already in /Applications (e.g. installed by IT)
  HOMEBREW_CASK_OPTS="--adopt" brew bundle --file=Brewfile || FAILED+=("brew bundle (see output above)")
  install_oh_my_zsh
  copy_configs
  install_runtimes
  install_extensions code editor/vscode-extensions.txt
  install_extensions cursor editor/cursor-extensions.txt
fi

if [ ${#FAILED[@]} -gt 0 ]; then
  echo "Finished with failures:"
  printf '  %s\n' "${FAILED[@]}"
  exit 1
fi
log "Done. See README.md for the remaining manual steps."
