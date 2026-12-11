"""Validate an English Chronicle file with the Python standard library."""

import argparse
import json
import re
from pathlib import Path


def validate(data, count):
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


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("--count", required=True, type=int)
    args = parser.parse_args()
    try:
        validate(json.loads(args.file.read_text(encoding="utf-8")), args.count)
    except (ValueError, OSError) as error:
        parser.exit(1, f"FAIL {args.file} — {error}\n")
    print(f"PASS {args.file} — {args.count} templates")
