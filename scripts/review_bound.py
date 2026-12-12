"""Check owner-attested review records against GitHub, using only default-branch code."""
import hashlib
import http.client
import json
import os
from pathlib import Path
import re
import sys
import urllib.request

REPO = "thepianistdirector/commonwild"
EVENT = "commonwild-review-v1"
WORKFLOW = ".github/workflows/review-bound.yml"
ROOT = Path(__file__).resolve().parents[1]
OPUS, ASTRA, NEON = "claude-opus-5-5", "gpt-6.3-astra", "gemini-4-neon"
FAMILIES = {OPUS: "anthropic", ASTRA: "openai", NEON: "google", NEON + "-high": "google"}
LEGACY = "gpt-6.2-astra"


def require(condition):
    if not condition:
        raise ValueError("Incomplete or inconsistent review evidence")


def fields(obj, names):
    require(isinstance(obj, dict) and set(obj) == set(names.split()))


def strings(items):
    require(isinstance(items, list) and all(isinstance(x, str) and x.strip() for x in items))
    require(len(items) == len(set(items)))
    return set(items)


def hex_id(value, length=40):
    require(isinstance(value, str) and re.fullmatch("[a-f0-9]{%d}" % length, value))
    require(value != "0" * length)
    return value


def payload(event):
    repo, sender = event["repository"], event["sender"]
    require(repo["full_name"] == REPO and repo["default_branch"] == "main")
    require(sender.get("type") == "User" and sender.get("id") == repo["owner"]["id"])
    require(event["action"] == EVENT)
    return event["client_payload"]


def decide(record, live, models, common_base):
    """Owner attests the raw identities and evidence digests. History never grants approval."""
    require(isinstance(record, dict) and record.get("binding") == live)
    require(all(type(record["binding"][k]) is int for k in ("pr", "author_id")))
    route = record.get("route")
    keys = "binding builder route "
    if route == "PREFLIGHT":
        fields(record, keys + "reviewers")
    elif route == "BUILDER_FIXED":
        fields(record, keys + "approvals rounds fix")
    else:
        require(route == "APPROVALS")
        fields(record, keys + "approvals")
    used = set()

    def proof(item):
        digest = hex_id(item["digest"], 64)
        require(digest not in used)
        used.add(digest)

    def identity(item, allowed, historical=False):
        model = item["model"]
        require(model in allowed and item["effort"] in ("high", "xhigh"))
        if model != LEGACY:
            require(models.get(model) == FAMILIES[model])
        else:
            require(historical)
        if model != ASTRA:
            require(item["effort"] == "high")
        return "openai" if model == LEGACY else models[model]

    def person(item, allowed, historical=False):
        require(isinstance(item["actor"], str) and re.fullmatch("[a-z0-9_-]{1,64}", item["actor"]))
        proof(item)
        return identity(item, allowed, historical)

    builders = {str(live["author_id"])}
    builder_families = set()

    def independent(pair):
        require(isinstance(pair, list) and len(pair) == 2)
        families = builder_families.copy()
        for reviewer in pair:
            family = identity(reviewer, (OPUS, NEON, NEON + "-high"))
            require(family not in families)
            families.add(family)

    person_keys = "actor model effort digest"
    builder = record["builder"]
    fields(builder, person_keys)
    builder_families.add(person(builder, FAMILIES))
    builders.add(builder["actor"])
    if route == "PREFLIGHT":
        independent(record["reviewers"])
        for reviewer in record["reviewers"]:
            fields(reviewer, "model effort")
        return "Preflight"

    def report(item, allowed, verdicts):
        fields(item, person_keys + " verdict findings head merge_base")
        person(item, allowed)
        require(item["actor"] not in builders)
        require(item["verdict"] in verdicts)
        issues = strings(item["findings"])
        if item["verdict"] in ("APPROVE", "CLEAR"):
            require(not issues)
        else:
            require(issues)
        return issues

    if route == "BUILDER_FIXED":
        rounds = record["rounds"]
        require(isinstance(rounds, list) and len(rounds) == 3)
        findings, prior, prior_builder = set(), None, None
        for i, row in enumerate(rounds, 1):
            fields(row, "number base builder opus astra")
            require(type(row["number"]) is int and row["number"] == i)
            original, opus, astra = row["builder"], row["opus"], row["astra"]
            fields(original, person_keys)
            head, base = hex_id(opus["head"]), hex_id(opus["merge_base"])
            # Two reviews can cover the same commit and original execution.
            if head == prior:
                require(all(original[k] == prior_builder[k] for k in ("actor", "model", "effort")))
            if head != prior or original != prior_builder:
                original_family = person(original, (*FAMILIES, LEGACY), historical=True)
                require(original_family != models.get(OPUS))
                builders.add(original["actor"])
                builder_families.add(original_family)
            findings |= report(opus, [OPUS], ("APPROVE", "CHANGES", "NEEDS_EVIDENCE"))
            findings |= report(astra, [ASTRA], ("CLEAR", "FINDINGS", "UNVERIFIED"))
            require(opus["actor"] != astra["actor"] and astra["effort"] == "high")
            require(head == astra["head"] and base == astra["merge_base"])
            require(base != head and common_base(hex_id(row["base"]), head) == base)
            require(not prior or prior == head or common_base(prior, head) == prior)
            prior, prior_builder = head, original
        require(findings and prior != live["head"] and common_base(prior, live["head"]) == prior)
        fix = record["fix"]
        fields(fix, "addressed change before after")
        require(strings(fix["addressed"]) == findings)
        require(isinstance(fix["change"], str) and fix["change"].strip())
        for key, sha, result in [("before", prior, "FAIL"), ("after", live["head"], "PASS")]:
            test = fix[key]
            fields(test, "head result test digest")
            require(test["head"] == sha and test["result"] == result)
            require(isinstance(test["test"], str) and test["test"].strip())
            proof(test)
        require(fix["before"]["test"] == fix["after"]["test"])
        if record["approvals"] == []:
            return "Correction recorded"

    pair = record["approvals"]
    independent(pair)
    require(pair[0]["actor"] != pair[1]["actor"])
    for item in pair:
        report(item, FAMILIES, ["APPROVE"])
        require(item["head"] == live["head"] and item["merge_base"] == live["merge_base"])
    return "Approved"


