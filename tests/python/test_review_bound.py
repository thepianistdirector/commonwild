"""Offline fixtures only. No live status is written by these tests."""
import copy
import json
from pathlib import Path
import unittest

from scripts import review_bound as rb

OLD, HEAD, BASE = ("1" * 40, "2" * 40, "3" * 40)
LIVE = dict(pr=7, author_id=15, head=HEAD, target="main", base=BASE, merge_base=BASE)
OPUS, ASTRA, NEON = "claude-opus-5-5", "gpt-6.3-astra", "gemini-4-neon"
MODELS = json.loads((Path(__file__).resolve().parents[2] / ".github/review-models.json").read_text())["models"]


def person(model, actor, key):
    return dict(model=model, effort="high", actor=actor, digest=f"{key:064x}")


def review(model, actor, key, verdict="APPROVE", head=HEAD):
    return dict(**person(model, actor, key), verdict=verdict, head=head, merge_base=BASE,
                findings=[] if verdict in ("APPROVE", "CLEAR") else ["F1"])


def receipt():
    return dict(binding=LIVE.copy(), builder=person(ASTRA, "builder", 1), route="APPROVALS",
                approvals=[review(OPUS, "review-a", 2), review(NEON, "review-b", 3)])


def fixed():
    r = receipt()
    r.update(route="BUILDER_FIXED", approvals=[], rounds=[])
    for i, (v, s) in enumerate([("CHANGES", "FINDINGS"), ("APPROVE", "CLEAR"),
                                ("NEEDS_EVIDENCE", "UNVERIFIED")], 1):
        r["rounds"].append(dict(number=i, base=BASE, builder=person("gpt-6.2-astra", "builder", 30+i),
                                opus=review(OPUS, "review-a", 4*i, v, OLD),
                                astra=review(ASTRA, "review-c", 4*i+1, s, OLD)))
    r["fix"] = dict(addressed=["F1"], change="Recover the previously verified journal.",
                    before=dict(head=OLD, test="journal", result="FAIL", digest="a"*64),
                    after=dict(head=HEAD, test="journal", result="PASS", digest="b"*64))
    return r


def decide(record):
    return rb.decide(record, LIVE, MODELS, lambda older, newer: BASE if newer == OLD else OLD)


