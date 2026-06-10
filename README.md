# cmux Codex Orchestration

Reusable skill and helper scripts for running Codex-first work in visible `cmux` tabs through the local `cw` / `codex-worker` flow.

## What This Is

- `SKILL.md`: the agent-facing workflow.
- `scripts/start-flow.sh`: short command to create a tracked run and spawn or print worker commands.
- `scripts/improvements.py`: deterministic improvement ledger CLI.
- `references/improvements.jsonl`: canonical backlog with statuses.
- `.github/`: issue forms and PR template for a future public/community repo.
- `SECURITY.md`: redaction and private-reporting guidance for public issues.

## Quick Start

```bash
scripts/check-cw-flow.sh
scripts/start-flow.sh --repo "$PWD" --slug audit --roles researcher,reviewer --task "Audit this repo and report risks." --dry-run
```

To launch visible workers instead of printing commands:

```bash
scripts/start-flow.sh --repo "$PWD" --slug audit --roles researcher,reviewer --task "Audit this repo and report risks." --spawn
```

## Important Runtime Rule

This skill does not grant or restrict tools. Runtime behavior comes from how the agent is launched:

- `cw` starts Claude in cmux with the Codex-first orchestration prompt.
- `codex-worker` opens visible Codex worker tabs when cmux is available.
- The skill documents and automates the flow; it does not replace the launcher.

## Improvements

```bash
scripts/propose-improvement.sh --area setup --title "Example" --source "run" --evidence "path or command" --recommendation "what should change" --destination local
scripts/list-improvements.sh --format markdown
scripts/promote-improvement.sh --id CCO-... --status accepted --evidence "why"
```

See `CONTRIBUTING.md` and `references/community-flow.md` for issue/PR guidance.

Before accepting broad public contributions, choose a `LICENSE` explicitly and enable GitHub private vulnerability reporting if security-sensitive workflow evidence may be submitted.