RUN_URL = f"https://github.com/{REPO}/actions/runs/"


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def api(path, body=None):
    # Never follow redirects or use URLs from the event.
    url = f"https://api.github.com/repos/{REPO}" + ("/" + path if path else "")
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "commonwild-review-bound"}
    if os.getenv("GITHUB_ACTIONS") == "true" and sys.argv[1:] == ["consume"]:
        headers["Authorization"] = "Bearer " + os.environ["GITHUB_TOKEN"]
    data = None if body is None else json.dumps(body).encode()
    headers["Content-Type"] = "application/json"
    request = urllib.request.Request(url, data=data, headers=headers)
    with urllib.request.build_opener(NoRedirect).open(request, timeout=20) as response:
        return json.load(response)


def comparison(get, base, head):
    return get(f"compare/{hex_id(base)}...{hex_id(head)}?per_page=1")["merge_base_commit"]["sha"]


def binding(get, number):
    require(type(number) is int and number > 0)
    pr = get(f"pulls/{number}")
    require(pr["state"] == "open" and pr["number"] == number)
    require(pr["base"]["repo"]["full_name"] == REPO)
    head, base = pr["head"]["sha"], pr["base"]["sha"]
    common = hex_id(comparison(get, base, head))
    return dict(pr=number, author_id=pr["user"]["id"], head=head, base=base,
                target=pr["base"]["ref"], merge_base=common)


def description(result, live):
    fingerprint = hashlib.sha256(json.dumps(live, sort_keys=True).encode()).hexdigest()
    return f"{result} for #{live['pr']} {fingerprint}"


