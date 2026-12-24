---
name: boat
description: Run work in a throwaway cloud Linux machine on Boat or Heaven; cloud-run and boat-test pick the provider. Use it, without asking, for heavy jobs (browser or integration tests, full test suites, Docker or production builds, large data jobs) when machine-pressure says constrained or several must run at once, when a local job is killed, runs out of memory or crawls, for untrusted code, clean Linux runs and preview links, and whenever the user mentions boat, Heaven, hvn, a cloud sandbox or a cloud VM. Not when this machine has room, not for questions, code reading, edits, lint or a few unit tests, and not for iOS, macOS or Xcode work.
---

# boat

Cloud Ubuntu machines (root, Docker, public URLs), billed per second while they run. There are two providers, and "use boat" below means either one.

## Which provider

Do not choose one yourself. `boat-test` and `cloud-run` do, and print their choice first:

- **Boat** first (4 CPUs, 8 GB): its plan is a fixed monthly fee, so use it up.
- **Heaven**, same size, paid by the second, when the plan's hours or starts are nearly gone or Boat does not answer.
- **`--large`** (8 CPUs, 16 GB) for resource-heavy jobs: a full browser suite, several browser runs at once, video rendering, other work that keeps many CPUs busy, or a job that was killed for memory. Use it without asking. It runs on Heaven, because our Boat plan does not have the size. `boat-test` adds it by itself for the parts named in the script's `boat-large` line. It does not help a suite that runs one test at a time or mostly waits.

`cloud-run --where` shows the choice without starting anything. `--on boat` or `--on heaven` forces one: only to repeat a run where a failure happened, or when the user names it.

## When to use it

- **Heavy jobs** (browser or integration tests, a full test suite, a Docker or production build, a large data job): run `~/.local/bin/machine-pressure` right before you start. `ok` means run it here; `constrained: <why>` means use boat; `ok, except integration and browser tests` (a slow machine) means use boat for those, and for a full suite that includes them. Run it again for each new heavy job, because other threads share this machine.
- **Look ahead:** `ok` means room for one heavy job. For several at once, keep one here and send the others to boat. If another thread is using this repo's local test stack (`docker ps`), use boat too: both would share its ports and data.
- **Always boat:** untrusted code.
- **Never boat:** questions, reading or editing code, lint, type checks, a few unit tests. Do those here.
- **A local job was killed, ran out of memory or crawls:** move it to boat, whatever the check says.
- **Keep here:** jobs that need `.env` secrets, a device, or a local database whose data matters. A test database that starts empty (such as a local Supabase stack with fake providers) can go to boat with its tests. Ask before you send a secret to a sandbox.

## Rules

- Pass `--no-env` on `boat new` and `boat run`, so secrets stored in the boat account stay out. Drop it only when the user asks.
- `boat push` and `boat run --push` skip gitignored files such as `.env` only inside a git repository. In any other folder they send everything: check for secrets first. `cloud-run --push` refuses such a folder.
- Delete what you create: `boat delete <id> --yes`. Never stop or delete a sandbox you did not create.
- Ask the user before `--no-auto-stop`, a `--ttl` above 7200, a Boat size above `default`, more than 4 sandboxes at once for one thread, `--public` URLs, adding credit on Heaven, or anything under `boat billing` or `boat wallet`.
- Before a batch the user approved (5 or more starts), run `boat limits`. Every thread on every machine shares the hourly and daily start limits, so use at most half of the starts that remain and spread the rest over later batches.
- Always pass the sandbox id. `current` does not work in agent shells.
- Prices and limits: run `boat limits`. Never quote them from memory.

## One command, then gone (prefer this)

In a repo with no boat script, such as a new project, go straight to `cloud-run` below. It needs nothing in the repo except git.

