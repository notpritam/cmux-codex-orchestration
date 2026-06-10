#!/usr/bin/env python3
"""Deterministic improvement ledger for cmux-codex-orchestration."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any


STATUSES = {"proposed", "accepted", "done", "deferred", "external", "rejected"}
DESTINATIONS = {"local", "external", "community", "docs", "script"}
FIELDS = [
    "id",
    "status",
    "area",
    "title",
    "source",
    "evidence",
    "recommendation",
    "destination",
    "status_evidence",
    "notes",
]


def stable_id(area: str, title: str, recommendation: str) -> str:
    key = "\0".join([area.strip().lower(), title.strip().lower(), recommendation.strip().lower()])
    return "CCO-" + hashlib.sha256(key.encode("utf-8")).hexdigest()[:10].upper()


def read_ledger(path: Path) -> list[dict[str, Any]]:
    if not path.exists():
        return []
    rows: list[dict[str, Any]] = []
    with path.open("r", encoding="utf-8") as handle:
        for lineno, line in enumerate(handle, 1):
            stripped = line.strip()
            if not stripped:
                continue
            try:
                row = json.loads(stripped)
            except json.JSONDecodeError as exc:
                raise SystemExit(f"{path}:{lineno}: invalid JSON: {exc}") from exc
            rows.append(row)
    return rows


def write_ledger(path: Path, rows: list[dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    normalized = sorted((normalize_row(row) for row in rows), key=lambda row: row["id"])
    tmp = path.with_suffix(path.suffix + ".tmp")
    with tmp.open("w", encoding="utf-8") as handle:
        for row in normalized:
            handle.write(json.dumps(row, sort_keys=True, separators=(",", ":")) + "\n")
    tmp.replace(path)


def normalize_row(row: dict[str, Any]) -> dict[str, Any]:
    normalized = {field: str(row.get(field, "")).strip() for field in FIELDS}
    if normalized["status"] not in STATUSES:
        raise SystemExit(f"invalid status for {normalized.get('id')}: {normalized['status']}")
    if normalized["destination"] and normalized["destination"] not in DESTINATIONS:
        raise SystemExit(f"invalid destination for {normalized.get('id')}: {normalized['destination']}")
    return normalized


def find_row(rows: list[dict[str, Any]], item_id: str) -> dict[str, Any]:
    for row in rows:
        if row.get("id") == item_id:
            return row
    raise SystemExit(f"improvement id not found: {item_id}")


def cmd_propose(args: argparse.Namespace) -> int:
    ledger = Path(args.ledger)
    rows = read_ledger(ledger)
    item_id = args.id or stable_id(args.area, args.title, args.recommendation)
    existing = next((row for row in rows if row.get("id") == item_id), None)
    if existing:
        print(f"id={item_id}")
        print("exists=true")
        return 0

    row = {
        "id": item_id,
        "status": args.status,
        "area": args.area,
        "title": args.title,
        "source": args.source,
        "evidence": args.evidence,
        "recommendation": args.recommendation,
        "destination": args.destination,
        "status_evidence": "",
        "notes": args.notes,
    }
    rows.append(normalize_row(row))
    write_ledger(ledger, rows)
    print(f"id={item_id}")
    print("exists=false")
    return 0


def cmd_list(args: argparse.Namespace) -> int:
    rows = read_ledger(Path(args.ledger))
    if args.status:
        rows = [row for row in rows if row.get("status") == args.status]

    if args.format == "jsonl":
        for row in rows:
            print(json.dumps(normalize_row(row), sort_keys=True, separators=(",", ":")))
        return 0

    if args.format == "markdown":
        print("| id | status | area | destination | title |")
        print("| --- | --- | --- | --- | --- |")
        for row in rows:
            row = normalize_row(row)
            print(f"| {row['id']} | {row['status']} | {row['area']} | {row['destination']} | {row['title']} |")
        return 0

    for row in rows:
        row = normalize_row(row)
        print(f"{row['id']}\t{row['status']}\t{row['area']}\t{row['destination']}\t{row['title']}")
    return 0


def cmd_set_status(args: argparse.Namespace) -> int:
    rows = read_ledger(Path(args.ledger))
    row = find_row(rows, args.id)
    row["status"] = args.status
    row["status_evidence"] = args.evidence
    write_ledger(Path(args.ledger), rows)
    print(f"id={args.id}")
    print(f"status={args.status}")
    return 0


def cmd_export_github(args: argparse.Namespace) -> int:
    row = normalize_row(find_row(read_ledger(Path(args.ledger)), args.id))
    if args.kind == "issue":
        print(f"# {row['title']}")
        print()
        print("## Area")
        print(row["area"])
        print()
        print("## Source")
        print(row["source"])
        print()
        print("## Evidence")
        print(row["evidence"])
        print()
        print("## Recommendation")
        print(row["recommendation"])
        print()
        print("## Proposed Status")
        print(row["status"])
        print()
        print(f"Ledger id: `{row['id']}`")
        return 0

    print(f"## Improvement")
    print(f"- id: `{row['id']}`")
    print(f"- area: `{row['area']}`")
    print(f"- destination: `{row['destination']}`")
    print()
    print("## Recommendation")
    print(row["recommendation"])
    print()
    print("## Evidence")
    print(row["evidence"])
    print()
    print("## Validation")
    print("- [ ] `scripts/test-improvement-ledger.sh`")
    print("- [ ] `scripts/check-cw-flow.sh`")
    print("- [ ] `quick_validate.py <skill>`")
    return 0


def cmd_validate(args: argparse.Namespace) -> int:
    rows = [normalize_row(row) for row in read_ledger(Path(args.ledger))]
    seen: set[str] = set()
    failed = False
    for row in rows:
        if row["id"] in seen:
            print(f"duplicate id: {row['id']}", file=sys.stderr)
            failed = True
        seen.add(row["id"])
        for field in ["id", "status", "area", "title", "source", "evidence", "recommendation", "destination"]:
            if not row[field]:
                print(f"{row['id'] or '<missing-id>'}: missing {field}", file=sys.stderr)
                failed = True
    if failed:
        return 1
    print(f"validated {len(rows)} improvement(s)")
    return 0


def parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="command", required=True)

    propose = sub.add_parser("propose", help="append a new deterministic improvement if absent")
    propose.add_argument("--ledger", required=True)
    propose.add_argument("--id")
    propose.add_argument("--area", required=True)
    propose.add_argument("--title", required=True)
    propose.add_argument("--source", required=True)
    propose.add_argument("--evidence", required=True)
    propose.add_argument("--recommendation", required=True)
    propose.add_argument("--destination", choices=sorted(DESTINATIONS), default="local")
    propose.add_argument("--status", choices=sorted(STATUSES), default="proposed")
    propose.add_argument("--notes", default="")
    propose.set_defaults(func=cmd_propose)

    list_cmd = sub.add_parser("list", help="list improvements")
    list_cmd.add_argument("--ledger", required=True)
    list_cmd.add_argument("--status", choices=sorted(STATUSES))
    list_cmd.add_argument("--format", choices=["table", "markdown", "jsonl"], default="table")
    list_cmd.set_defaults(func=cmd_list)

    set_status = sub.add_parser("set-status", help="update an improvement status")
    set_status.add_argument("--ledger", required=True)
    set_status.add_argument("--id", required=True)
    set_status.add_argument("--status", choices=sorted(STATUSES), required=True)
    set_status.add_argument("--evidence", required=True)
    set_status.set_defaults(func=cmd_set_status)

    export = sub.add_parser("export-github", help="print a GitHub issue or PR body")
    export.add_argument("--ledger", required=True)
    export.add_argument("--id", required=True)
    export.add_argument("--kind", choices=["issue", "pr"], default="issue")
    export.set_defaults(func=cmd_export_github)

    validate = sub.add_parser("validate", help="validate ledger shape, statuses, and duplicate ids")
    validate.add_argument("--ledger", required=True)
    validate.set_defaults(func=cmd_validate)
    return p


def main(argv: list[str] | None = None) -> int:
    args = parser().parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
