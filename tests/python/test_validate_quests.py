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


if __name__ == "__main__":
    unittest.main()
