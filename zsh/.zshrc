# Powerlevel10k instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Environment
# Support both Apple Silicon and Intel Homebrew installations.
typeset -U path PATH
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$brew_bin" ]]; then
    eval "$("$brew_bin" shellenv)"
    break
  fi
done
unset brew_bin

path=(
  "$HOME/.local/bin"
  "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/python/libexec/bin"
  "${HOMEBREW_PREFIX:-/opt/homebrew}/bin"
  "$HOME/Library/Android/sdk/platform-tools"
  "$HOME/.local/share/solana/install/active_release/bin"
  $path
)
export PATH
[[ -f "$HOME/.ghcup/env" ]] && source "$HOME/.ghcup/env"

export EDITOR=nvim
export VISUAL=nvim

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
ZSH_THEME=""
[[ -f "$ZSH_CUSTOM/themes/powerlevel10k/powerlevel10k.zsh-theme" ]] && ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git sudo extract)
for plugin in zsh-autosuggestions; do
  [[ -d "$ZSH_CUSTOM/plugins/$plugin" ]] && plugins+=("$plugin")
done
unset plugin
[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# History (set after Oh My Zsh, which supplies its own defaults)
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS HIST_REDUCE_BLANKS

# Vim-style command-line editing
bindkey -v
KEYTIMEOUT=10

# Aliases
alias vim='nvim'
alias v='nvim'
alias py='python3.12'
alias getyt1080='yt-dlp -f "bestvideo[height=1080]+bestaudio/best[height=1080]" --merge-output-format mp4 -o "%(title)s.%(ext)s"'
[[ -x "$HOME/scripts/.venv/bin/python" && -f "$HOME/scripts/tsearch.py" ]] && alias tsearch='"$HOME/scripts/.venv/bin/python" "$HOME/scripts/tsearch.py"'

# Optional CLI enhancements (retain standard commands for compatibility)
if (( $+commands[eza] )); then
  alias ls='eza'
  alias ll='eza -lah --git'
  alias lt='eza --tree --level=2'
fi
(( $+commands[bat] )) && alias cat='bat --paging=never'
(( $+commands[lazygit] )) && alias lg='lazygit'
(( $+commands[fzf] )) && source <(fzf --zsh)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# Ghostty theme picker
function gtheme() {
  local theme config candidate
  if ! (( $+commands[fzf] )); then
    print -u2 'gtheme: install fzf first (brew install fzf)'
    return 1
  fi

  # Preserve the original config location, with XDG and legacy fallbacks.
  for candidate in \
    "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty" \
    "$HOME/Library/Application Support/com.mitchellh.ghostty/config" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"; do
    if [[ -f "$candidate" ]]; then
      config="$candidate"
      break
    fi
  done
  if [[ -z "$config" || ! -w "$config" ]]; then
    print -u2 'gtheme: no writable Ghostty configuration found'
    return 1
  fi

  theme=$(printf '%s\n' \
    'Breadog' \
    'Breeze' \
    'Cyberpunk Scarlet Protocol' \
    'Night Lion V2' \
    'Monokai Pro Spectrum' \
    'Gruvbox Dark' \
    'Dracula+ High Contrast' | fzf --prompt='Ghostty theme > ') || return 0
  [[ -n "$theme" ]] || return 0

  if grep -Eq '^[[:space:]]*theme[[:space:]]*=' "$config"; then
    sed -i '' "s/^[[:space:]]*theme[[:space:]]*=.*/theme = $theme/" "$config" || return 1
  else
    printf '\ntheme = %s\n' "$theme" >> "$config" || return 1
  fi

  print -r -- "Theme set to: $theme"
  if [[ "$OSTYPE" == darwin* ]]; then
    osascript -e 'tell application "Ghostty" to activate' \
      -e 'tell application "System Events" to tell process "Ghostty"' \
      -e 'keystroke "," using {command down, shift down}' \
      -e 'end tell' || print -u2 'Reload Ghostty manually with Cmd+Shift+Comma.'
  fi
}

# Machine-specific overrides (keep this file out of public dotfiles)
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Prompt
[[ -r "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"

# Syntax highlighting must load after other widgets and bindings.
if [[ -r "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
alias tldr='red-tldr'
