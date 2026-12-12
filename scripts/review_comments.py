"""Commonwild adapter for the Build Commons 83ac4e327a24 owner-record contract."""
import hashlib
import json
import re
from urllib.parse import quote

from scripts import review_bound as rb

MARKER = "<!-- review-bound v1 -->"
ARCHIVE = rb.ROOT / ".github/grouped-reviews.json"
REGISTRY = rb.ROOT / ".github/review-models.json"
# Additional immutable history for the sole corrected candidate, PR 22.
PARENTS = ("7ff1ce8716a347a4c49e09f5380cbedd702ed421", "02670bf2ba8e034686c50ac44742ad00d3567fec",
           "f454bcdd201b22927f2f4ae66402ebdb3a4ef6d7")
require = rb.require


def unique(items):
    result = dict(items)
    require(len(result) == len(items))
    return result


def digest(value):
    return rb.hex_id(value, 64)


def family(model, effort):
    require(type(model) is str and model in rb.FAMILIES)
    require(effort == "high" or (model == rb.ASTRA and effort == "xhigh"))
    return rb.FAMILIES[model]


def author(pr, owner):
    body = pr["body"] or ""
    def values(key):
        return [line[len(key):].strip() for line in body.splitlines() if line.startswith(key)]
    names, levels = values("Built-by:"), values("Built-by-effort:")
    identity = dict(pr_body_sha256=hashlib.sha256(body.strip().encode()).hexdigest())
    if not names and not levels:
        require(pr["user"]["id"] != owner["id"] and pr["user"]["id"] > 0)
        return dict(identity, author_model="external"), "external"
    require(len(names) == len(levels) == 1)
    return dict(identity, author_model=names[0], author_effort=levels[0]), family(names[0], levels[0])


def records(get, number, owner):
    result = {}
    page = 1
    while True:
        comments = get(f"issues/{number}/comments?per_page=100&page={page}")
        for comment in comments:
            user = comment["user"]
            if user["id"] != owner["id"] or user["login"].lower() != owner["login"].lower():
                continue
            body = comment["body"].strip()
            if not body.startswith(MARKER):
                continue
            key = comment["id"]
            require(type(key) is int and key > 0 and key not in result)
            require(user["type"] == "User" and comment["created_at"] and
                    comment["created_at"] == comment["updated_at"])
            match = re.fullmatch(re.escape(MARKER) + r"\s*```json\s+(.+?)\s*```", body, re.S)
            require(match and body.count("```") == 2)
            row = json.loads(match[1], object_pairs_hook=unique)
            require(type(row) is dict and type(row.get("round")) is int and 1 <= row["round"] <= 3)
            rb.hex_id(row["head_sha"])
            result[key] = row
        if len(comments) < 100:
            return dict(sorted(result.items()))
        page += 1


def ci(get, final, number, head, parent):
    require(final["reviewed_parent"] == parent and type(final["checks"]) is str and final["checks"].strip())
    commit = get("commits/" + head)
    require(commit["sha"] == head and [p["sha"] for p in commit["parents"]] == [parent])
    key = final["check_run_id"]
    require(type(key) is int and key > 0)
    chosen = get(f"actions/runs/{key}")
    require(chosen["id"] == key)
    check_run(chosen, number, head, "ci")
    for workflow in ("ci", "godot-tests"):
        latest = get(f"actions/workflows/{workflow}.yml/runs?event=pull_request&head_sha={head}&per_page=1")
        run = latest["workflow_runs"][0]
        check_run(run, number, head, workflow)
        if workflow == "ci":
            require(run["id"] == key)


def check_run(run, number, head, workflow):
    require(run["head_sha"] == head and run["event"] == "pull_request")
    require(run["repository"]["full_name"] == run["head_repository"]["full_name"] == rb.REPO)
    require(run["path"] == f".github/workflows/{workflow}.yml" and run["status"] == "completed")
    require(run["conclusion"] == "success" and any(
        p["number"] == number and p["head"]["sha"] == head for p in run["pull_requests"]))


def matches(row, expected):
    return all(type(row.get(k)) is type(v) and row[k] == v for k, v in expected.items())


