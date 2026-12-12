"""Validate an English Chronicle file with the Python standard library."""

import argparse
from collections import Counter
import json
import re
import unittest
from pathlib import Path


MOMENTS = {
    "water_reached_field", "first_blossom", "first_fruit", "tree_wilted",
    "tree_recovered", "dry_spell_ended", "landmark_started", "landmark_raised",
    "landmark_named",
}
SHARED = {
    "channel_shared", "harvest_shared", "sapling_shared", "name_agreed",
    "friend_returned", "dusk_shared",
}


def validate(data, count, *, cooperative=None):
    if not isinstance(data, dict):
        raise ValueError("Expected an object")
    credit = data.get("attribution")
    if not isinstance(credit, dict) or credit.get("license") != "CC-BY-4.0":
        raise ValueError("Expected attribution with CC-BY-4.0")
    if not isinstance(credit.get("author"), str) or not credit["author"].strip():
        raise ValueError("Missing author")
    rows = data.get("templates")
    if not isinstance(rows, list) or len(rows) != count or count < 1:
        raise ValueError(f"Expected exactly {count} templates")
    seen = set()
    coverage = Counter()
    for i, row in enumerate(rows, 1):
        if not isinstance(row, dict):
            raise ValueError(f"Row {i} must be an object")
        for field in ("id", "trigger", "text"):
            if not isinstance(row.get(field), str) or not row[field].strip():
                raise ValueError(f"Row {i} needs {field}")
        if row["id"] in seen:
            raise ValueError(f"Row {i} repeats an ID")
        seen.add(row["id"])
        fields = row.get("placeholders")
        if not isinstance(fields, list) or not all(isinstance(k, str) for k in fields):
            raise ValueError(f"Row {i} needs a list of placeholders")
        token = r"\{([a-z][a-z0-9_]*)\}"
        rest = re.sub(token, "", row["text"])
        if "{" in rest or "}" in rest or sorted(fields) != sorted(set(re.findall(token, row["text"]))):
            raise ValueError(f"Row {i} has mismatched placeholders")
        trigger = row["trigger"]
        if cooperative is None:
            cooperative = trigger in SHARED
        if trigger == "bell_rung":
            day = row.get("day")
            if type(day) is not int or day not in (1, 2, 3):
                raise ValueError(f"Row {i} needs a completed bell day from 1 to 3")
            required = {"day"}
            coverage[trigger, day] += 1
        else:
            if "day" in row or trigger not in MOMENTS | SHARED:
                raise ValueError(f"Row {i} has an unsupported event or day")
            required = {"player_a", "player_b"} if trigger in SHARED else set()
            if trigger in ("landmark_named", "name_agreed"):
                required.add("landmark")
            coverage[trigger] += 1
        if set(fields) != required:
            raise ValueError(f"Row {i} expects {sorted(required)} for {trigger}")

    if cooperative:
        expected = Counter({trigger: 2 for trigger in SHARED})
    else:
        expected = Counter(MOMENTS)
        expected.update(("bell_rung", day) for day in (1, 2, 3))
    if coverage != expected:
        raise ValueError(f"Missing {dict(expected - coverage)}, extra {dict(coverage - expected)}")


class ChronicleChecks(unittest.TestCase):
    def test_reject_invalid_event_bindings(self):
        folder = Path(__file__).resolve().parents[1] / "content/chronicle"
        for suffix, trigger, changes in [
            ("", "bell_rung", {"day": 2}),
            ("", "bell_rung", {"day": True}),
            ("", "bell_rung", {"day": 1.0}),
            ("", "bell_rung", {"day": None}),
            ("", "bell_rung", {"text": "{unknown}", "placeholders": ["unknown"]}),
            ("_coop", "channel_shared", {"trigger": "unknown"}),
            ("_coop", "channel_shared", {"trigger": "harvest_shared"}),
            ("_coop", "channel_shared", {"text": "{player_a}", "placeholders": ["player_a"]}),
            ("_coop", "channel_shared", {"day": 1}),
        ]:
            with self.subTest(trigger=trigger, changes=changes):
                path = folder / f"mosslight_templates{suffix}.json"
                data = json.loads(path.read_text(encoding="utf-8"))
                # A valid file may list the second bell first.
                rows = data["templates"]
                rows.sort(key=lambda item: item.get("day") != 2)
                validate(data, 12)
                row = next(r for r in rows if r["trigger"] == trigger
                           and (trigger != "bell_rung" or r["day"] == 1))
                row.update(changes)
                with self.assertRaises(ValueError):
                    validate(data, 12)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("--count", required=True, type=int)
    args = parser.parse_args()
    try:
        kind = {"mosslight_templates.json": False, "mosslight_templates_coop.json": True}
        validate(json.loads(args.file.read_text(encoding="utf-8")), args.count,
                 cooperative=kind.get(args.file.name))
    except (ValueError, OSError) as error:
        parser.exit(1, f"FAIL {args.file} — {error}\n")
    print(f"PASS {args.file} — {args.count} templates")