def preflight(get, number):
    """Require an actual successful owner probe through the installed consumer."""
    live = binding(get, number)
    workflow = get("actions/workflows/review-bound.yml")
    require(workflow["path"] == WORKFLOW and workflow["state"] == "active")
    statuses = get("commits/" + live["head"] + "/statuses?per_page=100")
    latest = next((s for s in statuses if s["context"] == "review-bound"), None)
    require(latest and latest["state"] == "pending" and latest["description"] == description("Preflight", live))
    require(latest["creator"]["login"] == "github-actions[bot]")
    link = latest["target_url"]
    require(isinstance(link, str) and link.startswith(RUN_URL) and link[len(RUN_URL):].isdigit())
    run = get("actions/runs/" + link[len(RUN_URL):])
    repo = get("")
    require(repo["default_branch"] == "main" and repo["full_name"] == REPO)
    require(run["path"] == WORKFLOW and run["head_sha"] == get("commits/main")["sha"])
    require(run["event"] == "repository_dispatch" and run["actor"]["id"] == repo["owner"]["id"])
    require(run["conclusion"] == "success" and run["run_attempt"] == 1)
    require(binding(get, number) == live)


def open_pulls(get):
    page = 1
    while True:
        pulls = get(f"pulls?state=open&per_page=100&page={page}")
        yield from pulls
        if len(pulls) < 100:
            return
        page += 1


def report_status(request, head, status):
    require(status["context"] == "review-bound")
    created = request("statuses/" + hex_id(head), status)
    require(all(created.get(k) == v for k, v in status.items()))


def deliver(request, event_name, event, trusted_sha, run_id):
    """Replay the legacy dispatch contract against offline fixtures only."""
    require(request is not api)
    require(request("commits/main")["sha"] == trusted_sha)
    if event_name == "repository_dispatch":
        record = payload(event)
        numbers = [record["binding"]["pr"]]
    else:
        require(event_name == "workflow_run")
        record = None
        sha = event["workflow_run"]["head_sha"]
        numbers = [pr["number"] for pr in open_pulls(request) if sha in (pr["head"]["sha"], pr["base"]["sha"])]
    models = json.loads((ROOT / ".github/review-models.json").read_text())["models"]
    for number in numbers:
        live = binding(request, number)
        result = "Waiting for evidence"
        if record is not None:
            try:
                # Commit statuses are shared by all PRs pointing to the same SHA.
                owners = [p["number"] for p in open_pulls(request) if p["head"]["sha"] == live["head"]]
                require(owners == [number])
                result = decide(record, live, models, lambda base, head: comparison(request, base, head))
            except (ValueError, TypeError, KeyError, IndexError):
                result = "Evidence rejected"
        state = {"Approved": "success", "Evidence rejected": "failure"}.get(result, "pending")
        status = dict(context="review-bound", description=description(result, live),
                      state=state, target_url=RUN_URL + str(run_id))
        require(request("commits/main")["sha"] == trusted_sha and binding(request, number) == live)
        report_status(request, live["head"], status)
        require(state != "failure")


if __name__ == "__main__":
    import subprocess
    sys.path.insert(0, str(ROOT))
    from scripts import review_comments

    try:
        if sys.argv[1:] == ["consume"]:
            require(os.environ["GITHUB_REPOSITORY"] == REPO and os.environ["GITHUB_REF"] == "refs/heads/main")
            require(os.environ["GITHUB_RUN_ATTEMPT"] == "1")
            require(review_comments.consume(api, os.environ["GITHUB_EVENT_NAME"],
                    json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text()),
                    os.environ["GITHUB_SHA"], int(os.environ["GITHUB_RUN_ID"])))
        else:
            require(len(sys.argv) == 6 and sys.argv[1] == "preflight")
            def read(path):
                return json.loads(subprocess.check_output(
                    ["gh", "api", "--method", "GET", path], stderr=subprocess.DEVNULL, timeout=30))
            def get(path):
                return read("repos/" + REPO + ("/" + path if path else ""))
            review_comments.preflight(get, read("user")["id"], int(sys.argv[2]), sys.argv[3:])
            print("Owner probe verified for this PR and base. No review has been granted.")
    except (KeyError, TypeError, ValueError, OSError, subprocess.SubprocessError, http.client.HTTPException):
        sys.exit("Review binding unavailable or invalid. Stop before launching an audit.")