class Binding(unittest.TestCase):
    def invalid(self, record, cases):
        for path, value in cases:
            with self.subTest(path=path, value=value):
                r = copy.deepcopy(record)
                node = r
                for k in path[:-1]:
                    node = node[k]
                node[path[-1]] = value
                with self.assertRaises(ValueError):
                    decide(r)

    def test_positive_and_missing(self):
        self.assertEqual(decide(receipt()), "Approved")
        with self.assertRaises(ValueError):
            decide({})
        for key in receipt():
            r = receipt()
            del r[key]
            with self.assertRaises(ValueError):
                decide(r)

    def test_stale_partial_self_approved_and_invalid(self):
        self.invalid(receipt(), [
            (["binding", k], v) for k, v in dict(pr=8, head=OLD, base=OLD, merge_base=OLD,
                                                 author_id=99, target="other").items()
        ] + [(["approvals"], receipt()["approvals"][:1]), (["approvals", 1, "model"], OPUS),
             (["builder", "model"], "gpt-6.2-astra"), (["builder", "model"], OPUS),
             (["builder", "effort"], "medium"), (["approvals", 1, "model"], "gemini-4-neon-medium"),
             (["approvals", 1, "model"], ASTRA), (["approvals", 1, "actor"], "builder"),
             (["approvals", 0, "actor"], str(LIVE["author_id"])),
             (["approvals", 1, "actor"], "review-a"), (["approvals", 1, "effort"], "High"),
             (["approvals", 1, "effort"], True), (["approvals", 1, "digest"], "short"),
             (["approvals", 1, "digest"], f"{2:064x}"), (["approvals", 0, "head"], OLD),
             (["approvals", 0, "merge_base"], OLD), (["approvals", 0, "verdict"], "CLEAR"),
             (["approvals", 0, "findings"], ["open"]), (["override"], True)])

    def test_three_rounds_keep_history_and_never_substitute_for_approval(self):
        r = fixed()
        original = copy.deepcopy(r)
        self.assertEqual(decide(r), "Correction recorded")
        self.assertEqual(original, r)
        r["approvals"] = receipt()["approvals"]
        self.assertEqual(decide(r), "Approved")
        self.invalid(r, [(["rounds", 1, "builder", "actor"], "review-b"),
                         (["rounds", 1, "builder", "model"], NEON)])
        self.invalid(fixed(), [
            (["rounds"], r["rounds"][1:]), (["rounds", 1, "number"], 3),
            (["rounds", 2, "astra", "verdict"], "APPROVE"),
            (["rounds", 2, "opus", "verdict"], "BUILDER_FIXED"),
            (["rounds", 2, "opus", "findings"], []),
            (["rounds", 2, "opus", "head"], HEAD),
            (["rounds", 2, "astra", "merge_base"], OLD),
            (["rounds", 1, "builder", "model"], "gpt"),
            (["rounds", 1, "astra", "actor"], "builder"),
            (["fix", "before", "result"], "PASS"), (["fix", "before", "head"], BASE),
            (["fix", "after", "head"], OLD), (["fix", "after", "test"], "other"),
            (["fix", "after", "digest"], "a"*64), (["fix", "change"], " "),
            (["fix", "addressed"], []), (["approvals"], r["approvals"][:1])])
        with self.assertRaises(ValueError):
            rb.decide(fixed(), LIVE, MODELS, lambda *_: None)

    def test_repeated_head_preserves_the_original_builder_record(self):
        r = fixed()
        r["rounds"][1]["builder"] = r["rounds"][0]["builder"].copy()
        self.assertEqual(decide(r), "Correction recorded")
        self.invalid(fixed(), [(["rounds", 1, "builder", "model"], ASTRA),
                               (["rounds", 2, "astra", "effort"], "xhigh")])

    def test_only_owner_authenticated_default_branch_event(self):
        event = dict(repository=dict(full_name=rb.REPO, owner=dict(id=6), default_branch="main"),
                     sender=dict(id=6, type="User"), action=rb.EVENT, client_payload=receipt())
        self.assertEqual(rb.payload(event), receipt())
        for sender in [dict(id=7, type="User"), dict(id=6, type="Bot"), {}]:
            with self.assertRaises(ValueError):
                rb.payload(dict(event, sender=sender))
        with self.assertRaises(ValueError):
            rb.payload(dict(event, action="other"))

    def test_preflight_requires_supported_models_and_receipt_route(self):
        r = dict(binding=LIVE, route="PREFLIGHT", builder=person(ASTRA, "builder", 1),
                 reviewers=[dict(model=m, effort="high") for m in [OPUS, NEON]])
        self.assertEqual(decide(r), "Preflight")
        self.invalid(r, [(["reviewers"], []), (["reviewers", 0, "model"], ASTRA),
                         (["reviewers", 1, "effort"], "medium")])
        with self.assertRaises(ValueError):
            rb.decide(r, LIVE, {**MODELS, OPUS: "openai"}, None)


