"""Exercise the same local Godot engine through the Python, CLI and stdio APIs."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from scripts import memory

PACKET = json.loads((memory.ROOT / "docs/first-water/example.json").read_text(encoding="utf-8"))


@unittest.skipUnless(shutil.which("godot"), "needs Godot 4.7.2 on PATH")
class MemoryTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.source = Path(temporary.name) / "memory.json"
        self.source.write_text(json.dumps(PACKET), encoding="utf-8")

    def launch(self, name, *args, stdin=""):
        return subprocess.run([sys.executable, memory.__file__, name, str(self.source), *args],
                              input=stdin, text=True, capture_output=True, timeout=30)

    def test_same_answer_and_failure_at_each_surface(self):
        expected = {"revision": PACKET["revision"], "focus": "orchard"}
        self.assertEqual(memory.call("keepsake.draft", PACKET, "fruit"), expected)
        self.assertEqual(memory.call("motif.trace", PACKET)["semitones"], 4)
        result = self.launch("keepsake.draft", "--query", "fruit")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(json.loads(result.stdout), expected)
        error = self.launch("village.recall", "--query", "lanterns")
        self.assertNotEqual(error.returncode, 0)
        self.assertFalse(error.stdout)
        self.assertIn("no_match", error.stderr)
        self.assertEqual(json.loads(self.source.read_text()), PACKET)
        self.source.write_text('{"format": "unknown"}')
        self.assertNotEqual(self.launch("village.recall").returncode, 0)

    def test_stdio_session_pins_one_export(self):
        calls = [
            ("initialize", {"protocolVersion":"2025-06-18", "capabilities":{},
                            "clientInfo":{"name":"local-test", "version":"1"}}),
            ("notifications/initialized", {}), ("tools/list", {}),
            ("tools/call", {"name":"keepsake.draft", "arguments":{"query":"fruit"}}),
            ("tools/call", {"name":"village.recall", "arguments":{"path":"other"}}),
            ("tools/call", {"name":"motif.trace", "arguments":{"query":"lanterns"}}),
            ("tools/call", {"name":"village.recall", "arguments":{}}),
            ("tools/call", {"name":"motif.trace", "arguments":{}}),
        ]
        messages = []
        for i, (name, params) in enumerate(calls):
            message = {"jsonrpc":"2.0", "method":name, "params":params}
            if not name.startswith("notifications/"):
                message["id"] = i
            messages.append(json.dumps(message))
        result = self.launch("stdio", stdin="\n".join(messages) + "\n")
        self.assertEqual(result.returncode, 0, result.stderr)
        replies = {item["id"]: item for item in map(json.loads, result.stdout.splitlines())}
        self.assertEqual(set(replies), {0, 2, 3, 4, 5, 6, 7})
        self.assertIn("tools", replies[0]["result"]["capabilities"])
        self.assertEqual(len(replies[2]["result"]["tools"]), 3)
        self.assertEqual(replies[3]["result"]["structuredContent"],
                         memory.call("keepsake.draft", PACKET, "fruit"))
        self.assertEqual(replies[4]["error"]["code"], -32602)
        self.assertTrue(replies[5]["result"]["isError"])
        self.assertEqual(replies[6]["result"]["structuredContent"]["text"],
                         PACKET["chapters"]["water"]["text"])
        self.assertEqual(replies[7]["result"]["structuredContent"]["semitones"], 4)

    def test_mixed_notes_rejected_by_the_api_and_cli(self):
        packet = json.loads(self.source.read_text())
        del packet["chapters"]["stone"]["notes"]
        self.source.write_text(json.dumps(packet))
        for name in ("village.recall", "motif.trace", "keepsake.draft"):
            self.assertEqual(memory.call(name, packet), {"error": "invalid_packet"})
            result = self.launch(name)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse(result.stdout)
            self.assertIn("invalid_packet", result.stderr)