In a repo with tests, run `~/.local/bin/boat-test` first. It finds the repo's own boat script, checked in or kept out of git, and works from a worktree. If the script lists parts, it runs each part on its own machine at the same time and fails if any part fails; `boat-test <part>` runs one. To run only some tests on a machine that is set up (chosen specs, a repeat of one test), use `boat-test -- <command>`, or `boat-test <part> -- <command>` where the script says so in its `# boat-command:` line; never copy the setup lines out of the script. In a T3 thread that will run the same repo's tests several times (a fix-and-rerun loop, a flaky-test hunt), use `boat-test --keep`: the thread keeps its machine between runs (one per part), so installs, images and build caches are already there. Each run sends the current tree, removes files deleted here, and first stops what the last run left running. Run `boat-test --done` when the thread has finished; otherwise the machine is erased 2 hours after its last run, and it bills until then. A kept machine also carries database rows, caches and files the tests wrote from one run to the next, which can cause or hide a failure, so confirm a surprising result with a plain `boat-test`. A fresh machine per run stays the default. If it says there is none and the tests need more than an install, add one (see "Set up a repo").

```bash
cloud-run --push . -- bash -lc 'npm ci && npm test'
```

Copies the files git does not ignore, streams the output, deletes the sandbox, and exits with the command's exit code. Use it in place of `boat run`, which never falls over to Heaven.

To get a result back (a rendered video, a report, a build), name the file or folder. It lands in the same place here, also when the command failed:

```bash
cloud-run --large --get out/video.mp4 --push . -- bash -c '<install what it needs> && <render to out/video.mp4>'
```

Heaven has no Chrome or ffmpeg, so install them in the command.

## Set up a repo

Setup lives in the repo, so it is reviewed, versioned and the same for every agent. Setup scripts in the boat dashboard do not run with `--no-env`. In a repo where the user does not want it checked in (team repos: ask if unsure), put the script at `.factory/boat-test.sh` in the main checkout instead, skip steps 2 and 3, and copy it to the other machines that have the repo. `.factory/` is globally gitignored.

