# Community Flow

Use this when publishing the skill or accepting improvement suggestions from other users.

## Default Rule

Use GitHub Issues for ideas and uncertainty. Use pull requests for concrete, tested changes.

| Contribution | Best path |
| --- | --- |
| "This flow confused me" | Issue: workflow bug |
| "Can it support X?" | Issue: improvement proposal |
| "Here is a tested script/doc change" | Pull request |
| "cmux needs a new API" | External issue against cmux, linked from this ledger |
| "One run taught me something local" | `.codex-orchestration/learnings.md`, not public yet |

## Issue Flow

The public repo should use GitHub issue forms under `.github/ISSUE_TEMPLATE` so contributors provide structured evidence. The template chooser should keep blank issues disabled, with maintainer-only blank issues still available through GitHub's normal permissions behavior.

1. User or agent creates a ledger item:

```bash
scripts/propose-improvement.sh --area community --title "<title>" --source "<user/repo>" --evidence "<evidence>" --recommendation "<change>" --destination community
```

2. Export issue body:

```bash
scripts/improvements.py export-github --ledger references/improvements.jsonl --id CCO-... --kind issue
```

3. Open a GitHub issue in the public repo.
4. Link the issue URL back into the ledger evidence or status evidence.

Available templates:

```text
.github/ISSUE_TEMPLATE/01-workflow-bug.yml
.github/ISSUE_TEMPLATE/02-improvement-proposal.yml
.github/ISSUE_TEMPLATE/03-community-suggestion.yml
.github/ISSUE_TEMPLATE/config.yml
```

## PR Flow

A PR should include:

- ledger id
- problem and evidence
- before/after behavior
- changed files
- validation commands and output
- whether docs, scripts, or both changed

PRs should not silently rewrite stable guidance from a one-off run. If the evidence is thin, open an issue first.

The PR template lives at:

```text
.github/pull_request_template.md
```

## Maintainer Triage

Use these decisions:

| Decision | Ledger status |
| --- | --- |
| Accept for local skill | `accepted` |
| Already implemented | `done` |
| Wait for more evidence | `proposed` |
| Needs upstream cmux/Codex change | `external` |
| Later but valid | `deferred` |
| Not a fit | `rejected` |

## Release Discipline

Before tagging or publishing:

```bash
scripts/test-improvement-ledger.sh
scripts/check-cw-flow.sh
python3 <skill-creator>/scripts/quick_validate.py .
```

If a command cannot run in the current sandbox, record the exact blocker and run it in a live cmux shell before release.

## Public Repo Checklist

Before publishing the standalone public repository, add or confirm:

- `CONTRIBUTING.md` with the issue-vs-PR decision rule.
- `LICENSE` selected by the maintainer.
- `CODE_OF_CONDUCT.md` if community contribution will be encouraged broadly.
- `SECURITY.md` with redaction guidance and private-reporting instructions.
- Issue forms and PR template from `.github/`.
