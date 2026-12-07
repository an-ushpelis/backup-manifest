# shellcheck shell=bash
# Manifest verification helpers.

usage_verify() {
  cat <<'USAGE'
Usage: manifest verify [options]

Options:
  --root DIR        Directory to verify (default: $HOME)
  --manifest FILE   Manifest path (default: DIR/manifest.sha256)
  -h, --help        Show this help
USAGE
}

cmd_verify() {
  local root="${HOME:-}"
  local manifest=''
  while (($# > 0)); do
    case "$1" in
      --root)
        [[ $# -ge 2 ]] || die 'missing value for --root'
        root=$2
        shift 2
        ;;
      --manifest|-m)
        [[ $# -ge 2 ]] || die 'missing value for --manifest'
        manifest=$2
        shift 2
        ;;
      -h|--help)
        usage_verify
        return 0
        ;;
      *)
        die "unknown verify option: $1"
        ;;
    esac
  done

  [[ -n "$root" ]] || die 'root is required'
  root=$(normalize_root "$root")
  if [[ -z "$manifest" ]]; then
    manifest="$root/manifest.sha256"
  fi
  [[ -f "$manifest" ]] || die "manifest not found: $manifest"

  local checked=0 failures=0 line digest rel actual
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" ]] && continue
    digest=${line%% *}
    rel=${line#*  }
    if [[ ! -f "$root/$rel" ]]; then
      printf 'missing %s\n' "$rel" >&2
      failures=$((failures + 1))
      continue
    fi
    actual=$(hash_file "$root/$rel") || die "cannot hash: $rel"
    if [[ "$actual" != "$digest" ]]; then
      printf 'changed %s\n' "$rel" >&2
      failures=$((failures + 1))
    fi
    checked=$((checked + 1))
  done <"$manifest"

  printf 'checked %d file(s)\n' "$checked"
  if ((failures > 0)); then
    printf '%d problem(s)\n' "$failures" >&2
    return 1
  fi
  return 0
}
