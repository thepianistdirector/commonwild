"""Regression tests for scripts/validate_quests.py."""

from __future__ import annotations

import copy
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT_PATH = ROOT / "scripts" / "validate_quests.py"
CATALOG_PATH = ROOT / "tanduna" / "quests.json"

_SPEC = importlib.util.spec_from_file_location("validate_quests", SCRIPT_PATH)
assert _SPEC is not None and _SPEC.loader is not None
validate_quests = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(validate_quests)


class ValidateQuestsTests(unittest.TestCase):
    def setUp(self) -> None:
        self.base_catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))

    def _validate_obj(self, payload: object) -> tuple[int, list[str]]:
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as tf:
            json.dump(payload, tf)
            tmp_path = Path(tf.name)
        try:
            return validate_quests.validate_catalog(tmp_path)
        finally:
            tmp_path.unlink(missing_ok=True)

    def test_repo_catalog_passes(self) -> None:
        count, errors = validate_quests.validate_catalog(CATALOG_PATH)
        self.assertGreaterEqual(count, 6)
        self.assertEqual(errors, [])

    def test_unhashable_discipline_and_difficulty_report_errors_without_crashing(self) -> None:
        data = copy.deepcopy(self.base_catalog)
        data["quests"][0]["discipline"] = []
        data["quests"][1]["difficulty"] = {}
        _, errors = self._validate_obj(data)
        self.assertTrue(any("discipline" in err for err in errors), errors)
        self.assertTrue(any("difficulty" in err for err in errors), errors)

    def test_non_string_or_blank_list_entries_rejected(self) -> None:
        data = copy.deepcopy(self.base_catalog)
        data["quests"][0]["scope_paths"] = [42]
        data["quests"][1]["acceptance_criteria"] = [None, "   "]
        _, errors = self._validate_obj(data)
        self.assertTrue(any("scope_paths" in err for err in errors), errors)
        self.assertTrue(any("acceptance_criteria" in err for err in errors), errors)

    def _catalog_with(self, count: int) -> dict:
        data = copy.deepcopy(self.base_catalog)
        template = data["quests"][0]
        quests = []
        for idx in range(1, count + 1):
            quest = copy.deepcopy(template)
            quest["id"] = f"CW-Q{idx % 100:02d}"
            quest["depends_on"] = []
            quests.append(quest)
        data["quests"] = quests
        return data

    def test_quarter_sized_catalog_accepted(self) -> None:
        # A full quarter is planned as 30 to 60 quests (owner bar, 2026-12-08).
        _, errors = self._validate_obj(self._catalog_with(60))
        self.assertFalse(any("quests, found" in err for err in errors), errors)

    def test_catalog_count_bounds_enforced(self) -> None:
        _, too_few = self._validate_obj(self._catalog_with(5))
        self.assertTrue(any("quests, found 5" in err for err in too_few), too_few)
        _, too_many = self._validate_obj(self._catalog_with(100))
        self.assertTrue(any("quests, found 100" in err for err in too_many), too_many)


if __name__ == "__main__":
    unittest.main()
