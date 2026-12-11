#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT_DIR/bin/manifest"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

fail() {
  printf 'not ok: %s\n' "$*" >&2
  exit 1
}

HOME_DIR="$TMP_DIR/home"
MANIFEST="$TMP_DIR/home.sha256"
mkdir -p "$HOME_DIR/docs" "$HOME_DIR/cache"
printf 'alpha\n' >"$HOME_DIR/a.txt"
printf 'beta\n' >"$HOME_DIR/docs/b.txt"
printf 'skip\n' >"$HOME_DIR/cache/old.log"

"$BIN" create --root "$HOME_DIR" --output "$MANIFEST" --exclude 'cache/*' >/dev/null
[[ -f "$MANIFEST" ]] || fail 'manifest was not created'
grep -q '  a.txt$' "$MANIFEST" || fail 'a.txt missing from manifest'
grep -q '  docs/b.txt$' "$MANIFEST" || fail 'docs/b.txt missing from manifest'
if grep -q 'cache/old.log' "$MANIFEST"; then
  fail 'excluded file appeared in manifest'
fi

"$BIN" verify --root "$HOME_DIR" --manifest "$MANIFEST" >/dev/null
printf 'changed\n' >>"$HOME_DIR/a.txt"
if "$BIN" verify --root "$HOME_DIR" --manifest "$MANIFEST" >/dev/null 2>&1; then
  fail 'changed file was not detected'
fi
printf 'alpha\n' >"$HOME_DIR/a.txt"

rm "$HOME_DIR/docs/b.txt"
if "$BIN" verify --root "$HOME_DIR" --manifest "$MANIFEST" >/dev/null 2>&1; then
  fail 'missing file was not detected'
fi

printf 'ok\n'