class Delivery(unittest.TestCase):
    def setUp(self):
        self.pull = dict(number=7, user=dict(id=15), state="open", body="APPROVE",
                         base=dict(ref="main", sha=BASE, repo=dict(full_name=rb.REPO)),
                         head=dict(sha=HEAD, repo=dict(full_name=rb.REPO)))
        self.run = dict(id=12, head_sha=BASE, conclusion="success", run_attempt=1,
                        path=rb.WORKFLOW, event="repository_dispatch", actor=dict(id=6))
        self.writes = []
        self.event = dict(repository=dict(full_name=rb.REPO, owner=dict(id=6), default_branch="main"),
                          sender=dict(id=6, type="User"), action=rb.EVENT, client_payload=receipt())
        self.workflow = dict(path=rb.WORKFLOW, state="active")

    def api(self, path, body=None):
        if path.startswith("statuses/"):
            self.assertEqual(path, "statuses/" + HEAD)
            self.writes.append(dict(body, creator=dict(login="github-actions[bot]")))
            return body
        if path.startswith("compare/"):
            return dict(merge_base_commit=dict(sha=path.split("/")[1][:40]))
        return {"pulls/7": self.pull, "commits/main": dict(sha=BASE),
                "pulls?state=open&per_page=100&page=1": [self.pull],
                "commits/" + HEAD + "/statuses?per_page=100": self.writes[::-1],
                "actions/runs/12": self.run, "actions/workflows/review-bound.yml": self.workflow,
                "": self.event["repository"]}[path]

    def send(self):
        rb.deliver(self.api, "repository_dispatch", self.event, BASE, 12)

    def test_missing_and_stale_approval_cannot_turn_green(self):
        rb.deliver(self.api, "workflow_run", dict(workflow_run=dict(head_sha=HEAD, head_branch="feature")), BASE, 12)
        self.assertEqual(self.writes[-1]["state"], "pending")
        self.send()
        self.assertEqual(self.writes[-1]["state"], "success")
        self.pull["base"]["sha"] = OLD
        with self.assertRaises(ValueError):
            self.send()
        self.assertEqual(self.writes[-1]["state"], "failure")
        self.event["sender"]["id"] = 10
        with self.assertRaises(ValueError):
            self.send()
        self.assertEqual(len(self.writes), 3)

    def test_preflight_checks_real_run_status_binding_and_active_consumer(self):
        with self.assertRaises(ValueError):
            rb.preflight(self.api, 7)
        self.event["client_payload"] = dict(binding=LIVE, builder=receipt()["builder"], route="PREFLIGHT",
                                            reviewers=[dict(model=m, effort="high") for m in (OPUS, NEON)])
        self.send()
        self.assertEqual(self.writes[-1]["state"], "pending")
        rb.preflight(self.api, 7)
        for row, key, bad in [(self.run, "actor", dict(id=17)), (self.run, "head_sha", OLD),
                              (self.run, "conclusion", "failure"), (self.run, "event", "push"),
                              (self.workflow, "state", "disabled_manually"), (self.pull["base"], "sha", OLD),
                              (self.writes[-1], "target_url", "invalid")]:
            saved, row[key] = row[key], bad
            with self.assertRaises(ValueError):
                rb.preflight(self.api, 7)
            row[key] = saved

    def test_race_and_stale_consumer_block_delivery(self):
        def moved(path, body=None):
            if path.startswith("compare/"):
                self.pull["head"]["sha"] = OLD
            return self.api(path, body)
        with self.assertRaises(ValueError):
            rb.deliver(moved, "repository_dispatch", self.event, BASE, 12)
        with self.assertRaises(ValueError):
            rb.deliver(self.api, "repository_dispatch", self.event, OLD, 12)
        self.assertFalse(self.writes)

    def test_workflow_never_checks_out_a_candidate(self):
        workflow = (rb.ROOT / rb.WORKFLOW).read_text()
        for expected in ["repository_dispatch:", "workflow_run:", "ref: ${{ github.sha }}",
                         "persist-credentials: false", "statuses: write"]:
            self.assertIn(expected, workflow)
        for forbidden in ["pull_request_target", "pull_request:", "github.event.", "write-all",
                          "contents: write", "workflow_dispatch:", "download-artifact"]:
            self.assertNotIn(forbidden, workflow)

    def test_ambiguous_heads_never_authorize_a_status(self):
        def ambiguous(path, body=None):
            if path.startswith("pulls?"):
                return [self.pull, dict(self.pull, number=8)]
            return self.api(path, body)
        with self.assertRaises(ValueError):
            rb.deliver(ambiguous, "repository_dispatch", self.event, BASE, 12)
        self.assertFalse(any(s["state"] == "success" for s in self.writes))

    def test_edited_history_or_unrelated_base_is_rejected(self):
        self.event["client_payload"] = fixed()
        self.event["client_payload"]["rounds"][1]["base"] = "4" * 40
        with self.assertRaises(ValueError):
            self.send()
        self.event["client_payload"] = fixed()
        self.send()
        self.assertEqual(self.writes[-1]["state"], "pending")
        self.assertIn("Correction recorded", self.writes[-1]["description"])

    def test_non_actions_preflight_and_reruns_are_not_evidence(self):
        self.event["client_payload"] = dict(binding=LIVE, builder=receipt()["builder"], route="PREFLIGHT",
                                            reviewers=[dict(model=m, effort="high") for m in (OPUS, NEON)])
        self.send()
        self.writes[-1]["creator"] = dict(login="someone")
        with self.assertRaises(ValueError):
            rb.preflight(self.api, 7)
        self.writes[-1]["creator"] = dict(login="github-actions[bot]")
        self.run["run_attempt"] = 2
        with self.assertRaises(ValueError):
            rb.preflight(self.api, 7)
