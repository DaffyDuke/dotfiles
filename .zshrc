# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# # Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# # Initialization code that may require console input (password prompts, [y/n]
# # confirmations, etc.) must go above this block; everything else may go below.
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi

# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="powerlevel10k/powerlevel10k"
typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
typeset -g POWERLEVEL9K_DISABLE_GITSTATUS=true


# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"
LESSHISTFILE=/dev/null

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(aws brew bundler debian direnv docker git gitignore golang kitchen kubectl mise rake ruby terraform thefuck tmuxinator ubuntu ugit zsh-wakatime z zsh-autosuggestions)
# plugins=(aws bundler debian docker git gitignore golang kitchen kubectl rake ruby gpg-ssh-smartcard-yubikey-keybase terraform thefuck tmuxinator ubuntu )

# User configuration

export PATH=$HOME/bin:${KREW_ROOT:-$HOME/.krew}/bin:$HOME/.npm-global/bin:/usr/local/bin:/usr/share/bcc/tools/:$PATH
export RUST_USER_BIN=$HOME/.cargo/bin
# export MANPATH="/usr/local/man:$MANPATH"

# Detect OS
if [ -f /etc/debian_version ]; then
  export IS_DEBIAN=1
  export PY_USER_BIN=$(python -c 'import site; print(site.USER_BASE + "/bin")')
else
  export IS_MACOS=1
  export PY_USER_BIN=$(/opt/homebrew/opt/python/libexec/bin/python -c 'import site; print(site.USER_BASE + "/bin")')
fi

