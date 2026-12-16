#!/usr/bin/env bash
# Run with bash; never builds a package or touches desktop files.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/update.sh"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export REPO=$work/package STATE=$work/state
mkdir -p "$REPO" "$STATE"
printf 'r2.g0123456789ab-1\n' > "$REPO/version"
printf '%040d\n' 0 > "$REPO/revision"
printf 'r1.g123456789abc-1\n' > "$STATE/version"
cat > "$REPO/setup" <<'EOF'
#!/usr/bin/env bash
set -eu
[[ $1 == apply-update && $2 == --skip-system && $3 == --restore ]]
if [[ ${4:-} == --dry-run ]]; then exit 0; fi
if [[ -f $STATE/blocked ]]; then exit 1; fi
cp "$REPO/version" "$STATE/version"
EOF
chmod +x "$REPO/setup"
say() { printf '%s\n' "$*"; }
section() { :; }
fail() { printf '%s\n' "$*" >&2; exit 1; }
python3() { fail 'pending apply must not check the network'; }

DRY=1 ARGS=(update --skip-system --restore --dry-run)
preview=$(packaged_update)
[[ $preview == *'previewed applying desktop files'* ]]
[[ $(<"$STATE/version") == r1.g123456789abc-1 ]]

DRY=0 ARGS=(--skip-system update --restore)
touch "$STATE/blocked"
if rejected=$(packaged_update 2>&1); then fail 'failed apply reported success'; fi
[[ $rejected == *'is installed, but desktop changes did not finish'* ]]
[[ $(<"$STATE/version") == r1.g123456789abc-1 ]]
rm "$STATE/blocked"
applied=$(packaged_update)
[[ $applied == *'no rebuild needed'* && $applied == *'applied desktop files'* ]]
[[ $(<"$STATE/version") == "$(<"$REPO/version")" ]]
