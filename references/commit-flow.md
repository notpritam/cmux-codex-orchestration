# Commit Flow

Use this to make orchestration runs repeatable and auditable.

## Task Ledger

Create or update:

```text
.codex-orchestration/track.md
```

Minimum structure:

```markdown
# Codex Orchestration Track

## Task
<user request, exact constraints, target repo, do-not-touch boundaries>

## Plan
1. [pending] Recon
2. [pending] Worker role(s)
3. [pending] Verification
4. [pending] Reviewer
5. [pending] Final report

## Workers
| role | name | status | run_dir | notes |
| --- | --- | --- | --- | --- |

## Evidence
- Commands:
- Test output:
- Reviewer:
- Open risks:

## Learning Capture
- See `.codex-orchestration/learnings.md`
```

Update statuses as work progresses. Do not wait until the end.

## Prompt Records

For each worker, preserve:

- role and slug
- exact prompt file path or one-line task text
- `run_dir`
- `target_ref`
- `await_command`
- `read_command`
- result summary

If a worker was spawned manually, write the prompt to:

```text
.codex-orchestration/prompts/<timestamp>-<role>-<slug>.md
```

Then send a one-line pointer to that file.

## Role Pattern

Use the smallest set of roles that covers the risk:

| Role | Use for |
| --- | --- |
| `researcher` | Source mapping, root cause, options, no edits unless requested. |
| `planner` | File-by-file plan and risk ordering. |
| `builder` | Implementation work. |
| `fixer` | Targeted repair after a finding. |
| `verifier` | Running checks, reproductions, smoke tests. |
| `reviewer` | Separate review before completion. |

For independent work that edits files, use separate git worktrees or otherwise isolate writes before merging.

## Verification

Before claiming a task is complete, record fresh evidence:

```markdown
## Evidence
- `npm test ...`: pass, <summary>
- `pnpm build`: pass, <summary>
- `codex-worker reviewer ...`: pass, <summary>
- Manual smoke: <what was checked>
```

If a check was not run, state the reason. Do not report worker claims as verification without reading output or running the check.

## Reviewer Loop

Implementation completion requires a separate reviewer worker:

```bash
codex-worker reviewer --cwd "$PWD" --name "<slug>-review" -- "Review the current change. Lead with bugs, regressions, missing tests, and file/line evidence. Do not rewrite unless explicitly asked."
```

If reviewer verdict is changes-required:

1. Add the findings to `track.md`.
2. Spawn a `fixer`.
3. Re-run targeted verification.
4. Spawn reviewer again or document why remaining risk is accepted.

## Commit Structure

Use normal project commit conventions when the target repo is a git repo.

Recommended commit shape:

```bash
git status --short                                       # surface unrelated pre-existing staged/dirty files
git diff -- <paths>
./node_modules/.bin/prettier --write <paths>             # or the project formatter — see note below
git add <paths>                                          # stage ONLY task files by explicit path; never `git add -A` / `git commit -a`
test "$(git diff --cached --name-only | wc -l)" -eq <N>  # guard: exactly the expected files are staged
git commit -m "<type>: <short imperative summary>"
```

Run the project formatter **before** staging: husky/lint-staged Prettier (or `eslint --fix`) gates reject unformatted code even when `typecheck` and `static-analysis` pass, and abort the commit — a wasted retry. (`CCO-388FBEA20A`)

Never bundle pre-existing staged/dirty files that are unrelated to the task. Stage by explicit path and verify the staged count; if other files were already staged, use `git commit -- <paths>` so only the task files land. (`CCO-033125BFB7`)

Commit body for orchestration-heavy work:

```text
Why:
- <user-visible problem or workflow gap>

What:
- <main change>
- <verification/reviewer change>

Evidence:
- <test command and result>
- <reviewer worker and result>

Learning:
- <stable lesson, or "none">
```

Do not commit `.codex-orchestration/` unless the repo intentionally tracks orchestration logs. If it is untracked workspace metadata, cite paths in the final report instead.

## Final Report

Keep the final response short:

- what changed
- where the skill or repo artifacts live
- verification run and result
- reviewer result, if applicable
- any remaining risks or deferred improvements
