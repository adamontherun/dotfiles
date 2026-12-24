#!/bin/sh
# Checks which machine cloud-run and boat-test choose. Uses a fake boat and hvn: starts nothing.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/repo" "$tmp/repo/scripts"
cat >"$tmp/bin/boat" <<'F'
#!/bin/sh
[ "$1" != limits ] || echo "{\"canStart\":true,\"starts\":{\"minute\":{\"remaining\":12},\"hour\":{\"remaining\":60},\"day\":{\"remaining\":${STARTS:-200}}},\"planIncluded\":{\"vmHoursRemaining\":${HOURS:-500},\"periodEnd\":\"2030-01-01T00:00:00Z\"}}"
F
printf '#!/bin/sh\nexit "${HVN:-0}"\n' >"$tmp/bin/hvn"
chmod +x "$tmp/bin/"*
PATH=$tmp/bin:$PATH
bad=0
expect() { # expect "<start of the answer>" [VAR=value] cloud-run arguments
    want=$1 && shift
    got=$(env "$@" 2>&1 || true)
    case $got in "$want"*) ;; *) echo "FAIL $*: wanted '$want', got '$got'" && bad=1 ;; esac
}
expect "boat default" "$here/cloud-run" --where
expect "heaven medium: Boat has 10 starts" STARTS=10 "$here/cloud-run" --where
expect "heaven medium: Boat's plan has 5 hours" HOURS=5 "$here/cloud-run" --where
expect "boat default: Boat's plan has 5 hours" HOURS=5 HVN=1 "$here/cloud-run" --where
expect "heaven large" "$here/cloud-run" --large --where
expect "boat default: only Heaven has 8 CPUs" HVN=1 "$here/cloud-run" --large --where
expect "heaven medium: --get" "$here/cloud-run" --get out --where
expect "cloud-run: --get needs Heaven" HVN=1 "$here/cloud-run" --get out --where
expect "cloud-run: --large and --get" "$here/cloud-run" --large --on boat --where

mkdir "$tmp/plain"
expect "cloud-run: $tmp/plain is not a git repository" "$here/cloud-run" --push "$tmp/plain" -- true

# boat-test: a part on the boat-large line gets --large, the others and "--" runs do not.
printf '#!/bin/sh\necho "$@"\n' >"$tmp/bin/cloud-run" && chmod +x "$tmp/bin/cloud-run"
cd "$tmp/repo" && git init -q
printf '# boat-parts: api e2e\n# boat-command: e2e -- <command>\n# boat-large: e2e\n' >scripts/boat-test.sh
expect "--large --part e2e" "$here/boat-test" e2e
expect "--part api" "$here/boat-test" api
expect "--part e2e" "$here/boat-test" e2e -- one spec
printf ': boat-large: all\n' >scripts/boat-test.sh
expect "--large --part all" "$here/boat-test"
[ $bad = 0 ] && echo "cloud-run and boat-test: all choices right"
exit $bad
