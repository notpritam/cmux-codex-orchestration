#!/usr/bin/env bash
set -euo pipefail

skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

ledger="$tmp_dir/improvements.jsonl"

"$skill_dir/scripts/improvements.py" propose \
  --ledger "$ledger" \
  --area setup \
  --title "Detect cmux capability drift" \
  --source "test" \
  --evidence "cmux capabilities --json" \
  --recommendation "Run capability checks before visible worker spawns" \
  --destination local \
  --status proposed > "$tmp_dir/propose.out"

id="$(awk -F= '/^id=/{print $2}' "$tmp_dir/propose.out")"
test -n "$id"

"$skill_dir/scripts/improvements.py" list --ledger "$ledger" --format markdown > "$tmp_dir/list.md"
grep -q "$id" "$tmp_dir/list.md"
grep -q "Detect cmux capability drift" "$tmp_dir/list.md"

"$skill_dir/scripts/improvements.py" set-status \
  --ledger "$ledger" \
  --id "$id" \
  --status accepted \
  --evidence "accepted by test" > "$tmp_dir/status.out"

"$skill_dir/scripts/improvements.py" list --ledger "$ledger" --status accepted --format markdown > "$tmp_dir/accepted.md"
grep -q "accepted" "$tmp_dir/accepted.md"

"$skill_dir/scripts/improvements.py" validate --ledger "$ledger" > "$tmp_dir/validate.out"
grep -q "validated 1 improvement" "$tmp_dir/validate.out"

"$skill_dir/scripts/improvements.py" export-github --ledger "$ledger" --id "$id" --kind issue > "$tmp_dir/issue.md"
grep -q "## Recommendation" "$tmp_dir/issue.md"
grep -q "Run capability checks" "$tmp_dir/issue.md"

"$skill_dir/scripts/start-flow.sh" \
  --repo "$tmp_dir" \
  --slug smoke \
  --roles researcher,reviewer \
  --task "Inspect the temporary repo." \
  --dry-run > "$tmp_dir/start.out"
grep -q "worker\\[researcher\\]" "$tmp_dir/start.out"
grep -q "worker\\[reviewer\\]" "$tmp_dir/start.out"
test -f "$tmp_dir/.codex-orchestration/track.md"

python3 - "$ledger" <<'PY'
import json
import sys

with open(sys.argv[1], "r", encoding="utf-8") as f:
    rows = [json.loads(line) for line in f if line.strip()]

assert len(rows) == 1
row = rows[0]
assert row["status"] == "accepted"
assert row["id"].startswith("CCO-")
assert set(["area", "destination", "evidence", "id", "recommendation", "source", "status", "title"]).issubset(row)
PY

echo "improvement ledger tests passed"
