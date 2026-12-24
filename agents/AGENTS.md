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
Boat is a throwaway cloud Linux machine for heavy work that this machine has no room for. Use it through the `boat` skill, without asking first. Its commands `boat-test` and `cloud-run` pick the provider, Boat or Heaven: do not choose one yourself.
- Normal job: `boat-test` (this repo's tests) or `cloud-run --push . -- <command>`. Resource-heavy job (a full browser suite, several browser runs at once, video rendering, other work that keeps many CPUs busy): add `--large` for 8 CPUs and 16 GB. `boat-test` adds it by itself where the repo's script asks for it. `--get <path>` brings a result file back.
- Right before a heavy job (browser or integration tests, a full test suite, a Docker or production build, a large data job), run `~/.local/bin/machine-pressure`. `ok`: run it here. `constrained`: use boat. `ok, except ...`: use boat for the jobs it names. If the repo has its own boat command, use that.
- Look ahead: `ok` covers one heavy job. If you will run several at once, keep one here and send the others to boat. Also use boat when another thread is already using this repo's local test stack here.
- Never start one to answer a question, read or edit code, or run lint, a type check or a few unit tests. Do those here.
- Move a job to boat as soon as it is killed, runs out of memory, or slows to a crawl here.
- Always use boat for untrusted code, even when this machine is idle.
- Keep on this machine: iOS, macOS and Xcode work, and jobs that need devices, .env secrets, or a local database whose data matters.
- Say in your reply when you used boat, and which provider ran it. Delete each sandbox as soon as its job ends, because it bills while it runs. Settling a thread or merging a PR does not delete it.
