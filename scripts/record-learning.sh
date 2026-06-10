#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  record-learning.sh --repo DIR --source TEXT --lesson TEXT [--category TEXT] [--action TEXT] [--evidence TEXT]

Appends a small orchestration lesson to DIR/.codex-orchestration/learnings.md.
USAGE
}

repo=""
source=""
category="other"
lesson=""
action=""
evidence="none"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      repo="${2:?--repo requires a directory}"
      shift 2
      ;;
    --source)
      source="${2:?--source requires text}"
      shift 2
      ;;
    --category)
      category="${2:?--category requires text}"
      shift 2
      ;;
    --lesson)
      lesson="${2:?--lesson requires text}"
      shift 2
      ;;
    --action)
      action="${2:?--action requires text}"
      shift 2
      ;;
    --evidence)
      evidence="${2:?--evidence requires text}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "record-learning.sh: unknown argument: $1" >&2
      usage
      exit 64
      ;;
  esac
done

if [[ -z "$repo" || -z "$source" || -z "$lesson" ]]; then
  usage
  exit 64
fi

if [[ ! -d "$repo" ]]; then
  echo "record-learning.sh: repo directory does not exist: $repo" >&2
  exit 66
fi

mkdir -p "$repo/.codex-orchestration"
out="$repo/.codex-orchestration/learnings.md"
timestamp="$(date '+%Y-%m-%d %H:%M:%S %z')"

if [[ ! -f "$out" ]]; then
  cat > "$out" <<'HEADER'
# Codex Orchestration Learnings

Small lessons captured from real cmux/Codex orchestration runs. Promote repeated or global lessons into the cmux-codex-orchestration skill backlog.

HEADER
fi

{
  printf '## %s - %s\n' "$timestamp" "$source"
  printf -- '- category: %s\n' "$category"
  printf -- '- lesson: %s\n' "$lesson"
  if [[ -n "$action" ]]; then
    printf -- '- action: %s\n' "$action"
  else
    printf -- '- action: none\n'
  fi
  printf -- '- evidence: %s\n\n' "$evidence"
} >> "$out"

printf '%s\n' "$out"
