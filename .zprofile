eval "$(/opt/homebrew/bin/brew shellenv)"

[[ ${path[(i)$HOME/bin]} -le ${#path} ]] || path=($HOME/bin $path)