def history(get, rows, final, bound, target, archive=None):
    """Resolve original comment IDs. Never accept a copied summary as a review."""
    fixed = final["verdict"] == "BUILDER_FIXED"
    steps = final["rounds"] if fixed else [final]
    require(type(steps) is list and len(steps) == (3 if fixed else 1))
    require("reviewer_model" not in final and final["round"] == 3 and matches(final, bound))
    digest(final["evidence_sha256"])
    findings, refs, prior, sources = set(), [], None, set()
    for i, step in enumerate(steps, 1 if fixed else 3):
        head, base = rb.hex_id(step["head_sha"]), rb.hex_id(step["base_sha"])
        require(type(step["round"]) is int and step["round"] == i)
        require(rb.comparison(get, target, head) == base)
        if prior and prior != head:
            require(rb.comparison(get, prior, head) == prior)
        prior = head
        if archive and fixed:
            require(head == PARENTS[i-1] and base == bound["base_sha"])
        for role, key, model in [("opus","technical",rb.OPUS), ("astra","supplementary",rb.ASTRA)]:
            ref = step[key]
            require(type(ref) is int and ref > (refs[-1] if refs else 0))
            refs.append(ref)
            row = rows[ref]
            require(matches(row, dict(bound, head_sha=head, base_sha=base, round=i, reviewer_model=model)))
            require(row["effort"] == "high")
            ids = rb.strings(row["findings"])
            verdict = row["verdict"]
            require(verdict in (("APPROVE", "CHANGES", "NEEDS_EVIDENCE") if role == "opus"
                                else ("CLEAR", "FINDINGS")))
            require(bool(ids) == (verdict not in ("APPROVE", "CLEAR")))
            findings.update(ids)
            if archive:
                source = digest(row["review_id"])
                require(source == archive["sources"][str(i)][role] and source not in sources)
                sources.add(source)
                if not fixed or "evidence_sha256" in row:
                    require(row["evidence_sha256"] == final["evidence_sha256"])
                # The recorded Commonwild rounds all had a technical approval.
                require(verdict == ("APPROVE" if role == "opus" else "FINDINGS" if fixed else "CLEAR"))
    if fixed:
        require(prior != bound["head_sha"] and rb.comparison(get, prior, bound["head_sha"]) == prior)
        require(findings and type(final["fixes"]) is list)
        for fix in final["fixes"]:
            require(fix["id"] in findings)
            findings.remove(fix["id"])
            for key in ("finding", "correction", "test", "before", "after"):
                require(type(fix[key]) is str and fix[key].strip())
            require(re.match(r"^FAIL\b", fix["before"].strip()))
            require(re.match(r"^PASS\b", fix["after"].strip()))
        require(not findings)
    return refs


def archived(get, pr, owner, rows, bound, target, archive):
    number, head = pr["number"], bound["head_sha"]
    require(number in (21, 22) and pr["user"]["id"] == owner["id"])
    require(pr["head"]["repo"]["full_name"] == rb.REPO and pr["base"]["ref"] == "main")
    require(bound["author_model"] == rb.ASTRA and archive["repository"] == rb.REPO)
    pin = archive["pulls"][str(number)]
    key = next(reversed(rows))
    final = rows[key]
    fixed = number == 22
    require(matches(pin, dict(candidate=head, round=3, base=bound["base_sha"], opus="APPROVE",
                              astra="FINDINGS" if fixed else "CLEAR",
                              reviewed=PARENTS[-1] if fixed else head)))
    require(matches(final, dict(mode="neon-quota-outage", repo=rb.REPO, pull_number=number,
                                kind="builder_correction" if fixed else "grouped_review",
                                verdict="BUILDER_FIXED" if fixed else "RECORDED",
                                target_sha=target, evidence_sha256=digest(pin["digest"]),
                                quota_evidence_sha256=digest(archive["quotaEvidence"]))))
    require(pin["digest"] != archive["quotaEvidence"])
    refs = history(get, rows, final, bound, target, archive)
    # Every original review must precede an uninterrupted chain of owner
    # attestations. Only the target can change, and only along forward ancestry.
    require(list(rows)[:len(refs)] == refs)
    successor = target
    for earlier in reversed(list(rows.values())[len(refs):-1]):
        previous = rb.hex_id(earlier["target_sha"])
        require(previous != successor)
        # Preserve JSON types too (for example, true must never replace ID 1).
        expected = dict(final, target_sha=previous)
        require(json.dumps(earlier, sort_keys=True) == json.dumps(expected, sort_keys=True))
        require(rb.comparison(get, previous, successor) == previous)
        require(rb.comparison(get, previous, head) == bound["base_sha"])
        successor = previous
    if fixed:
        ci(get, final, number, head, pin["reviewed"])


