---
name: cmux-codex-orchestration
description: Use when running or setting up the user's cw, cx, cmux, codex-worker, Claude orchestrator, visible Codex worker tabs, reviewer loop, orchestration tracking, or self-learning workflow for agent teams.
---

# Cmux Codex Orchestration

Use the local `cw`/`codex-worker` stack to run Codex-first work in cmux with visible worker tabs, durable tracking, review, and learning capture. This skill is for agents setting up, using, debugging, or improving that flow.

## Decision

| Need | Use |
| --- | --- |
| Start full Claude-as-orchestrator mode | `cw` |
| Spawn one visible Codex worker tab from the current session | `codex-worker <role> --cwd "$PWD" --name "<slug>" -- "<task>"` |
| Run a worker without cmux visibility | `codex-worker <role> --headless --cwd "$PWD" --name "<slug>" -- "<task>"` |
| Open raw Codex teams manually | `cx` |
| Compare Claude and Codex side by side | Use the separate `orchestrator` skill |
| Validate setup before relying on the flow | `scripts/check-cw-flow.sh` |
| Capture lessons from a run | `scripts/record-learning.sh` |
| Propose or triage flow improvements | `scripts/propose-improvement.sh`, `scripts/list-improvements.sh`, `scripts/promote-improvement.sh` |
| Prepare a long worker prompt safely | `scripts/write-prompt-file.sh` |
| Start a tracked multi-worker flow | `scripts/start-flow.sh --repo "$PWD" --slug "<slug>" --roles researcher,reviewer --task "<task>" --spawn` |

Prefer visible cmux tabs for substantive work so the user can inspect the team. Use `--headless` only for escape hatches, quick probes, or environments outside cmux.

**Do not hand-roll an "inside cmux?" check before spawning.** `codex-worker` already auto-detects cmux (via `CMUX_WORKSPACE_ID` / `cmux current-workspace --json`) and selects tab mode — so just omit `--headless`. There are **no** `CMUX_WORKSPACE` or `CMUX` env vars; testing those names returns empty and yields a false "outside cmux", causing a needless headless run. The real in-cmux signals are `CMUX_WORKSPACE_ID` (a bare UUID), `CMUX_SURFACE_ID`, and `cmux current-workspace` (prints `workspace:N`).

## Core Workflow

1. Read `references/current-flow.md` before editing launcher, cmux, or worker behavior.
2. Create or update `.codex-orchestration/track.md` in the target workspace before spawning workers.
3. Decompose the task into roles such as `researcher`, `builder`, `fixer`, `verifier`, and `reviewer`.
4. Spawn workers with `codex-worker`; keep tab names short and searchable: `cw:<role>:<slug>`.
5. For multiline prompts, write the prompt to a file and send workers a one-line instruction to read it.
6. Monitor tab workers with the printed `await_command` and inspect with the printed `read_command`.
7. Before marking implementation complete, spawn a separate `reviewer` worker and resolve or explicitly report its findings.
8. Record verification evidence, then **close every finished worker tab** with its printed `close_command` (`codex-worker --close "<workspace> <surface>"`). This is a mandatory end-of-run step once the reviewer has passed and any fixes are merged — keep a tab open only when the user explicitly asks to inspect it.
9. Run the learning capture step from `references/learning-loop.md`.

For quick starts, use `scripts/start-flow.sh`. It creates `.codex-orchestration/track.md`, writes role prompt files, and either prints or launches the `codex-worker` commands.

## Tracking And Commits

Use `references/commit-flow.md` for the task ledger, worker prompt records, verification evidence, reviewer loop, and commit or PR structure.

If the target workspace is not a git repo, still keep `.codex-orchestration/track.md`; skip commit commands and state that the workspace has no repo root.

## Self-Learning Loop

Every orchestration run should leave behind a small lesson entry when anything surprising happened: prompt delivery issues, cmux ref parsing, stale docs, watcher false positives, worker confusion, missing verification, or a better role split.

Use:

```bash
<skill>/scripts/record-learning.sh --repo "$PWD" --source "<run-or-task>" --category "<area>" --lesson "<what changed>" --action "<what future agents should do>"
```

Promote repeated or flow-level lessons into `references/improvement-backlog.md`. Do not rewrite stable skill guidance from one noisy run; collect evidence first.

For deterministic improvement tracking, use:

```bash
<skill>/scripts/propose-improvement.sh --area "<area>" --title "<title>" --source "<source>" --evidence "<evidence>" --recommendation "<change>" --destination local
<skill>/scripts/list-improvements.sh --format markdown
<skill>/scripts/promote-improvement.sh --id CCO-... --status accepted --evidence "<why>"
```

The canonical ledger is `references/improvements.jsonl`. Raw learnings stay repo-local; promoted improvements go into the ledger.

## Common Mistakes

| Mistake | Correction |
| --- | --- |
| Forcing `--headless` from a hand-rolled "inside cmux?" check | `CMUX_WORKSPACE`/`CMUX` are **not** real env vars (always empty → false negative). Omit `--headless` and let `codex-worker` auto-detect cmux (`CMUX_WORKSPACE_ID` / `cmux current-workspace`) and pick a visible tab. Reserve `--headless` for non-cmux shells/probes. |
| Using `cmux new-workspace` for worker tabs by default | Use current-workspace tabs via `codex-worker` or `cmux new-surface --workspace`. |
| Sending multiline prompts directly into a TUI | Store the prompt in a file and send one line pointing at it. |
| Assuming tab mode writes `last-message.md` | Tab mode is screen-based; use the printed `read_command`. |
| Closing tabs with control keys | Use `codex-worker --close "<target-ref>"` or `cmux close-surface`. |
| Leaving finished worker tabs open by default | After the reviewer passes and evidence is recorded, close each worker tab with its printed `close_command`; keep one open only on explicit user request. (ledger `CCO-FB4E8C2DD6`) |
| Treating worker success as verification | Read outputs, run checks, and use a separate reviewer before completion. |
| Letting learnings live only in chat | Append them to `.codex-orchestration/learnings.md` and promote stable patterns. |
| Letting the backlog drift as prose | Add each improvement to `references/improvements.jsonl` and update status with evidence. |
| Asking contributors for a PR before scope is clear | Open a GitHub issue first; use PRs for concrete, tested changes. |

## References

- `references/current-flow.md`: current launcher paths, commands, modes, and known constraints.
- `references/commit-flow.md`: task tracking, reviewer loop, verification, commit, and PR structure.
- `references/learning-loop.md`: self-learning process and promotion rules.
- `references/improvement-backlog.md`: known improvements to prioritize later.
- `references/improvements.jsonl`: deterministic improvement ledger.
- `references/community-flow.md`: issue and PR flow for public/community contributions.
