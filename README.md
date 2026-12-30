# dotfiles

Sets up a new Apple Silicon MacBook.

## Install

1. Install the Xcode command line tools:

   ```sh
   xcode-select --install
   ```

2. Sign in to the App Store (needed for the App Store apps).
3. Clone over HTTPS (there is no SSH key yet) and run the script:

   ```sh
   git clone https://github.com/khanguslee/dotfiles.git
   cd dotfiles
   ./install.sh
   ```

The script can be run again if something fails. Homebrew output is saved to `~/dotfiles-brew-<timestamp>.log`. `./install.sh configs` only copies the config files.

Optional apps are commented out at the bottom of the `Brewfile`.

## Manual steps afterwards

- Open a new iTerm2 window.
- iTerm2: Settings > Profiles > Other Actions > Import JSON Profiles, then pick the files in `iTerm2/`. Set the hotkey for "Hotkey Window" if it is missing.
- Karabiner-Elements: open it and grant the permissions it asks for.
- Log in: `gh auth login`, `atuin login` (restores shell history if it was synced).
- Create SSH and GPG keys and add them to GitHub. To sign commits:

  ```sh
  git config --global user.signingkey <key id>
  git config --global commit.gpgsign true
  echo "pinentry-program /opt/homebrew/bin/pinentry-mac" >> ~/.gnupg/gpg-agent.conf
  ```

- Put API keys, tokens and work-specific settings in `~/.zshrc.local`.

## Config files and backups

Config files are copied, not symlinked. If a file already exists and differs, it is renamed to `<name>.backup-<timestamp>`. To undo, rename the backup back.

Changes made on your Mac do not show up here until you copy them back. This repo is public, so check for secrets before committing.
