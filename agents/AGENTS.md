# Global rules

These apply to every coding agent on every one of Adam's machines (Macs and Linux servers). Source: `agents/AGENTS.md` in the dotfiles repo, which is public: never add secrets, hostnames or client names here.

# ~/Documents/projects
Only GitHub clones live directly in ~/Documents/projects. Never create files or folders at that top level.
- Clone a new repo here only when I ask for it.
- Worktrees: T3 Code makes its own in ~/.t3/worktrees; leave those where they are. If you create one yourself, put it inside the repo at <repo>/.claude/worktrees/<name>, never next to the repo.
- Plans, notes, evidence, screenshots: inside the repo they belong to, or in a temporary folder.
- Throwaway or test apps: in a temporary folder or ~/.t3/scratch.
- If a session starts with ~/Documents/projects itself as the working directory (cross-repo work), treat it as read-only: edit inside the individual repos and put everything else in a temporary folder.

# CLI installs
Never make `claude`, `codex` or another CLI on PATH run a copy bundled inside a desktop app (Claude.app, ChatGPT.app), whether through a wrapper script or a symlink. T3 Code can't update those copies. If a CLI is missing from PATH, install it the normal way (Claude Code: `curl -fsSL https://claude.ai/install.sh | bash`; Codex on a Mac: the `codex` cask in ~/dotfiles/Brewfile).

# Keys and secrets
- Never print, log or commit secret values.
- App keys live in each repo's gitignored .env files. `~/.local/bin/env-sync run` keeps them the same on every machine and runs daily. It only adds missing keys. To change an existing value, change it on every machine.
- Machine-wide keys are in `~/.config/secrets/env`. Load with `set -a; . ~/.config/secrets/env; set +a`.

# Cloud sandboxes (boat)
Lean on boat, a throwaway cloud Linux machine, whenever this machine is short on resources. Don't ask first, and don't wait for things to fail.
- Before any heavy job (install and build, full test suite, Docker build, large data job, several jobs at once), run `~/.local/bin/machine-pressure`. If it says `constrained`, run the job in boat with the `boat` skill.
- Move a job to boat as soon as it is killed, runs out of memory, or slows to a crawl here.
- Always use boat for untrusted code, even when this machine is idle.
- Keep on this machine: iOS, macOS and Xcode work, and jobs that need local databases, devices or .env secrets.
- Say in your reply when you used boat. Delete each sandbox when you are done, because it bills while it runs.
