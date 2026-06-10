# Current Flow

Read this when setting up, using, or changing the `cw`/cmux/Codex worker flow.

## Entry Points

| Command | Current meaning |
| --- | --- |
| `cw` | Alias to `claude-codex-orchestrator`; starts Claude teams mode with a Codex-first system prompt. |
| `cx` | Alias to `cmux codex-teams --profile cx --search --dangerously-bypass-approvals-and-sandbox`. |
| `codex-worker` | Worker launcher used by the orchestrator and by agents that want visible Codex tabs directly. |
| `cmr` | Alias to `cmux restore-session`; restores only the most recent saved cmux session. |

Local files:

```text
~/.zshrc
~/.local/bin/claude-codex-orchestrator
~/.local/bin/codex-worker
~/.claude/codex-orchestrator/system-prompt.md
~/.claude/skills/orchestrator/scripts/orch-spawn.sh
~/.claude/skills/orchestrator/scripts/orch-await.sh
~/.claude/skills/orchestrator/scripts/orch-send.sh
```

## What `cw` Does

`cw` launches:

```bash
cmux claude-teams \
  --effort max \
  --dangerously-skip-permissions \
  --permission-mode bypassPermissions \
  --append-system-prompt "$(cat ~/.claude/codex-orchestrator/system-prompt.md)"
```

The injected system prompt tells Claude to act as a Codex-first orchestrator:

- Claude decides, decomposes, monitors, and summarizes.
- Meaningful project work should be routed to Codex workers.
- Lightweight read-only checks and orchestration glue may stay in Claude.
- A separate Codex reviewer is required before implementation work is called complete.

## What `codex-worker` Does

Visible tab mode is the default when cmux is available:

```bash
codex-worker builder --cwd "$PWD" --name "short-slug" -- "Task text"
```

It creates a run directory under:

```text
~/.claude/codex-orchestrator/logs/<timestamp>-<name>/
```

The run directory contains:

```text
task.md
target_ref
status
session_id
output.log              # headless mode only
last-message.md         # headless mode only
```

In tab mode it:

1. Resolves the current cmux workspace.
2. Opens a current-workspace terminal surface using `orch-spawn.sh`.
3. Renames the tab to `cw:<role>:<slug>`.
4. Starts `cmux codex-teams --profile cx --search --dangerously-bypass-approvals-and-sandbox -C <cwd> --no-alt-screen`.
5. Waits for the Codex input row.
6. Sends one line instructing Codex to read the generated `task.md`.
7. Prints `await_command`, `read_command`, and `close_command`.

Headless mode:

```bash
codex-worker builder --headless --cwd "$PWD" --name "short-slug" -- "Task text"
```

This runs:

```bash
codex --profile cx --search exec --dangerously-bypass-approvals-and-sandbox -C "$PWD" -o last-message.md -
```

Use headless mode when outside cmux, for fast probes, or when visible TUI delivery is broken.

## Prompt Delivery Rules

Agent TUIs submit on newline. Do not send rich multiline prompts directly with `cmux send`.

For any multiline or long prompt:

1. Write it to a file in the run directory or `.codex-orchestration/prompts/`.
2. Send one line: `Read <absolute-path> in full and do exactly what it says.`

`codex-worker` already follows this pattern for its generated `task.md`.

## Monitoring

Use the commands printed by `codex-worker`.

Common pattern:

```bash
~/.claude/skills/orchestrator/scripts/orch-await.sh "$(cat <run_dir>/target_ref)" 900 5
cmux read-screen --workspace <workspace> --surface <surface> --scrollback --lines 400
```

Screen reads are heuristic. Before treating `needs_input` as a real blocker, inspect the visible screen.

### Headless completion

For `--headless` workers there is no screen to read. `run_dir/status` holds the literal mode string `headless` at spawn and is overwritten with the numeric **exit code** only on completion; `last-message.md` appears only after the worker finishes. Wait until `status` matches `^[0-9]+$` (or the spawned pid exits) — never treat `status != running` as done. (`CCO-C94F4705D7`)

## Closing Tabs

Prefer the printed `close_command`.

```bash
codex-worker --close "<workspace-or-uuid> <surface-or-uuid>"
```

This routes to:

```bash
cmux close-surface --json --workspace <workspace> --surface <surface>
```

Do not rely on control keys to close agent TUIs; they may be intercepted.

## Aborting Or Replacing A Worker

To swap a running worker (e.g. it was spawned in the wrong mode), stop its process tree and revert only what it touched:

```bash
pkill -P <pid>; kill <pid>                    # stop the worker subshell + its codex/claude child
git checkout -- <files that worker changed>   # diff its changed set against the PRE-task dirty set first
```

Never `git checkout`/`reset` files that were already dirty before the task — that clobbers unrelated user work. Then respawn correctly (e.g. omit `--headless`). (`CCO-465CB0EAE6`)

## Known Constraints

- Tab mode does not currently expose a durable Codex session id at spawn time.
- Tab results are captured through `cmux read-screen`; there is no public final-result API for `codex-teams` yet.
- `cmux events` exists and can improve monitoring, but it has not replaced screen-read completion in this flow.
- No-`jq` JSON parsing has had edge cases. Prefer `jq` when available and test fallback paths if changing parser code.
- The separate `orchestrator` skill is for Claude-vs-Codex comparison, not this Codex-first worker flow.