def ordinary(votes, bound, pr):
    # Keep the original participant and digest checks for current reviews.
    actors, proofs = {str(pr["user"]["id"])}, set()
    def participant(person, field):
        identity = person["actor"]
        proof = digest(person[field])
        require(type(identity) is str and re.fullmatch("[a-z0-9_-]{1,64}", identity))
        require(identity not in actors and proof not in proofs)
        actors.add(identity)
        proofs.add(proof)
    if bound["author_model"] != "external":
        builder = next(iter(votes.values()))["builder"]
        rb.fields(builder, "actor digest model effort")
        require(builder["model"] == bound["author_model"] and builder["effort"] == bound["author_effort"])
        require(all(row["builder"] == builder for row in votes.values()))
        participant(builder, "digest")
    for row in votes.values():
        participant(row, "review_id")


def decide(get, pr, owner, rows, bound, target, author_family):
    votes = {}
    for key, row in rows.items():
        if row["head_sha"] != bound["head_sha"]:
            continue
        if row["verdict"] == "BUILDER_FIXED":
            refs = history(get, rows, row, bound, target)
            require(refs[-1] < key and author_family != "anthropic")
            continue
        if row.get("kind") == "grouped_review" and row["verdict"] == "RECORDED":
            continue
        model = row.get("reviewer_model")
        provider = rb.FAMILIES.get(model)
        if not provider:
            votes.clear()
            continue
        votes.pop(provider, None)
        if row["verdict"] != "APPROVE" or provider == author_family or not matches(row, bound):
            continue
        require("author_effort" in bound or "author_effort" not in row)
        require(not rb.strings(row.get("findings", [])))
        family(model, row["effort"])
        votes[provider] = row
    if len(votes) >= 2:
        ordinary(votes, bound, pr)
        return "Independent approvals"
    if rows and next(reversed(rows.values())).get("mode") == "neon-quota-outage":
        archived(get, pr, owner, rows, bound, target, json.loads(ARCHIVE.read_text()))
        return "Verified archived pair" if pr["number"] == 21 else "Verified archived correction"
    return "Need independent approvals"


def snapshot(get, number, owner, trusted):
    pr = get(f"pulls/{number}")
    require(pr["state"] == "open" and not pr["merged"] and pr["number"] == number)
    require(pr["base"]["repo"]["full_name"] == rb.REPO and get("commits/main")["sha"] == trusted)
    target = rb.hex_id(get("commits/" + quote(pr["base"]["ref"], safe=""))["sha"])
    head = rb.hex_id(pr["head"]["sha"])
    require([p["number"] for p in rb.open_pulls(get) if p["head"]["sha"] == head] == [number])
    declaration, provider = author(pr, owner)
    bound = dict(declaration, head_sha=head, base_sha=rb.hex_id(rb.comparison(get, target, head)))
    return bound, target, provider, pr["user"]["id"], pr["base"]["ref"], pr["body"]


def verify(request, number, owner, trusted, run_id):
    pr = request(f"pulls/{number}")
    if pr["state"] != "open" or pr["merged"]:
        return True
    head = rb.hex_id(pr["head"]["sha"])
    state, result = "failure", "Invalid or stale evidence"
    try:
        models = json.loads(REGISTRY.read_text())["models"]
        require(models == {**rb.FAMILIES, rb.NEON+"-medium": "google"})
        require(number != 36)
        view = snapshot(request, number, owner, trusted)
        bound, target, provider = view[:3]
        require(bound["head_sha"] == head)
        rows = records(request, number, owner)
        message = decide(request, pr, owner, rows, bound, target, provider)
        require(records(request, number, owner) == rows and snapshot(request, number, owner, trusted) == view)
        result = rb.description(message, dict(bound, target=target, pr=number))
        if message != "Need independent approvals":
            state = "success"
    except (KeyError, ValueError, TypeError, IndexError, OSError, rb.http.client.HTTPException):
        pass
    current = request(f"pulls/{number}")
    if current["state"] != "open" or current["merged"] or current["head"]["sha"] != head:
        return True
    if (current["body"], current["user"]["id"], current["base"]["ref"]) != (
            pr["body"], pr["user"]["id"], pr["base"]["ref"]):
        state, result = "failure", "Changed during verification"
    status = dict(context="review-bound", description=result, state=state, target_url=rb.RUN_URL + str(run_id))
    rb.report_status(request, head, status)
    return state == "success"


