#!/usr/bin/env python3
"""Validate Commonwild repository governance, documentation, and hygiene."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

REQUIRED_FILES = [
    "README.md",
    "ROADMAP.md",
    "AGENTS.md",
    "AGENT-WORK.md",
    "CONTRIBUTING.md",
    "PROGRESS.md",
    "BLOCKERS.md",
    "LICENSE",
    "skills/commonwild-contribution/SKILL.md",
    ".github/review-models.json",
]

FORBIDDEN_PATTERNS = [
    (re.compile(r"/Users/[A-Za-z0-9._-]+/"), "local macOS user path"),
    (re.compile(r"/home/[A-Za-z0-9._-]+/"), "local Linux user path"),
    (re.compile(r"BEGIN [A-Z ]*PRIVATE KEY"), "private key material"),
    (re.compile(r"\bghp_[A-Za-z0-9]{20,}\b"), "GitHub personal access token"),
]


def check_required_files(errors: list[str]) -> None:
    for rel in REQUIRED_FILES:
        path = ROOT / rel
        if not path.is_file():
            errors.append(f"Missing required file: {rel}")
        elif path.stat().st_size == 0:
            errors.append(f"Required file is empty: {rel}")


def check_license(errors: list[str]) -> None:
    path = ROOT / "LICENSE"
    if not path.is_file():
        return
    text = path.read_text(encoding="utf-8")
    if "GNU AFFERO GENERAL PUBLIC LICENSE" not in text:
        errors.append("LICENSE missing AGPL header")
    if "Version 3, 19 November 2007" not in text:
        errors.append("LICENSE missing AGPL v3 version line")


def check_docs_content(errors: list[str]) -> None:
    readme = ROOT / "README.md"
    if readme.is_file():
        text = readme.read_text(encoding="utf-8")
        if "tanduna.com" not in text:
            errors.append("README.md must link to tanduna.com")
        if "AGPL-3.0" not in text:
            errors.append("README.md must state AGPL-3.0 license")

    roadmap = ROOT / "ROADMAP.md"
    if roadmap.is_file():
        text = roadmap.read_text(encoding="utf-8")
        for marker in [
            "12-month north star",
            "First release (v0.1)",
            "### Q1",
            "### Q2",
            "### Q3",
            "### Q4",
            "What must be true",
            "CW-GAME-001",
            "CW-GAME-002",
            "CW-GAME-003",
            "CW-GAME-004",
            "CW-GAME-005",
            "CW-GAME-006",
        ]:
            if marker not in text:
                errors.append(f"ROADMAP.md missing expected section/id: {marker}")

    agents = ROOT / "AGENTS.md"
    if agents.is_file():
        text = agents.read_text(encoding="utf-8")
        for marker in ["Godot 4.7.2", "AGPL-3.0-only"]:
            if marker not in text:
                errors.append(f"AGENTS.md missing expected directive: {marker}")


def check_review_models(errors: list[str]) -> None:
    path = ROOT / ".github/review-models.json"
    if not path.is_file():
        errors.append("Missing .github/review-models.json")
        return
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        errors.append(f".github/review-models.json invalid JSON: {exc}")
        return
    models = data.get("models") if isinstance(data, dict) else None
    if not isinstance(models, dict):
        errors.append(".github/review-models.json must contain a 'models' object")
        return
    # Check identity independently of the family supplied by the file.
    # Historical execution records and published quest snapshots are separate.
    required = {
        "claude-opus-5-5": "anthropic",
        "gpt-6.3-astra": "openai",
        "gemini-4-neon": "google",
        "gemini-4-neon-high": "google",
        "gemini-4-neon-medium": "google",
    }
    for model_id in models.keys() - required.keys():
        errors.append(f"Unknown current review model: {model_id}")
    for model_id, expected_family in required.items():
        if models.get(model_id) != expected_family:
            errors.append(
                f".github/review-models.json: expected {model_id} -> {expected_family}"
            )


def check_hygiene(errors: list[str]) -> None:
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file():
            continue
        rel = path.relative_to(ROOT).as_posix()
        if rel.startswith(".git/"):
            continue
        if path.suffix.lower() not in {".md", ".json", ".yml", ".yaml", ".py", ".gd"}:
            continue
        if rel == "scripts/validate_repo.py":
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for pattern, label in FORBIDDEN_PATTERNS:
            if pattern.search(text):
                errors.append(f"Hygiene failure in {rel}: found {label}")


def main() -> int:
    errors: list[str] = []
    check_required_files(errors)
    check_license(errors)
    check_docs_content(errors)
    check_review_models(errors)
    check_hygiene(errors)

    if errors:
        print(f"FAIL: {len(errors)} validation error(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print("PASS: Commonwild repository governance and hygiene checks passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
