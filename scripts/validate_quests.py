#!/usr/bin/env python3
"""Validate tanduna/quests.json structure, dependencies, cycles, and hygiene."""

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
# A quarter is planned as 30 to 60 quests; two-digit IDs allow at most 99.
MIN_QUESTS = 6
MAX_QUESTS = 99
LOCAL_PATH_PATTERN = re.compile(r"(/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/)")


def _detect_cycles(graph: dict[str, list[str]]) -> list[str]:
    """Return human-readable error strings for any dependency cycle."""
    # 0 = unvisited, 1 = visiting, 2 = visited
    state: dict[str, int] = {}
    cycle_errors: list[str] = []

    def dfs(node: str, stack: list[str]) -> None:
        state[node] = 1
        stack.append(node)
        for nxt in graph.get(node, []):
            nxt_state = state.get(nxt, 0)
            if nxt_state == 1:
                idx = stack.index(nxt)
                cycle_path = " -> ".join(stack[idx:] + [nxt])
                cycle_errors.append(f"Dependency cycle detected: {cycle_path}")
            elif nxt_state == 0 and nxt in graph:
                dfs(nxt, stack)
        stack.pop()
        state[node] = 2

    for qid in sorted(graph):
        if state.get(qid, 0) == 0:
            dfs(qid, [])

    return cycle_errors


def validate_catalog(quests_path: Path = QUESTS_PATH) -> tuple[int, list[str]]:
    if not quests_path.is_file():
        return 0, [f"Missing quest catalog: {quests_path}"]

    raw = quests_path.read_text(encoding="utf-8")
    if LOCAL_PATH_PATTERN.search(raw):
        return 0, ["tanduna/quests.json contains a local filesystem path"]

    try:
        data = json.loads(raw)
    except json.JSONDecodeError as exc:
        return 0, [f"Invalid JSON in tanduna/quests.json: {exc}"]

    if not isinstance(data, dict):
        return 0, ["Top-level JSON value must be an object"]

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
        return 0, errors

    if not (MIN_QUESTS <= len(quests) <= MAX_QUESTS):
        errors.append(f"Expected {MIN_QUESTS} to {MAX_QUESTS} quests, found {len(quests)}")

    seen_ids: set[str] = set()
    all_ids: set[str] = {
        q.get("id")
        for q in quests
        if isinstance(q, dict) and isinstance(q.get("id"), str) and ID_PATTERN.match(q.get("id", ""))
    }
    graph: dict[str, list[str]] = {}

    for idx, quest in enumerate(quests):
        if not isinstance(quest, dict):
            errors.append(f"Quest #{idx} is not an object")
            continue

        raw_qid = quest.get("id")
        qid = raw_qid if isinstance(raw_qid, str) and raw_qid.strip() else f"<index:{idx}>"

        for field, expected_type in REQUIRED_QUEST_FIELDS.items():
            if field not in quest:
                errors.append(f"{qid}: missing required field '{field}'")
                continue
            val = quest[field]
            if not isinstance(val, expected_type):
                errors.append(f"{qid}: field '{field}' must be {expected_type.__name__}")
            elif expected_type is str and not val.strip():
                errors.append(f"{qid}: field '{field}' must be non-empty")
            elif expected_type is list and field in {"acceptance_criteria", "scope_paths"}:
                if len(val) == 0:
                    errors.append(f"{qid}: field '{field}' must contain at least one item")
                else:
                    for item_idx, item in enumerate(val):
                        if not isinstance(item, str) or not item.strip():
                            errors.append(
                                f"{qid}: field '{field}[{item_idx}]' must be a non-empty string"
                            )

        if isinstance(raw_qid, str):
            if not ID_PATTERN.match(raw_qid):
                errors.append(f"{qid}: id must match CW-QNN")
            elif raw_qid in seen_ids:
                errors.append(f"{qid}: duplicate quest id")
            else:
                seen_ids.add(raw_qid)

        discipline = quest.get("discipline")
        if isinstance(discipline, str) and discipline not in ALLOWED_DISCIPLINES:
            errors.append(f"{qid}: invalid discipline '{discipline}'")

        difficulty = quest.get("difficulty")
        good_first = quest.get("good_first_issue")
        if isinstance(difficulty, str):
            if difficulty not in ALLOWED_DIFFICULTIES:
                errors.append(f"{qid}: invalid difficulty '{difficulty}'")
            elif isinstance(good_first, bool) and (difficulty == "good-first-issue") != good_first:
                errors.append(
                    f"{qid}: good_first_issue ({good_first}) must match difficulty == 'good-first-issue' ('{difficulty}')"
                )

        deps = quest.get("depends_on")
        valid_deps: list[str] = []
        if isinstance(deps, list):
            for dep in deps:
                if not isinstance(dep, str) or not ID_PATTERN.match(dep):
                    errors.append(f"{qid}: invalid dependency id '{dep}' (must match CW-QNN)")
                elif dep == qid:
                    errors.append(f"{qid}: cannot depend on itself")
                elif dep not in all_ids:
                    errors.append(f"{qid}: depends_on references unknown quest '{dep}'")
                else:
                    valid_deps.append(dep)
        if isinstance(raw_qid, str) and ID_PATTERN.match(raw_qid):
            graph[raw_qid] = valid_deps

    errors.extend(_detect_cycles(graph))
    return len(quests), errors


def main(argv: list[str] | None = None) -> int:
    args = argv if argv is not None else sys.argv[1:]
    target = Path(args[0]) if args else QUESTS_PATH
    count, errors = validate_catalog(target)
    if errors:
        print(f"FAIL: {len(errors)} quest validation error(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    display = target.relative_to(ROOT).as_posix() if target.is_relative_to(ROOT) else target.name
    print(f"PASS: Validated {count} Tanduna quests in {display}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
