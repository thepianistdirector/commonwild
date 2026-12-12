"""Exercise the trusted status writer with isolated, synthetic owner comments."""
from copy import deepcopy
import hashlib
import json
import unittest
from scripts import review_bound as rb
from scripts import review_comments as rc

OWNER = dict(id=77, login=rb.REPO.split("/")[0], type="User")
BASE, MAIN = "a"*40, "b"*40
BODY = "Built-by: gpt-6.3-astra\nBuilt-by-effort: high"
ARCHIVE = json.loads((rb.ROOT / ".github/grouped-reviews.json").read_text())


class Reader(unittest.TestCase):
    def setUp(self):
        self.setup_case(21)

    def setup_case(self, n):
        self.pin = ARCHIVE["pulls"][str(n)]
        self.head = self.pin["candidate"]
        self.pr = dict(state="open", number=n, merged=False, user=OWNER, body=BODY,
                       head=dict(sha=self.head, repo=dict(full_name=rb.REPO)),
                       base=dict(ref="main", sha=BASE, repo=dict(full_name=rb.REPO)))
        self.event = dict(repository=dict(full_name=rb.REPO, default_branch="main", owner=OWNER),
                          issue=dict(number=n, pull_request={}), action="created")
        self.comments, self.out = [], []
        self.run = dict(id=83, event="pull_request", path=".github/workflows/ci.yml",
                        head_sha=self.head, head_repository=dict(full_name=rb.REPO),
                        repository=dict(full_name=rb.REPO), status="completed", conclusion="success",
                        pull_requests=[dict(number=n, head=dict(sha=self.head))])
        self.godot = dict(self.run, id=84, path=".github/workflows/godot-tests.yml")
        self.parents = [dict(sha=self.pin["reviewed"])]
        self.meta = dict(head_sha=self.head, base_sha=self.pin["base"], author_model=rb.ASTRA,
                         author_effort="high", round=3, pr_body_sha256=hashlib.sha256(BODY.encode()).hexdigest())

    def api(self, path, body=None):
        if body is not None:
            self.assertEqual(path, "statuses/"+self.head)
            self.out.append(body)
            return body
        if path.startswith("compare/"):
            left = path[8:48]
            return dict(merge_base_commit=dict(sha=self.pin["base"] if left == MAIN else left))
        if path.startswith("actions/workflows/") and "/runs?" in path:
            return dict(workflow_runs=[self.godot if "godot-tests" in path else self.run])
        if path.startswith("issues/"):
            return self.comments
        if path.startswith("pulls?"):
            return [self.pr]
        if path.startswith("pulls/"):
            return self.pr
        return {"commits/main": dict(sha=MAIN), "actions/runs/83": self.run,
                "commits/"+self.head: dict(sha=self.head, parents=self.parents)}[path]

    def row(self, model, verdict="APPROVE", **extra):
        data = dict(self.meta, reviewer_model=model, effort="high", findings=[], verdict=verdict)
        data.update(extra)
        return data

    def send(self, rows, patch=lambda c: None, expected="failure"):
        self.out.clear()
        self.comments = [dict(id=10+i, user=OWNER, created_at="original", updated_at="original",
                              body="<!-- review-bound v1 -->\n```json\n"+json.dumps(row)+"\n```")
                         for i, row in enumerate(rows)]
        patch(self.comments)
        rc.consume(self.api, "issue_comment", self.event, MAIN, 41)
        self.assertEqual([(x["context"], x["state"]) for x in self.out], [("review-bound", expected)])

    def group(self):
        fixed = self.pr["number"] == 22
        rows, steps = [], []
        history = rc.PARENTS if fixed else [self.head]
        for i, sha in enumerate(history, 1 if fixed else 3):
            steps.append(dict(round=i, technical=10+len(rows), supplementary=11+len(rows),
                              head_sha=sha, base_sha=self.pin["base"]))
            for role, model in (("opus", rb.OPUS), ("astra", rb.ASTRA)):
                found = fixed and role == "astra"
                rows.append(self.row(model, "FINDINGS" if found else "APPROVE" if role == "opus" else "CLEAR",
                                     review_id=ARCHIVE["sources"][str(i)][role], head_sha=sha, round=i,
                                     findings=["F"+str(i)] if found else [], evidence_sha256=self.pin["digest"]))
        last = dict(self.meta, kind="grouped_review", verdict="RECORDED", mode="neon-quota-outage",
                    repo=rb.REPO, pull_number=self.pr["number"], target_sha=MAIN,
                    quota_evidence_sha256=ARCHIVE["quotaEvidence"], evidence_sha256=self.pin["digest"])
        if fixed:
            last.update(kind="builder_correction", verdict="BUILDER_FIXED", reviewed_parent=history[-1],
                        rounds=steps, checks="headless tests", check_run_id=83,
                        fixes=[dict(id=f"F{i}", finding="stale page", correction="require reload",
                                    test="journal", before="FAIL stale page", after="PASS reload") for i in range(1,4)])
        else:
            last.update(steps[0])
        return rows + [last]

    def test_direct_and_revoke(self):
        g = self.group()
        self.send(g, expected="success")
        self.send([])
        self.send(g[:-1])
        self.send(g, lambda c: c[0].update(user=dict(OWNER, id=5)))
        self.send(g, lambda c: c[0].update(updated_at="edited"))
        self.send(g, lambda c: c[-1].update(body="broken"))
        for bad in [self.row(rb.OPUS, "CHANGES"), self.row(rb.ASTRA, "UNVERIFIED"), None]:
            self.send(g[:1]+[bad]+g[1:])
            self.send(g+[bad])
        for i, key, value in [(0,"review_id","e"*64), (0,"effort","low"), (1,"verdict","APPROVE"),
                              (1,"findings",["open"]), (2,"target_sha",BASE), (2,"pull_number",36),
                              (2,"evidence_sha256","short"), (2,"pr_body_sha256","f"*64)]:
            bad = deepcopy(g)
            bad[i][key] = value
            self.send(bad)
        self.pr["body"] += "\nChanged"
        self.send(g)

    def test_fixed(self):
        self.setup_case(22)
        g = self.group()
        self.send(g, expected="success")
        for i, key, value in [(0,"head_sha",BASE), (1,"verdict","UNVERIFIED"), (3,"effort",None),
                              (4,"verdict","CHANGES"), (5,"reviewer_model",rb.NEON),
                              (6,"fixes",[]), (6,"rounds",[]), (6,"reviewed_parent",BASE)]:
            bad = deepcopy(g)
            bad[i][key] = value
            self.send(bad)
        bad = deepcopy(g)
        bad[-1]["fixes"][0]["after"] = bad[-1]["fixes"][0]["before"]
        self.send(bad)
        bad = deepcopy(g)
        bad[-1]["rounds"][-1]["supplementary"] += 1
        bad.insert(5, dict(g[4], verdict="CHANGES"))
        self.send(bad)
        for key,value in [("path","other"), ("head_sha",MAIN), ("pull_requests",[]),
                          ("conclusion","failure"), ("repository",dict(full_name="other"))]:
            old,self.run[key] = self.run[key],value
            self.send(g)
            self.run[key] = old
        self.godot["conclusion"] = "failure"
        self.send(g)
        self.godot["conclusion"] = "success"
        self.parents.append(dict(sha=MAIN))
        self.send(g)

    def test_ordinary(self):
        builder = dict(actor="builder", digest="1"*64, model=rb.ASTRA, effort="high")
        votes = [self.row(rb.OPUS, actor="one", review_id="2"*64, builder=builder),
                 self.row(rb.NEON, actor="two", review_id="3"*64, builder=builder)]
        self.send(votes, expected="success")
        self.send(votes+[dict(votes[0], verdict="CHANGES",effort=None)])
        self.send(votes+[None])
        for change in [dict(actor="builder"),dict(actor="one"),dict(review_id="2"*64),dict(review_id=None)]:
            self.send([votes[0],dict(votes[1],**change)])
        self.send(votes+[dict(votes[0], verdict="REVOKED")])
        self.send([*votes,dict(votes[0], verdict="CHANGES"),votes[0]],expected="success")
        for model in (rb.OPUS, rb.ASTRA, rb.LEGACY, rb.NEON+"-medium", "gpt", ["alias"]):
            self.send([votes[0],self.row(model)])
        self.pr["body"] = ""
        self.send(votes)
        self.pr["user"] = dict(id=19)
        self.send(self.group())
        self.pr["body"] = "Built-by: codex"
        self.send(votes)

    def test_scope_and_missing_archive(self):
        from unittest.mock import patch
        rows = self.group()
        for invalid in ({}, {"pulls": {}}, [], None):
            with patch("pathlib.Path.read_text", autospec=True,
                       side_effect=lambda p: json.dumps(invalid) if p == rc.ARCHIVE else
                       json.dumps({"models": {**rb.FAMILIES, rb.NEON+"-medium":"google"}})):
                self.send(rows)
        self.pr["number"] = self.event["issue"]["number"] = 36
        rows[-1]["pull_number"] = 36
        self.send(rows)
        self.setup_case(21)
        self.pr["user"] = dict(id=19)
        self.send(self.group())
        self.setup_case(21)
        self.pr["head"]["sha"] = self.head = BASE
        self.send(self.group())

    def test_no_dispatch_approval_and_no_candidate_checkout(self):
        workflow = (rb.ROOT/rb.WORKFLOW).read_text()
        self.assertIn("issue_comment:", workflow)
        self.assertIn("actions: read", workflow)
        self.assertIn("types: [created, edited, deleted]", workflow)
        notice = (rb.ROOT/".github/workflows/review-metadata.yml").read_text()
        self.assertIn("permissions: {}", notice)
        self.assertNotIn("checkout", notice)
        with self.assertRaises(ValueError):
            rc.consume(self.api, "repository_dispatch", dict(self.event, sender=OWNER, action=rb.EVENT,
                       client_payload=dict(route="APPROVALS")), MAIN, 41)
        self.assertFalse(self.out)

    def test_read_only_preflight(self):
        from base64 import b64encode
        self.send([])
        status = dict(self.out[0], creator=dict(login="github-actions[bot]"))
        run = dict(path=rb.WORKFLOW, workflow_id=8, head_sha=MAIN, event="issue_comment",
                   run_attempt=1, status="completed", conclusion="failure")
        api = {"": dict(self.event["repository"], permissions=dict(push=True)),
               "actions/workflows/review-bound.yml": dict(id=8, path=rb.WORKFLOW, state="active"),
               "actions/runs/41": run, "commits/"+self.head+"/statuses?per_page=100": [status]}
        def get(path):
            if path.startswith("contents/"):
                return dict(content=b64encode((rb.ROOT/path[9:].split("?")[0]).read_bytes()))
            return api[path] if path in api else self.api(path)
        plan = [rb.ASTRA+"@high",rb.OPUS+"@high",rb.NEON+"@high"]
        rc.preflight(get, OWNER["id"], 21, plan)
        for invalid in [[*plan[:2], rb.NEON+"@medium"], [*plan[:2], rb.NEON+"-medium@high"],
                        [rb.ASTRA+"@medium", *plan[1:]], plan[:2], ["external",*plan[1:]], [*plan[:2], plan[0]], ["codex@high",*plan[1:]]]:
            with self.assertRaises(ValueError):
                rc.preflight(get, OWNER["id"], 21, invalid)
        with self.assertRaises(ValueError):
            rc.preflight(get, 12, 21, plan)
        run["conclusion"] = "startup_failure"
        with self.assertRaises(ValueError):
            rc.preflight(get, OWNER["id"], 21, plan)
        run["conclusion"] = "failure"
        self.pr["body"] += "changed"
        with self.assertRaises(ValueError):
            rc.preflight(get, OWNER["id"], 21, plan)

        # Astra can review an external author independently, but only at high or stronger.
        self.pr.update(user=dict(id=19), body="Contribution")
        self.send([])
        status.update(self.out[0])
        rc.preflight(get, OWNER["id"], 21, ["external", plan[1], rb.ASTRA+"@high"])
        with self.assertRaises(ValueError):
            rc.preflight(get, OWNER["id"], 21, ["external", plan[1], rb.ASTRA+"@medium"])

    def test_external_path_and_unsupported_declarations(self):
        self.pr.update(user=dict(id=19), body="Contribution")
        self.meta.update(author_model="external", pr_body_sha256=hashlib.sha256(b"Contribution").hexdigest())
        del self.meta["author_effort"]
        votes = [self.row(rb.OPUS, actor="one", review_id="2"*64),
                 self.row(rb.NEON, actor="two", review_id="3"*64)]
        self.send(votes, expected="success")
        self.pr["user"] = OWNER
        self.send(votes)
        for body in [BODY+"\nBuilt-by: codex", BODY.replace("high","low"),
                     BODY.replace(rb.ASTRA,rb.LEGACY), BODY.replace(rb.ASTRA,"gpt-6.3")]:
            with self.assertRaises(ValueError):
                rc.author(dict(self.pr,body=body),OWNER)

    def test_history_cannot_use_unverified_proof_or_missing_source(self):
        self.setup_case(22)
        for field, value in [("before","PASS"),("after","FAIL"),("test"," "),("id","unverified")]:
            g = self.group()
            g[-1]["fixes"][0][field] = value
            self.send(g)
        g = self.group()
        del g[1]["review_id"]
        self.send(g)
        g = self.group()
        g[-1]["rounds"].pop(0)
        self.send(g)

    def test_ambiguous_and_changed_evidence(self):
        self.send(self.group(),expected="success")
        self.out.clear()
        def ambiguous(path, body=None):
            if path.startswith("pulls?"):
                return [self.pr,dict(self.pr,number=9)]
            return self.api(path,body)
        self.assertFalse(rc.consume(ambiguous,"issue_comment",self.event,MAIN,41))
        reads = []
        def changed(path, body=None):
            if path.startswith("issues/"):
                reads.append(path)
                if len(reads) > 1:
                    return []
            return self.api(path,body)
        self.assertFalse(rc.consume(changed,"issue_comment",self.event,MAIN,41))
        self.assertEqual([s["state"] for s in self.out],["failure","failure"])
        self.pr["state"] = "closed"
        rc.consume(self.api,"issue_comment",self.event,MAIN,41)
        self.assertEqual(len(self.out),2)

    def test_refresh_after_main_advances(self):
        for number in (21, 22):
            with self.subTest(pr=number):
                self.setup_case(number)
                group = self.group()
                earlier = dict(group[-1], target_sha=self.pin["base"])
                self.send(group[:-1] + [earlier])  # Stale until the owner attests again.
                self.send(group[:-1] + [earlier, group[-1]], expected="success")

    def test_refresh_cannot_skip_or_rewrite_evidence(self):
        self.setup_case(22)
        group = self.group()
        earlier = dict(group[-1], target_sha=self.pin["base"])
        for change in (dict(evidence_sha256="e"*64), dict(round=3.0), dict(fixes=[]),
                       dict(verdict="REVOKED"), dict(target_sha=MAIN), dict(target_sha="bad"),
                       dict(check_run_id=84), dict(pr_body_sha256="d"*64)):
            self.send(group[:-1] + [dict(earlier, **change), group[-1]])
        self.send(group[:5] + [earlier] + group[5:])
        refreshed = group[:-1] + [earlier, group[-1]]
        self.send(refreshed[:-1] + [self.row(rb.OPUS, "CHANGES"), group[-1]])
        self.send(refreshed, lambda c: c[-2].update(updated_at="edited"))
        self.godot["conclusion"] = "failure"
        self.send(refreshed)

    def test_refresh_requires_verified_forward_ancestry(self):
        from unittest.mock import patch
        group = self.group()
        previous = self.pin["base"]
        refreshed = group[:-1] + [dict(group[-1], target_sha=previous), group[-1]]
        compare = rb.comparison
        for pair in [(previous, MAIN), (previous, self.head)]:
            def unavailable(get, left, right):
                if (left, right) == pair:
                    return "f"*40
                return compare(get, left, right)
            with patch.object(rb, "comparison", unavailable):
                self.send(refreshed)

    def test_godot_completion_rechecks_correction(self):
        self.setup_case(22)
        self.send(self.group(), expected="success")
        self.godot["conclusion"] = "failure"
        event = dict(self.event, workflow_run=self.godot)
        self.assertFalse(rc.consume(self.api, "workflow_run", event, MAIN, 42))
        self.assertEqual([s["state"] for s in self.out], ["success", "failure"])
        name = (rb.ROOT/self.godot["path"]).read_text().splitlines()[0].removeprefix("name: ")
        workflow = (rb.ROOT/rb.WORKFLOW).read_text()
        triggers = workflow.split("  workflow_run:\n", 1)[1].split("\n\n", 1)[0]
        self.assertIn("types: [completed]", triggers)
        self.assertIn(name, triggers.split("workflows: [")[1].split("]")[0].split(", "))

    def test_campaign_high_minimum(self):
        # Keep the reviewer independent of the builder when testing Astra.
        for model in (rb.ASTRA, rb.NEON):
            with self.subTest(model=model):
                self.pr.update(user=dict(id=19), body="Contribution")
                self.meta.update(author_model="external", pr_body_sha256=hashlib.sha256(b"Contribution").hexdigest())
                self.meta.pop("author_effort", None)
                first = self.row(rb.OPUS, actor="one", review_id="2"*64)
                second = self.row(model, actor="two", review_id="3"*64)
                self.send([first, second], expected="success")
                self.send([first, dict(second, effort="medium")])
                self.send([first, dict(second, reviewer_model=rb.NEON+"-medium")])
                self.send([first, dict(second, reviewer_model=rb.LEGACY)])
