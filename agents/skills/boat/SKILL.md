---
name: boat
description: Run work in a throwaway cloud Linux machine with the boat CLI. Use it without asking whenever this machine is short on memory, CPU or disk, before heavy builds, full test suites, Docker builds or parallel jobs (run machine-pressure first), when a local job is killed, runs out of memory or crawls, for untrusted code, clean Linux runs and preview links, and whenever the user mentions boat, a cloud sandbox or a cloud VM. Not for iOS, macOS or Xcode work.
---

# boat

Cloud Ubuntu machines (root, Docker, public URLs), billed per second while they run.

## When to use it

Run `~/.local/bin/machine-pressure` before a heavy job. It prints `ok` or `constrained: <why>`.

- `constrained`: run the job in boat. Don't ask first.
- `ok`: run it here, unless it is untrusted code or needs a clean Linux machine.
- A local job was killed, ran out of memory or crawls: move it to boat, whatever the check says.
- The job needs `.env` secrets, a local database or a device: keep it here and run fewer things at once. Ask before you send a secret to a sandbox.

## Rules

- Pass `--no-env` on `boat new` and `boat run`, so secrets stored in the boat account stay out. Drop it only when the user asks.
- `boat push` and `--push` skip gitignored files such as `.env` only inside a git repository. In any other folder they send everything: check for secrets first.
- Delete what you create: `boat delete <id> --yes`. Never stop or delete a sandbox you did not create.
- Ask the user before `--no-auto-stop`, a `--ttl` above 7200, a size above `default`, more than 2 sandboxes at once, `--public` URLs, or anything under `boat billing` or `boat wallet`.
- Always pass the sandbox id. `current` does not work in agent shells.
- Prices and limits: run `boat limits`. Never quote them from memory.

## One command, then gone (prefer this)

```bash
boat run --no-env --push . -- bash -lc 'npm ci && npm test'
```

Copies the folder, streams the output, deletes the sandbox, and exits with the command's exit code.

## A sandbox you keep using

```bash
id=$(boat new --no-env --ttl 3600 --json | jq -r 'select(.event=="ready") | .id')
boat push "$id" .                                      # to /home/user/<folder name>
boat exec "$id" --cwd <folder name> --timeout 0 "npm test"   # default timeout is 30 s
boat exec "$id" --detach "npm run dev"                 # servers
boat host "$id" 3000                                   # link with a token; anyone with the link can open it
boat scp "$id":path/to/file ./file                     # copy results back
boat delete "$id" --yes
```

`--ttl` counts from the start and is not an idle timer. Extend with `boat extend "$id" --hours 1`. `boat stop "$id"` keeps the disk for at least 14 days; `boat resume "$id"` brings it back.

## When it fails

- Not signed in (don't export the key: the CLI then skips saving it): `(. ~/.config/secrets/env; printf '%s' "$BOAT_API_KEY" | boat login --key-stdin)`
- `limit_reached`, `rate_limited` or `trial_compute_limit_reached`: delete your own finished sandboxes and retry once. Otherwise run the job here, one at a time, and tell the user.
- Anything else: `boat <command> --help`, or the docs index at https://docs.boat.dev/llms.txt (add `.md` to any page URL).
