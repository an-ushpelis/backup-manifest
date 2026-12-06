# shellcheck shell=bash
# Shared helpers for manifest commands.

die() {
  printf 'manifest: %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "missing command: $1"
}

hash_file() {
  local file=$1
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -- "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -- "$file" | awk '{print $1}'
  else
    die 'need sha256sum or shasum'
  fi
}

normalize_root() {
  local root=$1
  [[ -d "$root" ]] || die "root not found: $root"
  (cd -- "$root" && pwd -P)
}

is_excluded() {
  local rel=$1
  shift
  local pattern
  for pattern in "$@"; do
    # shellcheck disable=SC2254
    case "$rel" in
      $pattern) return 0 ;;
    esac
  done
  return 1
}
