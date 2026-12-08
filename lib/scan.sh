# shellcheck shell=bash
# Directory scanning and manifest writing.

usage_create() {
  cat <<'USAGE'
Usage: manifest create [options]

Options:
  --root DIR        Directory to scan (default: $HOME)
  --output FILE     Manifest path (default: DIR/manifest.sha256)
  --exclude GLOB    Skip relative paths matching GLOB (repeatable)
  -h, --help        Show this help
USAGE
}

cmd_create() {
  local root="${HOME:-}"
  local output=''
  local excludes=()
  while (($# > 0)); do
    case "$1" in
      --root)
        [[ $# -ge 2 ]] || die 'missing value for --root'
        root=$2
        shift 2
        ;;
      --output|-o)
        [[ $# -ge 2 ]] || die 'missing value for --output'
        output=$2
        shift 2
        ;;
      --exclude|-x)
        [[ $# -ge 2 ]] || die 'missing value for --exclude'
        excludes+=("$2")
        shift 2
        ;;
      -h|--help)
        usage_create
        return 0
        ;;
      *)
        die "unknown create option: $1"
        ;;
    esac
  done

  [[ -n "$root" ]] || die 'root is required'
  root=$(normalize_root "$root")
  if [[ -z "$output" ]]; then
    output="$root/manifest.sha256"
  fi

  local tmp
  tmp=$(mktemp "${output}.tmp.XXXXXX") || die 'cannot create temporary file'
  : >"$tmp"

  local file rel digest
  while IFS= read -r -d '' file; do
    rel=${file#"$root"/}
    if ((${#excludes[@]} > 0)) && is_excluded "$rel" "${excludes[@]}"; then
      continue
    fi
    digest=$(hash_file "$file") || { rm -f "$tmp"; die "cannot hash: $rel"; }
    printf '%s  %s\n' "$digest" "$rel" >>"$tmp"
  done < <(find "$root" -type f ! -name 'manifest.sha256*' -print0 | LC_ALL=C sort -z)

  mv -- "$tmp" "$output"
  printf 'wrote %s\n' "$output"
}
