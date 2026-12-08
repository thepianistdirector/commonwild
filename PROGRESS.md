# Commonwild Progress

Factual snapshot of repository state and verified checks. Updated on every milestone PR.

## Current status (2026-12-08)

- **Stage:** Quarter 1 planned and published as eight waves of quests on Tanduna; Wave 1 (`First Bell` starters) open for contributors. No playable build exists yet.
- **License detection:** Verified via GitHub API (`gh api repos/thepianistdirector/commonwild/license --jq .license.spdx_id` returns `AGPL-3.0`; canonical GNU AGPLv3 file preserved intact).
- **Owner direction recorded:** Bold 4-quarter 12-month vision (First Bell slice -> Living Ecology & Adaptive Score -> Creator Commons -> Living Atlas), initial audience (Godot/GDScript devs + indie artists/musicians/writers in 2–4 player groups), `v0.1` proof (deterministic 3-day First Bell loop over LAN/direct with save/resume), hard out-of-scope boundaries (combat and monetization only; community servers/relays open for future owner-approved phases), and public-repo GitHub Actions CI on `ubuntu-latest`.
- **Tracking issue:** [#1](https://github.com/thepianistdirector/commonwild/issues/1)

## Milestone task ledger

- **T1 — Contributor-ready docs, ambitious 4-quarter roadmap, owner direction, and baseline CI:** Merged ([#2](https://github.com/thepianistdirector/commonwild/pull/2)).
- **T2 — Tanduna contributor quests catalog and GitHub issues:** Merged ([#3](https://github.com/thepianistdirector/commonwild/pull/3)).
- **T3 — Godot 4.7.2 project scaffold and headless test harness:** Merged ([#4](https://github.com/thepianistdirector/commonwild/pull/4)): scaffold (`project.godot`, `sim/version.gd`, `tests/run_tests.gd`, `tests/test_smoke.gd`, `.github/workflows/godot-tests.yml`).
- **T4 — Quarter plan, readable roadmap and project images:** This PR. The quarter's waves and quests (CW-Q02 to CW-Q46) are on Tanduna and in `tanduna/quests.json`.
- **Simulation core and everything after it:** Not started. It is now split into contributor quests (waves 2 to 8). An unreviewed draft of RNG, snapshot hash and command processor is parked on branch `wip/T4-sim-core`; its tests have not run, and it overlaps quests CW-Q02 and CW-Q13.

## Verified checks

- `python3 scripts/validate_repo.py` — checks required contributor files, `LICENSE` AGPLv3 header/version, expected section/id markers in `README.md`/`ROADMAP.md`/`AGENTS.md`, `.github/review-models.json` schema, and hygiene (no local paths or secrets).
- `godot --headless --path . --script res://tests/run_tests.gd` — runs headless GDScript suites in GitHub Actions CI (`ubuntu-latest`, Godot 4.7.2) and fails non-zero if 0 tests match a filter.
