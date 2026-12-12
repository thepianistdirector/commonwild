# Review evidence on Commonwild

A coordinator checks the source reports and keeps the original receipts privately. GitHub authenticates the repository owner sending the evidence. The owner attests which people or agents did the work and which tests ran. A digest identifies an original record. It cannot establish its truth. Never send private reports, names, credentials or session links.

## Before an audit

1. Use the consumer installed on the default branch. A pending policy PR cannot authorize itself. The workflow reads only the default commit and live GitHub metadata. It never reads PR text, candidate policies or job artifacts.
2. The owner uses GitHub's [repository dispatch](https://docs.github.com/en/rest/repos/repos#create-a-repository-dispatch-event) with event type `commonwild-review-v1` and the `PREFLIGHT` payload below. The owner is the courier. Reviewer identities must be independent of the builder. Do not issue a new grant for this step.
3. Wait for the run to finish. From current trusted main, run `python3 -I scripts/review_bound.py preflight PR_NUMBER`. A zero exit requires an active workflow and a successful, first-attempt owner probe through the receipt path. It checks the pending commit status against the actual run and PR. Stop if unavailable or stale. Keep the same model plan. Repeat the preflight after any change.

## Record format

Send one JSON object as `client_payload`. Keep the original review labels and identities. [Offline test fixtures](../tests/python/test_review_bound.py) illustrate the exact structure. Never submit fixtures.

- Every route includes `binding`, `builder` and `route`. Binding contains integer `pr` and GitHub PR `author_id`, target branch `target`, and full lowercase SHA values for `head`, target tip `base` and `merge_base`. GitHub's compare result determines the merge base.
- Each participant has a stable anonymous `actor` code, exact `model`, `effort` and a distinct 64-character lowercase SHA-256 `digest` of the corresponding execution record. Keep historical builders unchanged. When a commit is reviewed twice, reuse its original builder record. A previous `gpt-6.2-astra` identity belongs only in the original round. Current OpenAI work uses `gpt-6.3-astra` at `high` or `xhigh`.
- `PREFLIGHT` adds `reviewers`, two objects with only `model` and `effort`. Use `claude-opus-5-5` and `gemini-4-neon` (or its exact `gemini-4-neon-high` ID), each at `high`. Both families must differ from each other and the builder.
- `APPROVALS` adds `approvals`, two independent participant records with the exact current `head`, `merge_base`, `verdict` of `APPROVE` and empty `findings`. Only these approvals can turn the commit status green.
- `BUILDER_FIXED` adds `rounds`, `fix` and `approvals`. Supply exactly three ordered rows with `number`, original target tip `base`, original `builder`, `opus` and supplementary `astra`. Both reports use the participant and review fields above at the actual reviewed head and merge base. Opus verdicts are `APPROVE`, `CHANGES` or `NEEDS_EVIDENCE`. Astra outcomes are `CLEAR`, `FINDINGS` or `UNVERIFIED`. Record the original finding or evidence-gap IDs in `findings`. Keep unresolved or disputed cases outside this route.
- `fix` contains `addressed` covering every finding ID, a factual `change` and two test records, `before` and `after`. Use the same `test` on the third reviewed head and the corrected head, each with its own `head`, `result` (`FAIL` then `PASS`) and `digest`. A verified correction with `approvals` set to `[]` stays pending. Any approvals must meet the full current-head rule. Never manufacture a missing round.

The default-branch workflow posts the `review-bound` commit status. Repository Validation completion reopens the gate for affected heads and targets. Wait for ordinary jobs before sending a record. A shared head is ambiguous. A changed target, failed run, invalid record or missing status blocks integration. Check the live binding again before integration, especially after retargeting. The status is separate from native reviews, CI, published model requirements and Gauntlet.
