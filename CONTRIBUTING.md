# Contributing

This project treats improvements as evidence-backed workflow changes.

## Choose The Right Path

| Situation | Path |
| --- | --- |
| You found confusing or broken orchestration behavior | Open a workflow bug issue |
| You have an idea but no tested patch | Open an improvement proposal issue |
| You have a concrete tested docs/script change | Open a pull request |
| The fix needs a new cmux or Codex API | Open or link an upstream issue |

## Improvement Ledger

Every durable change should map to an improvement id.

```bash
scripts/propose-improvement.sh --area "<area>" --title "<title>" --source "<source>" --evidence "<evidence>" --recommendation "<change>" --destination local
scripts/list-improvements.sh --format markdown
```

Put the `CCO-...` id in issues and PRs.

## Pull Requests

PRs should include:

- the ledger id
- before/after behavior
- changed files
- validation commands and output

Run the relevant checks before submitting:

```bash
scripts/test-improvement-ledger.sh
scripts/check-cw-flow.sh
python3 <skill-creator>/scripts/quick_validate.py .
```

If a check cannot run in your environment, include the exact blocker.
