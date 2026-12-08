#!/usr/bin/env python3
"""Validate tanduna/quests.json structure, uniqueness, and hygiene."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QUESTS_PATH = ROOT / "tanduna" / "quests.json"

REQUIRED_QUEST_FIELDS = {
    "id": str,
    "title": str,
    "milestone": str,
    "roadmap_task": str,
    "discipline": str,
    "difficulty": str,
    "good_first_issue": bool,
    "objective": str,
    "acceptance_criteria": list,
    "scope_paths": list,
    "test_command": str,
    "expected_deliverable": str,
    "depends_on": list,
}

ALLOWED_DISCIPLINES = {"code", "art", "audio", "writing", "qa", "tooling"}
ALLOWED_DIFFICULTIES = {"good-first-issue", "medium", "hard"}
ID_PATTERN = re.compile(r"^CW-Q\d{2}$")
LOCAL_PATH_PATTERN = re.compile(r"(/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/)")


def main() -> int:
    if not QUESTS_PATH.is_file():
        print(f"FAIL: Missing quest catalog: {QUESTS_PATH.relative_to(ROOT)}", file=sys.stderr)
        return 1

    raw = QUESTS_PATH.read_text(encoding="utf-8")
    if LOCAL_PATH_PATTERN.search(raw):
        print("FAIL: tanduna/quests.json contains a local filesystem path", file=sys.stderr)
        return 1

    try:
        data = json.loads(raw)
    except json.JSONDecodeError as exc:
        print(f"FAIL: Invalid JSON in tanduna/quests.json: {exc}", file=sys.stderr)
        return 1

    errors: list[str] = []
    if data.get("project") != "commonwild":
        errors.append("Top-level 'project' must be 'commonwild'")
    if data.get("repo") != "https://github.com/thepianistdirector/commonwild":
        errors.append("Top-level 'repo' must match https://github.com/thepianistdirector/commonwild")
    if data.get("license") != "AGPL-3.0-only":
        errors.append("Top-level 'license' must be 'AGPL-3.0-only'")

    quests = data.get("quests")
    if not isinstance(quests, list):
        errors.append("Top-level 'quests' must be a list")
        quests = []

    if not (6 <= len(quests) <= 12):
        errors.append(f"Expected 6 to 12 quests, found {len(quests)}")

    seen_ids: set[str] = set()
    all_ids: set[str] = {q.get("id") for q in quests if isinstance(q, dict) and isinstance(q.get("id"), str)}

    for idx, quest in enumerate(quests):
        if not isinstance(quest, dict):
            errors.append(f"Quest #{idx} is not an object")
            continue
        qid = quest.get("id", f"<index:{idx}>")
        for field, expected_type in REQUIRED_QUEST_FIELDS.items():
            if field not in quest:
                errors.append(f"{qid}: missing required field '{field}'")
                continue
            val = quest[field]
            if not isinstance(val, expected_type):
                errors.append(f"{qid}: field '{field}' must be {expected_type.__name__}")
            elif expected_type is str and not val.strip():
                errors.append(f"{qid}: field '{field}' must be non-empty")
            elif expected_type is list and field in {"acceptance_criteria", "scope_paths"} and len(val) == 0:
                errors.append(f"{qid}: field '{field}' must contain at least one item")

        if isinstance(qid, str):
            if not ID_PATTERN.match(qid):
                errors.append(f"{qid}: id must match CW-QNN")
            if qid in seen_ids:
                errors.append(f"{qid}: duplicate quest id")
            seen_ids.add(qid)

        if quest.get("discipline") not in ALLOWED_DISCIPLINES:
            errors.append(f"{qid}: invalid discipline '{quest.get('discipline')}'")
        if quest.get("difficulty") not in ALLOWED_DIFFICULTIES:
            errors.append(f"{qid}: invalid difficulty '{quest.get('difficulty')}'")
        if quest.get("difficulty") == "good-first-issue" and quest.get("good_first_issue") is not True:
            errors.append(f"{qid}: difficulty 'good-first-issue' requires good_first_issue=true")

        for dep in quest.get("depends_on", []):
            if not isinstance(dep, str) or not dep.strip():
                errors.append(f"{qid}: depends_on entries must be non-empty strings")
            elif dep.startswith("CW-Q") and dep not in all_ids:
                errors.append(f"{qid}: depends_on references unknown quest '{dep}'")
            elif dep == qid:
                errors.append(f"{qid}: cannot depend on itself")

    if errors:
        print(f"FAIL: {len(errors)} quest validation error(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"PASS: Validated {len(quests)} Tanduna quests in tanduna/quests.json.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
