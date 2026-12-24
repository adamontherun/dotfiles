#!/bin/sh
# Links the shared rules and skills into every coding agent on this machine.
# Works on macOS and Linux. Safe to re-run.
set -eu
here=$(cd "$(dirname "$0")" && pwd)

# Keep any different file or folder already there as <name>.bak.
link() {
    mkdir -p "$(dirname "$2")"
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        [ ! -e "$2.bak" ] || { echo "Both $2 and $2.bak exist. Move one away." >&2; exit 1; }
        mv "$2" "$2.bak"
        echo "Backed up $2 to $2.bak"
    fi
    ln -sfn "$1" "$2"
}

# OpenCode reads the Claude locations.
for rules in .claude/CLAUDE.md .codex/AGENTS.md .gemini/AGENTS.md; do
    link "$here/AGENTS.md" "$HOME/$rules"
done
for skill in "$here"/skills/*/; do
    skill=${skill%/}
    for dir in .claude/skills .agents/skills .gemini/config/skills; do
        link "$skill" "$HOME/$dir/${skill##*/}"
    done
done
link "$here/machine-pressure" "$HOME/.local/bin/machine-pressure"
link "$here/boat-test" "$HOME/.local/bin/boat-test"
link "$here/cloud-run" "$HOME/.local/bin/cloud-run"
# Keeps private boat scripts (.factory/) out of git in every repo.
link "$here/../config/git/ignore" "$HOME/.config/git/ignore"
