#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  write-prompt-file.sh --repo DIR --role ROLE --slug SLUG (--text TEXT | --file FILE)

Writes a prompt under DIR/.codex-orchestration/prompts/ and prints the file path plus the one-line delivery text.
USAGE
}

repo=""
role=""
slug=""
text=""
input_file=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      repo="${2:?--repo requires a directory}"
      shift 2
      ;;
    --role)
      role="${2:?--role requires a value}"
      shift 2
      ;;
    --slug)
      slug="${2:?--slug requires a value}"
      shift 2
      ;;
    --text)
      text="${2:?--text requires a value}"
      shift 2
      ;;
    --file)
      input_file="${2:?--file requires a path}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "write-prompt-file.sh: unknown argument: $1" >&2
      usage
      exit 64
      ;;
  esac
done

if [[ -z "$repo" || -z "$role" || -z "$slug" ]]; then
  usage
  exit 64
fi
if [[ -n "$text" && -n "$input_file" ]]; then
  echo "write-prompt-file.sh: use only one of --text or --file" >&2
  exit 64
fi
if [[ -z "$text" && -z "$input_file" ]]; then
  usage
  exit 64
fi
if [[ ! -d "$repo" ]]; then
  echo "write-prompt-file.sh: repo does not exist: $repo" >&2
  exit 66
fi
if [[ -n "$input_file" && ! -f "$input_file" ]]; then
  echo "write-prompt-file.sh: prompt file does not exist: $input_file" >&2
  exit 66
fi

safe_role="$(printf '%s' "$role" | tr -cs 'A-Za-z0-9._-' '-' | sed 's/^-//;s/-$//')"
safe_slug="$(printf '%s' "$slug" | tr -cs 'A-Za-z0-9._-' '-' | sed 's/^-//;s/-$//')"
stamp="$(date +%Y%m%d-%H%M%S)"
out_dir="$repo/.codex-orchestration/prompts"
mkdir -p "$out_dir"
out="$out_dir/$stamp-$safe_role-$safe_slug.md"

if [[ -n "$input_file" ]]; then
  cp "$input_file" "$out"
else
  printf '%s\n' "$text" > "$out"
fi

printf 'prompt_file=%s\n' "$out"
printf "delivery=Read the file at path '%s' in full and carry out its instructions.\n" "$out"
