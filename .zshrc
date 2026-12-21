# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-autosuggestions)
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    autoload -Uz compinit
    compinit
    for plugin in /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
        if [[ -r $plugin ]]; then source "$plugin"; break; fi
    done
fi
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm

# User configuration
# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
setopt autocd beep extendedglob nomatch notify
bindkey -e

# End of lines configured by zsh-newuser-install
# Load Starship
command -v starship >/dev/null && eval "$(starship init zsh)"

# Initialize zoxide
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# Set up fzf key bindings and fuzzy completion
if [[ -r ~/.fzf.zsh ]]; then
    source ~/.fzf.zsh
else
    for dir in /usr/share/doc/fzf/examples /usr/share/fzf /opt/homebrew/opt/fzf/shell /usr/local/opt/fzf/shell; do
        [[ -r "$dir/key-bindings.zsh" ]] || continue
        source "$dir/key-bindings.zsh"
        [[ -r "$dir/completion.zsh" ]] && source "$dir/completion.zsh"
        break
    done
fi
export FZF_DEFAULT_OPTS="--height 40% --reverse --border"
export FZF_DEFAULT_SORT="true"
export FZF_DEFAULT_COMMAND='ag --hidden --ignore .git -g ""'

# Source various files for zsh
[[ -f ~/.zsh/aliases.zsh ]] && source ~/.zsh/aliases.zsh
[[ -f ~/.zsh/functions.zsh ]] && source ~/.zsh/functions.zsh
[[ -f ~/.zsh/keybinds.zsh ]] && source ~/.zsh/keybinds.zsh
[[ -f ~/.zsh/starship.zsh ]] && source ~/.zsh/starship.zsh
#[[ -f ~/.zsh/nvm.zsh ]] && source ~/.zsh/nvm.zsh
[[ -f ~/.zsh/wsl2fix.zsh ]] && source ~/.zsh/wsl2fix.zsh
if [[ "$TERM_PROGRAM" == "vscode" ]] && command -v code >/dev/null; then
    . "$(code --locate-shell-integration-path zsh)"
fi
