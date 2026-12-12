"""Exercise the repository's policy reader without editing live policy or history."""
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from scripts import validate_repo

CURRENT = "gpt-6.3-astra"
PREVIOUS = "gpt-6.2-astra"


class ReviewModels(unittest.TestCase):
    def setUp(self):
        root = tempfile.TemporaryDirectory()
        self.addCleanup(root.cleanup)
        self.root = Path(root.name)
        self.policy = self.root / ".github/review-models.json"
        self.policy.parent.mkdir()
        self.models = json.loads((validate_repo.ROOT / ".github/review-models.json").read_text())["models"]

    def errors(self, models):
        self.policy.write_text(json.dumps({"models": models}), encoding="utf-8")
        errors = []
        with patch.object(validate_repo, "ROOT", self.root):
            validate_repo.check_review_models(errors)
        return errors

    def test_exact_current_mapping_and_independent_families(self):
        self.assertEqual(self.models.get(CURRENT), "openai")
        self.assertEqual(self.models.get("claude-opus-5-5"), "anthropic")
        for suffix in ("", "-high", "-medium"):
            self.assertEqual(self.models.get("gemini-4-neon" + suffix), "google")
        self.assertEqual(self.errors(self.models), [])
        for reviewer in ("claude-opus-5-5", "gemini-4-neon"):
            self.assertTrue(self.errors({**self.models, reviewer: "openai"}))

    def test_old_or_generic_id_cannot_replace_or_supplement_current_id(self):
        models = {k: v for k, v in self.models.items() if k not in (PREVIOUS, CURRENT)}
        for alias in (PREVIOUS, "gpt", "gpt-6.3"):
            with self.subTest(alias=alias):
                self.assertTrue(self.errors({**models, alias: "openai"}))
                self.assertTrue(self.errors({**models, CURRENT: "openai", alias: "openai"}))
        self.assertTrue(self.errors({**models, CURRENT: "google"}))

    def test_historical_records_are_outside_current_policy(self):
        history = self.root / "tanduna" / "history.json"
        history.parent.mkdir()
        original = json.dumps({"model": PREVIOUS, "effort": "high"}).encode()
        history.write_bytes(original)
        self.assertEqual(self.errors(self.models), [])
        self.assertEqual(history.read_bytes(), original)