source $ZSH/oh-my-zsh.sh

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
if [ -z "$SSH_AUTH_SOCK" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
  if [ -n "$IS_DEBIAN" ]; then
    for _sock in \
      "/run/user/$(id -u)/gcr/ssh" \
      "/run/user/$(id -u)/openssh_agent" \
      "/run/user/$(id -u)/keyring/ssh" \
      "/run/user/$(id -u)/gnupg/S.gpg-agent.ssh"; do
      if [ -S "$_sock" ]; then
        export SSH_AUTH_SOCK="$_sock"
        break
      fi
    done
    unset _sock
    if [ -z "$SSH_AUTH_SOCK" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
      _systemd_sock=$(systemctl --user show-environment 2>/dev/null | sed -n 's/^SSH_AUTH_SOCK=//p')
      if [ -n "$_systemd_sock" ] && [ -S "$_systemd_sock" ]; then
        export SSH_AUTH_SOCK="$_systemd_sock"
      fi
      unset _systemd_sock
    fi
  fi
fi

if [ -z "$SSH_AUTH_SOCK" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
  # export SSH_KEY_PATH="~/.ssh/dsa_id"
  eval "$(keychain id_rsa --eval)"
  if [ -f ~/.ssh/id_ecdsa ]; then
    eval "$(keychain id_ecdsa --eval)"
  fi
fi
# 
# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
source $HOME/.aliases
[ -f ~/.kubectl_aliases ] && source ~/.kubectl_aliases

export TERM=xterm-256color
export PATH=$RUST_USER_BIN:$PY_USER_BIN:$GOROOT/bin:$PATH
export PATH=$PATH:$GOPATH/bin
export EDITOR=/usr/bin/vi
export SHELLCHECK_OPTS="-e SC2086 -e SC2043"
export GPG_TTY=$(tty)

ssh() {
    if [ -n "$TMUX" ]; then
        tmux rename-window "$(echo "$@" | awk '{print $NF}' | cut -d . -f 1)" 2>/dev/null
        command ssh "$@"
        tmux set-window-option automatic-rename "on" 2>/dev/null
    else
        command ssh "$@"
    fi
}

export PS1='${ret_status}%{$fg_bold[green]%}%m %{$fg[cyan]%}%c %{$fg_bold[blue]%}$(git_prompt_info)%{$fg_bold[blue]%} % %{$reset_color%}'

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C $HOME/bin/vault vault

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

source $HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
if [ -f /etc/debian_version ]
then
  if [ -f $HOME/.asdf/asdf.sh ]
  then
    . $HOME/.asdf/asdf.sh
  fi
fi

# Howdoi
# https://github.com/gleitz/howdoi
export  HOWDOI_COLORIZE=1
export  HOWDOI_DISABLE_CACHE=1
# export  HOWDOI_DISABLE_SSL=1
# export  HOWDOI_SEARCH_ENGINE=google
# export  HOWDOI_URL=serverfault.com

# https://starship.rs/guide/#%F0%9F%9A%80-installation
# The minimal, blazing-fast, and infinitely customizable prompt for any shell!
which starship && eval "$(starship init zsh)"

# https://github.com/denisidoro/navi/blob/master/docs/installation.md#installing-the-shell-widget
# An interactive cheatsheet tool for the command-line.
which navi && eval "$(navi widget zsh)"


# ============================================================================
# OS-SPECIFIC CONFIGURATION
# ============================================================================

if [ -n "$IS_DEBIAN" ]; then
  # -------------------- DEBIAN/UBUNTU CONFIGURATION --------------------
  
  # ASDF version manager
  if [ -f $HOME/.asdf/asdf.sh ]
  then
    . $HOME/.asdf/asdf.sh
  fi
  
  # AI CLI aliases
  alias fix='eval $(acli --script fixCmd "$(fc -nl -1)" $?)'
  howto() { h="$@"; eval $(acli --script howCmd "$h") ; }
  
  # ARA vars for ansible
  if python3 -c "import ara.setup.callback_plugins" 2>/dev/null; then
    export ANSIBLE_CALLBACK_PLUGINS="$(python3 -m ara.setup.callback_plugins)"
  fi
  
  # fx.wtf
  which fx && source <(fx --comp zsh)
  
  # Homebrew (Linux)
  which brew && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  
  # SSH Auth Socket (for keyring / gcr-ssh-agent / openssh)
  if [ -z "$SSH_AUTH_SOCK" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
    for _sock in \
      "/run/user/$(id -u)/gcr/ssh" \
      "/run/user/$(id -u)/openssh_agent" \
      "/run/user/$(id -u)/keyring/ssh" \
      "/run/user/$(id -u)/gnupg/S.gpg-agent.ssh"; do
      if [ -S "$_sock" ]; then
        export SSH_AUTH_SOCK="$_sock"
        break
      fi
    done
    unset _sock
  fi
  
  # GnuPG configuration
  ln -sf ~/.gnupg/gpg-agent.conf-debian ~/.gnupg/gpg-agent.conf

elif [ -n "$IS_MACOS" ]; then
  # -------------------- macOS CONFIGURATION --------------------
  
  # Homebrew (macOS)
  eval "$(/opt/homebrew/bin/brew shellenv)"
  
  # Neovim
  alias vi=/opt/homebrew/bin/nvim
  
  # Bat theme
  export BAT_THEME="Monokai Extended Light"
  
  # Python (Homebrew)
  export PATH="/opt/homebrew/opt/python/libexec/bin:$PATH"
  
  # pyenv
  export PATH="$HOME/.pyenv:$PATH"
  eval "$(pyenv init -)"
  
  # kubectl completion
  [[ $commands[kubectl] ]] && source <(kubectl completion zsh)
  
  # fpath for completions
  fpath=($HOME/.oh-my-zsh/custom/completions $HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions $HOME/.oh-my-zsh/plugins/z $HOME/.oh-my-zsh/custom/plugins/zsh-wakatime $HOME/.oh-my-zsh/plugins/ubuntu $HOME/.oh-my-zsh/plugins/tmuxinator $HOME/.oh-my-zsh/plugins/thefuck $HOME/.oh-my-zsh/plugins/terraform $HOME/.oh-my-zsh/plugins/keychain $HOME/.oh-my-zsh/plugins/ruby $HOME/.oh-my-zsh/plugins/rake $HOME/.oh-my-zsh/plugins/kubectl $HOME/.oh-my-zsh/plugins/kitchen $HOME/.oh-my-zsh/plugins/golang $HOME/.oh-my-zsh/plugins/gitignore $HOME/.oh-my-zsh/plugins/git $HOME/.oh-my-zsh/plugins/docker $HOME/.oh-my-zsh/plugins/debian $HOME/.oh-my-zsh/plugins/bundler $HOME/.oh-my-zsh/plugins/aws $HOME/.oh-my-zsh/functions $HOME/.oh-my-zsh/completions $HOME/.oh-my-zsh/cache/completions /usr/local/share/zsh/site-functions /usr/share/zsh/site-functions /usr/share/zsh/5.9/functions)
  
  # Krew
  export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
  
  # GKE plugin configuration
  export USE_GKE_GCLOUD_AUTH_PLUGIN=True
  
  # YARN
  export PATH=$HOME/.yarn/bin:$PATH
  
  # JAVA_HOME
  export JAVA_HOME=$(/usr/libexec/java_home)
  export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
  
  # GnuPG configuration
  ln -sf ~/.gnupg/gpg-agent.conf-mac ~/.gnupg/gpg-agent.conf
fi

# ============================================================================
# END OS-SPECIFIC CONFIGURATION
# ============================================================================

# Activate mise if installed
[[ ! -f $HOME/.local/bin/mise ]] || eval "$($HOME/.local/bin/mise activate zsh)"
[[ ! -f /usr/bin/mise ]] || eval "$(mise activate zsh)"

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/google-cloud-sdk/path.zsh.inc"; fi

# The next line enables shell command completion for gcloud.
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/google-cloud-sdk/completion.zsh.inc"; fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[[ ! -f ~/.z.work ]] || source ~/.z.work

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# Mammouth Code
export PATH="$HOME/.mammouth/bin:$PATH"

# RClone options
export RCLONE_BUFFER_SIZE="0M"
export RCLONE_TRANSFERS="2"
export RCLONE_CHECKERS="2"
export RCLONE_DRIVE_CHUNK_SIZE="32M"
