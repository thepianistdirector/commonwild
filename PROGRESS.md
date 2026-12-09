# Commonwild Progress

Factual snapshot of repository state and verified checks. Updated on every milestone PR.

## Current status (2026-12-08)

- **Stage:** Quarter 1 planned as six two-week waves (50 quests, Dec 8 2026 to Mar 1 2027) on Tanduna, plus five starter quests already open for contributors. No playable build exists yet.
- **License detection:** Verified via GitHub API (`gh api repos/thepianistdirector/commonwild/license --jq .license.spdx_id` returns `AGPL-3.0`; canonical GNU AGPLv3 file preserved intact).
- **Owner direction recorded:** Bold 4-quarter 12-month vision (First Bell slice -> Living Ecology & Adaptive Score -> Creator Commons -> Living Atlas), initial audience (Godot/GDScript devs + indie artists/musicians/writers in 2–4 player groups), `v0.1` proof (deterministic 3-day First Bell loop over LAN/direct with save/resume), hard out-of-scope boundaries (combat and monetization only; community servers/relays open for future owner-approved phases), and public-repo GitHub Actions CI on `ubuntu-latest`.
- **Tracking issue:** [#1](https://github.com/thepianistdirector/commonwild/issues/1)

## Milestone task ledger

- **T1 — Contributor-ready docs, ambitious 4-quarter roadmap, owner direction, and baseline CI:** Merged ([#2](https://github.com/thepianistdirector/commonwild/pull/2)).
- **T2 — Tanduna contributor quests catalog and GitHub issues:** Merged ([#3](https://github.com/thepianistdirector/commonwild/pull/3)).
- **T3 — Godot 4.7.2 project scaffold and headless test harness:** Merged ([#4](https://github.com/thepianistdirector/commonwild/pull/4)): scaffold (`project.godot`, `sim/version.gd`, `tests/run_tests.gd`, `tests/test_smoke.gd`, `.github/workflows/godot-tests.yml`).
- **T4 — Quarter plan, readable roadmap and project images:** Merged ([#17](https://github.com/thepianistdirector/commonwild/pull/17)). The vision and quarters are in `tanduna/roadmap.json`.
- **T5 — Published quarter plan:** This PR. The six waves (50 quests: CW-Q06 to Q09 and CW-Q13 to Q58) are published on Tanduna as plan `tpub_e54000b9c895f3cf1e20eda8e633e092` (proposal `prp_35929c206d12ee3de3fcc191bb313ec8`, approved), with the review's dependency and scope fixes applied. `tanduna/quests.json` and `tanduna/quarter-plan.json` carry the published task ids and dependencies. The five starters (CW-Q02 to Q05 and CW-Q12) stay open in their own published plan.
- **Simulation core and everything after it:** Not started. It is now split into contributor quests (waves 1 to 6). An unreviewed draft of RNG, snapshot hash and command processor is parked on branch `wip/T4-sim-core`; its tests have not run, and it overlaps quests CW-Q02 and CW-Q13.

## Verified checks

- `python3 scripts/validate_repo.py` — checks required contributor files, `LICENSE` AGPLv3 header/version, expected section/id markers in `README.md`/`ROADMAP.md`/`AGENTS.md`, `.github/review-models.json` schema, and hygiene (no local paths or secrets).
- `godot --headless --path . --script res://tests/run_tests.gd` — runs headless GDScript suites in GitHub Actions CI (`ubuntu-latest`, Godot 4.7.2) and fails non-zero if 0 tests match a filter.
