MY_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="$PATH:$MY_SCRIPTS"
export PATH="$PATH:$HOME/.local/bin"

# Tab completion for `run <subcommand>` -- fetches candidates from `run ls`
# at completion time (rather than hardcoding them) so a newly registered op
# becomes tab-completable with no further edit here. Only the first
# positional argument (the subcommand name) is completed; flags like
# --force after it are left to bash's default filename completion.
_run_completions() {
    local cur
    cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ $COMP_CWORD -eq 1 ]]; then
        COMPREPLY=($(compgen -W "$(run ls 2>/dev/null)" -- "$cur"))
    fi
}
complete -F _run_completions run

lsc() {
    local script
    script=$(find $(echo $PATH | tr ':' ' ') -maxdepth 1 \( -type f -o -type l \) 2>/dev/null | sort | uniq | fzf --reverse --preview 'head -n 200 {}')

    basePath=$(basename "$script")
    if [[ -n $script ]]; then
        print -z "$basePath"
    fi
}

# Same prompt as .zshrc: grey timestamp, cyan folder, green [branch].
# SBX_PROMPT_TAG (set by sbx-kit) adds a yellow [sbx:<host>] tag and a tab title.
COLOR_DEF='\[\e[0m\]'
COLOR_USR='\[\e[38;5;243m\]'
COLOR_DIR='\[\e[36m\]'
COLOR_GIT='\[\e[32m\]'
COLOR_TAG='\[\e[1;33m\]'

function parse_git_branch() {
    git branch 2> /dev/null | sed -n -e 's/^\* \(.*\)/[\1]/p'
}

__prompt() {
    local tag=''
    if [ -n "$SBX_PROMPT_TAG" ]; then
        tag="\[\e]0;sbx:\h \w\a\]${COLOR_TAG}[sbx:\h]${COLOR_DEF} "
    fi
    PS1="${tag}${COLOR_USR}[\D{%d/%m/%y} \t]${COLOR_DEF} ${COLOR_DIR}\w${COLOR_DEF} ${COLOR_GIT}$(parse_git_branch)${COLOR_DEF} $ "
}
PROMPT_COMMAND=__prompt

VAULT_DIR="${VAULT_DIR:-$HOME/agent-vault/vault}"
alias cdr='cd $REPO_DIR'
alias cdv='cd "$VAULT_DIR"'

# In a sandbox made by sbx-kit/create.sh, plain `cd` goes to the host's home folder.
if [ -n "$HOST_HOME" ]; then
    cd() {
        if [ $# -eq 0 ]; then builtin cd "$HOST_HOME"; else builtin cd "$@"; fi
    }
fi