1. `scripts/boat-test.sh`: installs what the sandbox lacks, starts the local stack, runs the suites. It exits non-zero if any suite failed, and refuses to run outside `/home/user`. For a run over about 15 minutes, split it into parts that need nothing from each other (CI's separate jobs are a good guide): add a line `# boat-parts: integration e2e` near the top and take the part name as `$1`, with no argument meaning all parts in turn. Also take `--` and a command: after the setup and with the local stack up, run that command in place of the suites and exit with its status, and say how to call it in a line `# boat-command: -- <command>` near the top. If the repo allows no comments in shell files, start the marker lines with `:` instead of `#` and keep them to plain words (`: boat-parts: integration e2e`, `: boat-command`).
   If a part is a full browser suite that runs tests in parallel, add `# boat-large: e2e` near the top with the names of those parts (`# boat-large: all` in a script without parts).
2. A `test:boat` script: `boat-test`.
3. One line in the repo's `AGENTS.md` that says to use it for full runs when `machine-pressure` says `constrained`.

Copy the steps and tool versions from the repo's CI workflow. Both providers have Node, pnpm, uv and Docker. Only Boat has bun, Deno and Chrome, so install those in the script if it needs them, and check a new script on both (`cloud-run --on heaven --push . -- bash scripts/boat-test.sh`). Not on either: the Supabase CLI and Playwright's browsers. Wait for Docker first: `until docker info >/dev/null 2>&1; do sleep 1; done`. `psql` is missing too (`apt-get install postgresql-client`), containers cannot reach servers on the host until you run `sudo ufw allow from 172.16.0.0/12`, and the pushed folder has no `.git` (`git init -q && git add -A` if a test needs it). Use only local services and fake keys: if a suite needs a real secret, leave it out and say so.

## Watch a long run

Run it in the background with its output in a log file. The first lines give the sandbox id. Then sample it:

```bash
boat exec "$id" "uptime; free -m; df -h / | tail -1" | jq -r .stdout
```

On Heaven: `hvn sandbox exec "$id" -- 'uptime; free -m; df -h / | tail -1'`.

Tell the user when setup is done, when the tests finish, and what it cost (`cloud-run` prints it, or `boat usage "$id"`). If memory runs out, use `--large`.

## When a sandbox goes away

It is not tied to a thread, branch or PR: settling or merging does nothing to it.

- `boat run` deletes it when the command ends, passes or fails, and when the `boat` process gets a normal stop signal. Stop the `boat` process itself: stopping only a wrapper such as `pnpm` leaves it running.
- If `boat run` is killed outright or this machine crashes, boat deletes the sandbox by itself within about 15 minutes. While `boat run` is alive it keeps moving that deadline, so long jobs are not cut off.
- `cloud-run` on Heaven deletes its machine the same way. If it is killed outright, Heaven stops the machine within 3 hours but keeps its disk, so delete it: `hvn sandbox list --state running,stopped`, then `hvn sandbox delete <id>`, only for an ID your own run printed.
- `boat new --no-snapshots` sandboxes stay until you delete them, and are erased when their `--ttl` runs out. Without `--no-snapshots` they stop instead, and the disk is kept.

Before you finish, run `boat list` and delete any sandbox you created that is still there. The `thread` label shows which T3 thread made a `boat new` sandbox. Every agent on every machine shares one account, so the list also shows other agents' sandboxes, and they count toward the same limit. `boat history <id>` shows what ran in one: if it is not your command, leave it alone.

## A sandbox you keep using

```bash
id=$(boat new --no-env --no-snapshots --ttl 3600 --label "thread=${T3CODE_THREAD_ID:-none}" --json | jq -r 'select(.event=="ready") | .id')
boat push "$id" .                                      # to /home/user/<folder name>
boat exec "$id" --cwd <folder name> --timeout 0 "npm test"   # default timeout is 30 s
boat exec "$id" --detach "npm run dev"                 # servers
boat host "$id" 3000                                   # link with a token; anyone with the link can open it
boat scp "$id":path/to/file ./file                     # copy results back
boat delete "$id" --yes
```

`--ttl` counts from the start and is not an idle timer: copy results back before it runs out, or extend with `boat extend "$id" --hours 1`. If Boat has no starts left, use Heaven. Commands run as root in `/work`, and `hvn sandbox upload` sends everything, `.env` files included, so send a git archive:

```bash
id=$(hvn sandbox create medium --quiet --seconds 3600)     # an unknown size becomes the machine's name: only small, medium, large
git archive --format=tar.gz -o /tmp/in.tgz HEAD && hvn sandbox upload "$id" /work/in.tgz /tmp/in.tgz
hvn sandbox exec "$id" --timeout 20m -- 'tar xzf in.tgz && npm ci'     # waits 60 s without --timeout; output comes at the end
hvn sandbox exec "$id" --detach -- 'npm run dev'           # servers
hvn sandbox preview "$id" 3000                             # private link, for people signed in to our Heaven project
hvn sandbox delete "$id"
```

To pause a Boat sandbox and come back later, leave out `--no-snapshots`: `boat stop "$id"` then keeps the disk for at least 14 days, and `boat resume "$id"` brings it back.

## When it fails

- Not signed in (don't export the key: the CLI then skips saving it): `(. ~/.config/secrets/env; printf '%s' "$BOAT_API_KEY" | boat login --key-stdin)`
- Heaven not signed in: `(. ~/.config/secrets/env; printf '%s' "$HEAVEN_API_KEY" | hvn auth login --key-stdin)`. `hvn` missing: `npm install -g @heavendotdev/cli@2026.12.18`, the version `cloud-run` was tested with.
- `limit_reached`, `rate_limited` or `trial_compute_limit_reached`: delete your own finished sandboxes and use `cloud-run` or `boat-test`, which move to Heaven. If Heaven is full too, run the job here, one at a time, and tell the user.
- Anything else: `boat <command> --help`, or the docs index at https://docs.boat.dev/llms.txt (add `.md` to any page URL).
