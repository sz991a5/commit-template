#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$1"
}

for script in "$ROOT/bin/install-commit-template.sh" "$ROOT/tests/run-tests.sh"; do
  bash -n "$script" || fail "syntax: $script"
done
pass "shell syntax"

mkdir -p "$TMP/home"
HOME="$TMP/home" "$ROOT/bin/install-commit-template.sh" --target "$TMP/home" --no-config
[ -f "$TMP/home/.gitmessage" ] || fail "template installed"
cmp -s "$ROOT/.gitmessage" "$TMP/home/.gitmessage" || fail "template matches"
pass "installs template"

HOME="$TMP/home" "$ROOT/bin/install-commit-template.sh" --target "$TMP/home" --no-config >/dev/null
[ -f "$TMP/home/.gitmessage" ] || fail "second install keeps template"
pass "idempotent copy"

HOME="$TMP/home" "$ROOT/bin/install-commit-template.sh" --target "$TMP/dry" --dry-run --no-config >/dev/null
[ ! -e "$TMP/dry/.gitmessage" ] || fail "dry-run does not write"
pass "dry-run is safe"

printf 'custom template\n' > "$TMP/home/.gitmessage"
HOME="$TMP/home" "$ROOT/bin/install-commit-template.sh" --target "$TMP/home" --no-config >/dev/null
compgen -G "$TMP/home/.gitmessage.bak.*" >/dev/null || fail "backup created"
pass "backs up existing template"

HOME="$TMP/home" "$ROOT/bin/install-commit-template.sh" --target "$TMP/home" --uninstall --no-config >/dev/null
[ ! -e "$TMP/home/.gitmessage" ] || fail "uninstall removes template"
pass "uninstall removes template"

printf 'all tests passed\n'
