# Powerlevel10k instant prompt. Keep close to the top of this file.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# asdf and user binaries (set before plugins so they can find these tools)
export PATH="$HOME/.local/bin:${ASDF_DATA_DIR:-$HOME/.asdf}/shims:${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# oh-my-zsh. The theme is loaded from Homebrew below.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(
  git
  z
  bgnotify
)
source "$ZSH/oh-my-zsh.sh"

# Prompt. To customise, run `p10k configure` or edit ~/.p10k.zsh.
source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Java home for the asdf-managed JDK
[[ ! -f "$HOME/.asdf/plugins/java/set-java-home.zsh" ]] || source "$HOME/.asdf/plugins/java/set-java-home.zsh"

(( $+commands[atuin] )) && eval "$(atuin init zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# Secrets and machine-specific settings. Not tracked in git.
[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local

# Keep these last
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
