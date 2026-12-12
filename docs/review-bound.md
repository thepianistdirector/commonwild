# Review evidence on Commonwild

The trusted reader adapts the [Build Commons record contract](https://github.com/thepianistdirector/build-commons/blob/83ac4e327a241276479d77bacda5b25272d54f85/.github/review-bound.md) in local Python. No code is fetched from that repository at runtime. The default branch must receive an independent review before installation. Policy PR #36 cannot install or authorize itself.

## Before spending a review round

Run this read-only command in an up-to-date trusted main checkout with the owner's existing GitHub CLI connection. Substitute the actual PR number, builder and two independent reviewers.

```sh
python3 -I scripts/review_bound.py preflight PR_NUMBER gpt-6.3-astra@high claude-opus-5-5@high gemini-4-neon@high
```

Stop on a nonzero exit. The check compares installed code, workflow files, policy and archive byte for byte. It checks the current PR, precise model plan, owner access to the unlocked comment path and a real first-attempt consumer run at the default tip. A current missing-approvals failure proves readiness. An absent status, invalid evidence or startup failure blocks the audit. Repeat after changes. The probe grants no approval.

Use one exact `Built-by:` model line and one `Built-by-effort:` line. Use high effort, or high or xhigh for `gpt-6.3-astra`. Use the literal `external` argument only for a non-owner contributor without a model or effort declaration. Keep historical IDs including `gpt-6.2-astra` unchanged in history. Never infer current authorship from a tool name, a draft summary or a model family.

## Evidence channel

The owner first verifies the original reports privately. Post each genuine record as a separate, unedited PR conversation comment beginning with `<!-- review-bound v1 -->` followed by exactly one fenced JSON object tagged `json`. Never post private reports, identities, credentials or session links. Keep objections. A new bound objection withdraws the corresponding vote. A malformed record cannot grant approval.

Comment creation, edits and deletion wake the default-branch reader. Completion of Repository Validation or Godot Headless Tests and a permissionless PR edit notification also request a fresh read. The old owner dispatch can only request a refresh via PREFLIGHT. Dispatch payloads supply no votes. No candidate code or artifacts run with status authority. The only write is the `review-bound` commit status.

- Every record binds the full `head_sha`, actual merge base `base_sha`, `pr_body_sha256` (lowercase SHA-256 of trimmed UTF-8 description), `author_model`, `author_effort` and integer `round` from 1 through 3. External authors omit effort. An owner attestation binds a declaration. A digest alone proves nothing.
- Reviews include `reviewer_model`, `effort`, `verdict` and a list of stable finding IDs in `findings`. For ordinary approvals supply distinct anonymous reviewer `actor` codes, distinct full SHA-256 `review_id` receipts, and the same original `builder` object (actor, model, effort, digest) for modeled work. Two independent families must approve the current revision with no open findings. Neither can share the builder family.
- A normal `BUILDER_FIXED` disposition references the three original rounds and corrections below. It supplies no vote. Preserve all prior verdicts. Never start a fourth round or manufacture a missing receipt.

## Restricted historical batch

[Archive](../.github/grouped-reviews.json) · Owner decision `2026-12-12-tanduna-oss-tanduna-bc73-rollout-fc0f36`. The archive pins only #21 and #22. Only original, owner-authored Commonwild PRs targeting main qualify. An empty archive disables this route. The supplementary Astra result cannot act as an independent approval.

For this batch every reviewer comment uses the pinned provider digest for its round as `review_id`. Record the exact author, effort, reviewed head, merge base and current description hash throughout. The final owner comment has no reviewer model. Include `repo`, `pull_number`, live `target_sha`, `mode` set to `neon-quota-outage`, full `evidence_sha256`, `quota_evidence_sha256`, round 3 and the current binding. The owner must verify the PR-specific evidence against the source receipts. Keep the original reviews together in order. Never edit or omit a record.

If main advances, the old attestation goes stale. After checking the new target, the owner may append the same final record with only `target_sha` updated. Every prior target must be an ancestor of its successor and retain the pinned merge base with the candidate. A duplicate target, changed field, intervening objection or unverifiable comparison blocks the refresh. The corrected candidate still requires both latest CI results.

- **#21** requires unchanged code. Both Opus APPROVE and supplementary Astra CLEAR must include the pinned evidence digest and empty findings. The final `grouped_review` record uses `verdict` RECORDED and the numeric comment IDs `technical` and `supplementary`.
- **#22** requires all six original comments, with Opus APPROVE and Astra FINDINGS in each round. The final `builder_correction` record uses `verdict` BUILDER_FIXED. Include three ordered `rounds` with round, head_sha, base_sha, technical and supplementary. Supply one entry per distinct finding in `fixes` with id, finding, correction, test, before and after. Start the two observations with `FAIL` and `PASS` respectively and give the concrete results. Include `reviewed_parent`, a factual `checks` summary and `check_run_id` for the Repository Validation workflow run. The corrected head must have exactly that one reviewed parent. The reader checks the latest successful Repository Validation and Godot Headless Tests runs on the exact PR and SHA.

Recheck the live target and integration result before any merge. Ordinary CI, published model constraints, human review and Gauntlet remain separate gates. [Regression fixtures](../tests/python/test_review_comments.py) use synthetic comments and must never be submitted.
