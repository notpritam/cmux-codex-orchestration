# Learning Loop

The orchestration flow should improve from real usage without turning every one-off failure into permanent doctrine.

## When To Capture A Lesson

Capture a lesson when any of these happen:

- cmux target refs, prompt delivery, readiness detection, close commands, or screen reads behave unexpectedly
- a worker misunderstands its role or prompt
- a reviewer finds a process gap
- the task ledger misses evidence needed later
- the user corrects the desired flow
- setup differs across repos or machines
- a command is repeatedly useful

Skip capture for routine task facts that only matter to one repo and one run.

## Capture Command

From the target workspace:

```bash
<skill>/scripts/record-learning.sh \
  --repo "$PWD" \
  --source "<run-name-or-task>" \
  --category "<cmux|prompt|review|setup|verification|commit|other>" \
  --lesson "<what was learned>" \
  --action "<what future agents should do>" \
  --evidence "<optional path or command>"
```

This appends to:

```text
.codex-orchestration/learnings.md
```

## Promotion Rule

Promote a repo-local learning into this skill only when:

- it has appeared in more than one run, or
- it concerns the global `cw`/`codex-worker`/cmux mechanism, or
- it prevents a high-impact failure such as wrong workspace, lost prompt, no reviewer, or false completion.

Promotion target:

```text
cmux-codex-orchestration/references/improvements.jsonl
```

Use:

```bash
<skill>/scripts/propose-improvement.sh \
  --area "<area>" \
  --title "<short title>" \
  --source "<run or user>" \
  --evidence "<path, command, or observation>" \
  --recommendation "<future behavior>" \
  --destination local
```

Then classify it:

```bash
<skill>/scripts/promote-improvement.sh --id CCO-... --status accepted --evidence "<why>"
```

If the promoted learning changes stable guidance, update `SKILL.md` or the relevant reference and run validation.

## End-Of-Run Checklist

Before final response:

1. Did the user correct the flow or desired behavior?
2. Did any worker fail for process reasons rather than task reasons?
3. Was any command discovered that future agents should reuse?
4. Was a known backlog item confirmed, fixed, or invalidated?
5. Did verification or review miss evidence until late?

If yes to any item, record a learning.

## Learning Entry Format

```markdown
## <timestamp> - <source>
- category: <area>
- lesson: <one concrete observation>
- action: <future behavior>
- evidence: <path, command, or "none">
```

Keep entries small. A future agent should be able to scan the file and decide whether a lesson deserves promotion.

## Public Contribution Rule

When someone suggests an improvement:

- unclear idea, workflow bug, or upstream cmux/API need: open an issue first
- concrete tested change to this skill: open a PR
- one-off local lesson: record it locally, do not publish yet

Use `references/community-flow.md` for templates and publication rules.