def consume(request, event_name, event, trusted, run_id):
    repo = event["repository"]
    owner = repo["owner"]
    require(repo["full_name"] == rb.REPO and repo["default_branch"] == "main")
    require(owner["login"].lower() == rb.REPO.split("/")[0] and type(owner["id"]) is int)
    if event_name == "issue_comment":
        if "pull_request" not in event["issue"]:
            return True
        numbers = [event["issue"]["number"]]
    elif event_name == "repository_dispatch":
        probe = rb.payload(event)
        require(probe["route"] == "PREFLIGHT")
        numbers = [probe["binding"]["pr"]]
    else:
        require(event_name == "workflow_run")
        sha = rb.hex_id(event["workflow_run"]["head_sha"])
        numbers = [p["number"] for p in rb.open_pulls(request) if sha in (p["head"]["sha"], p["base"]["sha"])]
    results = []
    for number in numbers:
        require(type(number) is int and number > 0)
        results.append(verify(request, number, owner, trusted, run_id))
    return all(results)


def preflight(get, account, number, plan):
    """Verify the live comment path, exact intended models and an actual current consumer run."""
    from base64 import b64decode
    repo = get("")
    owner = repo["owner"]
    require(repo["full_name"] == rb.REPO and repo["default_branch"] == "main")
    require(number != 36)
    require(account == owner["id"] and repo["permissions"]["push"] is True)
    trusted = rb.hex_id(get("commits/main")["sha"])
    require(not get(f"pulls/{number}").get("locked"))
    view = snapshot(get, number, owner, trusted)
    bound, target, provider = view[:3]
    workflow = get("actions/workflows/review-bound.yml")
    require(workflow["path"] == rb.WORKFLOW and workflow["state"] == "active")
    for path in [rb.WORKFLOW, ".github/workflows/review-metadata.yml", ".github/review-models.json",
                 ".github/grouped-reviews.json", "scripts/review_comments.py", "scripts/review_bound.py"]:
        data = get(f"contents/{path}?ref={trusted}")
        require(b64decode(data["content"]) == (rb.ROOT/path).read_bytes())
    require(json.loads(REGISTRY.read_text())["models"] == {**rb.FAMILIES, rb.NEON+"-medium": "google"})
    expected = "external" if provider == "external" else bound["author_model"]+"@"+bound["author_effort"]
    require(len(plan) == 3 and plan[0] == expected)
    families = {provider}
    for role in plan[1:]:
        model, _, effort = role.partition("@")
        families.add(family(model, effort))
    require(len(families) == 3)
    records(get, number, owner)
    statuses = get("commits/" + bound["head_sha"] + "/statuses?per_page=100")
    latest = next((s for s in statuses if s["context"] == "review-bound"), None)
    require(latest and latest["creator"]["login"] == "github-actions[bot]")
    link = latest["target_url"]
    require(link.startswith(rb.RUN_URL) and link[len(rb.RUN_URL):].isdigit())
    labels = {"failure": ["Need independent approvals"],
              "success": ["Independent approvals", "Verified archived pair", "Verified archived correction"]}
    require(latest["description"] in [rb.description(label, dict(bound, target=target, pr=number))
                                      for label in labels.get(latest["state"], [])])
    run = get("actions/runs/" + link[len(rb.RUN_URL):])
    require(run["path"] == rb.WORKFLOW and run["workflow_id"] == workflow["id"] and run["head_sha"] == trusted)
    require(run["event"] in ("issue_comment", "workflow_run") and run["run_attempt"] == 1)
    require(run["status"] == "completed" and run["conclusion"] == latest["state"])
    require(snapshot(get, number, owner, trusted) == view and not get(f"pulls/{number}").get("locked"))
