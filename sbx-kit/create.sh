#!/usr/bin/env bash
# Create a Claude sandbox with the kit in this folder, then open a shell in it.
# Usage: create.sh NAME [PATH[:ro]...] [other sbx create flags]
# Mounts the folders in MOUNTS that exist under $HOME, plus any PATH given.
# The kit clones the branch this checkout is on; set REF to pick another.
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "usage: create.sh NAME [PATH[:ro]...] [sbx create flags]" >&2
    exit 1
fi

name=$1
shift
kit="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ref=${REF:-$(git -C "$kit" branch --show-current)}

MOUNTS=(wt repos agent-vault/vault .claude-sbx)
paths=()
for dir in "${MOUNTS[@]}"; do
    [ -d "$HOME/$dir" ] && paths+=("$HOME/$dir")
done

envs=(-e "HOST_HOME=$HOME")
[ -d "$HOME/.claude-sbx" ] && envs+=(-e "CLAUDE_CONFIG_DIR=$HOME/.claude-sbx")
[ -d "$HOME/repos" ] && envs+=(-e "REPO_DIR=$HOME/repos")
[ -d "$HOME/agent-vault/vault" ] && envs+=(-e "VAULT_DIR=$HOME/agent-vault/vault")

sbx create claude --name "$name" --kit "$kit" --kit-arg "ref=$ref" "${envs[@]}" "${paths[@]}" "$@"
[ -f "$HOME/.gitconfig" ] && sbx cp "$HOME/.gitconfig" "$name:/home/agent/.gitconfig"
exec sbx exec -it -w "$HOME" "$name" bash
