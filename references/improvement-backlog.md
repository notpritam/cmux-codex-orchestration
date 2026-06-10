# Improvement Backlog

The canonical backlog is `references/improvements.jsonl`. This markdown file is only the readable summary.

Use:

```bash
scripts/list-improvements.sh --format markdown
scripts/propose-improvement.sh --area "<area>" --title "<title>" --source "<source>" --evidence "<evidence>" --recommendation "<change>" --destination local
scripts/promote-improvement.sh --id CCO-... --status accepted --evidence "<reason>"
```

## Status Model

| Status | Meaning |
| --- | --- |
| `proposed` | Raw user or agent idea. Needs triage. |
| `accepted` | Worth doing in this skill or local wrappers. |
| `done` | Integrated and verified. |
| `deferred` | Valid, but later or blocked. |
| `external` | Belongs in a public issue or upstream cmux/Codex change. |
| `rejected` | Intentionally not adopted, with evidence. |

## Current Classification

The initial backlog has been closed into the JSONL ledger:

- local deterministic ledger and community flow: `done`
- prompt-file helper: `done`
- preflight capability checks: `accepted` with partial implementation
- cmux events watcher: `accepted`
- parser hardening: `accepted`
- reviewer loop wrapper: `accepted`
- native codex-teams result/session API: `external`
- tab pin/color metadata: `deferred`

Do not add new prose items here. Add them to `improvements.jsonl` through the scripts.
