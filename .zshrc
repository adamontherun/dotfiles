# Some installers replace these symlinks with regular files, which silently
# disconnects them from the repo.
for file in ~/.zshrc ~/.claude/settings.json; do
    [[ -L $file ]] || print -u2 "warning: $file is not a symlink. Run ~/dotfiles/install.sh --links"
done
unset file

# History
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# Shell options
setopt AUTO_CD COMPLETE_IN_WORD

# Completion. `brew shellenv` in .zprofile puts Homebrew's completions on fpath.
autoload -Uz compinit
compinit

# Aliases and untracked secrets
source ~/.aliases
[[ -r ~/.private ]] && source ~/.private

# Tools
eval "$(mise activate zsh)"
eval "$(starship init zsh)"
source <(fzf --zsh)
export PATH=$PATH:$HOME/.maestro/bin
