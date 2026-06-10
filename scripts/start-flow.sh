#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage:
  start-flow.sh --repo DIR --slug SLUG --roles role1,role2 --task TEXT [--spawn|--dry-run]
  start-flow.sh --repo DIR --slug SLUG --roles role1,role2 --task-file FILE [--spawn|--dry-run]

Creates .codex-orchestration tracking and per-role prompt files. By default it prints
codex-worker commands. Use --spawn to launch visible workers when cmux is available.
USAGE
}

repo=""
slug=""
roles=""
task=""
task_file=""
spawn=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      repo="${2:?--repo requires a directory}"
      shift 2
      ;;
    --slug)
      slug="${2:?--slug requires a value}"
      shift 2
      ;;
    --roles)
      roles="${2:?--roles requires a comma-separated list}"
      shift 2
      ;;
    --task)
      task="${2:?--task requires text}"
      shift 2
      ;;
    --task-file)
      task_file="${2:?--task-file requires a file}"
      shift 2
      ;;
    --spawn)
      spawn=1
      shift
      ;;
    --dry-run)
      spawn=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "start-flow.sh: unknown argument: $1" >&2
      usage
      exit 64
      ;;
  esac
done

if [[ -z "$repo" || -z "$slug" || -z "$roles" ]]; then
  usage
  exit 64
fi
if [[ -n "$task" && -n "$task_file" ]]; then
  echo "start-flow.sh: use only one of --task or --task-file" >&2
  exit 64
fi
if [[ -z "$task" && -z "$task_file" ]]; then
  usage
  exit 64
fi
if [[ ! -d "$repo" ]]; then
  echo "start-flow.sh: repo does not exist: $repo" >&2
  exit 66
fi
if [[ -n "$task_file" && ! -f "$task_file" ]]; then
  echo "start-flow.sh: task file does not exist: $task_file" >&2
  exit 66
fi

skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
abs_repo="$(cd "$repo" && pwd)"
run_dir="$abs_repo/.codex-orchestration"
prompt_dir="$run_dir/prompts"
track="$run_dir/track.md"
mkdir -p "$prompt_dir"

if [[ -n "$task_file" ]]; then
  task_text="$(cat "$task_file")"
else
  task_text="$task"
fi

if [[ ! -f "$track" ]]; then
  cat > "$track" <<EOF
# Codex Orchestration Track

## Task
$task_text

## Plan
1. [pending] Spawn requested workers
2. [pending] Collect worker evidence
3. [pending] Verify result
4. [pending] Review result
5. [pending] Record learning

## Workers
| role | name | status | prompt | run_dir | notes |
| --- | --- | --- | --- | --- | --- |

## Evidence
- Commands:
- Verification:
- Reviewer:
- Open risks:

## Learning Capture
- See .codex-orchestration/learnings.md
EOF
fi

IFS=',' read -r -a role_list <<< "$roles"
printf 'track=%s\n' "$track"

for raw_role in "${role_list[@]}"; do
  role="$(printf '%s' "$raw_role" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -n "$role" ]] || continue
  prompt_file="$prompt_dir/$(date +%Y%m%d-%H%M%S)-$role-$slug.md"
  cat > "$prompt_file" <<EOF
You are Codex worker role: $role.

Work in: $abs_repo

Task:
$task_text

Requirements:
- Read .codex-orchestration/track.md before acting.
- Keep work scoped to this role.
- Report evidence, commands, files touched, and open risks.
- If you find an orchestration-process lesson, mention it clearly so it can be captured with scripts/record-learning.sh.
EOF

  printf '| %s | %s | pending | %s |  |  |\n' "$role" "$slug" "$prompt_file" >> "$track"
  cmd=(codex-worker "$role" --cwd "$abs_repo" --name "$slug-$role" --prompt-file "$prompt_file")
  printf 'worker[%s]=%q' "$role" "${cmd[0]}"
  for part in "${cmd[@]:1}"; do
    printf ' %q' "$part"
  done
  printf '\n'
  if [[ "$spawn" -eq 1 ]]; then
    "${cmd[@]}"
  fi
done

printf 'mode=%s\n' "$([[ "$spawn" -eq 1 ]] && printf spawn || printf dry-run)"
printf 'skill=%s\n' "$skill_dir"
