export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="agnoster"

plugins=(git zsh-autosuggestions zsh-syntax-highlighting fast-syntax-highlighting)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

source ~/.zshaliases

export TERM=xterm-256color

# . "$HOME/.local/bin/env"

# if [ -z "$TMUX" ]; then
#     # опционально: можно запускать tmux с определённой сессией
#     tmux attach-session -t main 2>/dev/null || tmux new-session -s main
# fi

if [[ "$OSTYPE" != darwin* ]]; then
  export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
fi
# cd $HOME

if [[ "$OSTYPE" == linux* ]]; then
  alias zapret-config='$HOME/zapret-configs/install.sh'
  alias zapret-utils='$HOME/zapret-configs/utils-zapret.sh'
  export TOSU_OSU_PATH="/mnt/Games/osu!"
fi

if [[ "$OSTYPE" == darwin* ]]; then
  # nix-homebrew runs brew shellenv in /etc/zshrc.
  if (( $+functions[_dotfiles_darwin_path] )); then
    _dotfiles_darwin_path
  fi
fi

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi
if command -v thefuck >/dev/null 2>&1; then
  eval "$(thefuck --alias)"
fi

export EDITOR='nvim'
