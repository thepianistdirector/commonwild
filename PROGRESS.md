# Commonwild Progress

Factual snapshot of repository state and verified checks. Updated on every milestone PR.

## Baseline · 12 December 2026

At [9f14b554](https://github.com/thepianistdirector/commonwild/commit/9f14b5543124da2d0d334f1d46e1607b9ee0a0bb), main has a Godot scaffold, version constants and a headless runner. No main scene, networking, playable loop or downloadable build exists on that revision. [Issue #1](https://github.com/thepianistdirector/commonwild/issues/1) records the original direction. Its T4 and T5 refer to simulation work, distinct from the publishing milestones below.

The [public board](https://tanduna.com/projects/commonwild) shows 42 published open quests, including three claims, 32 retired records on the public page and zero completions. [Current dependencies](docs/first-bell-quests.md) differ from the two original JSON catalogs. The board lists 12 waves because two publications use the same six windows.

## Drafts available to try · 12 December 2026

[First Water](https://github.com/thepianistdirector/commonwild/pull/22) runs on a shared keyboard. A scripted Godot run exercised a split vote, the first flowering, a return with the same words and PCM samples, fruit, dusk and a read-only visit. [Compare the runtime frames](https://github.com/thepianistdirector/commonwild/tree/5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6/docs/first-water). This small scene is independent of the production quests. LAN play, a complete First Bell session and human observations are still pending.

At [`5c52d4e6`](https://github.com/thepianistdirector/commonwild/commit/5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6), both validators, 31 Godot tests, eight Python tests and nine scene scripts passed locally with Godot 4.7.2. The CLI round trip and the three Python bridge tests ran without skips. Two sessions resumed the same morning. After one saved the other bank, the second had to reload before continuing. A damaged landing and a superseded landing each reopened the verified garden without changing either page hash. These are scripted checks.

**Earlier run.** At [`3a1f01b1`](https://github.com/thepianistdirector/commonwild/commit/3a1f01b10e69533a88c7156d07e5da9d7f012c96), both validators, 29 Godot tests, eight Python tests and nine scene scripts passed locally with Godot 4.7.2. The Python tests included the CLI and local MCP bridge with no skips. A separate `check_packet.gd -- --cli` run returned a proposed chapter for review. The [recovery checks](docs/return-tests.md#review-one-outcome) covered failed reads before resume and after a write, a gamepad retry, and startup with a valid copy, a damaged copy and an invalid visit code. The default Godot job runs the test suites. The scene scripts require separate execution.

**Earlier run.** The [stack of eight experiments](docs/return-tests.md) builds on First Water. At [7738a95](https://github.com/thepianistdirector/commonwild/commit/7738a95ba4856ac054811fc4d0c1e0bc4cb520e5), two repository validators passed locally, along with 21 Godot tests, seven Python tests and seven scripted scene checks. A separate CLI run returned a proposal for human review. The run exercised stale rejection, reopening a narrower copy, an incorrect tune, a cancelled transfer and a four-seat graft. The prototype keeps two local journals and uses fixed seat aliases. It does not authenticate offers or transfer a full village package. No human recognition or enjoyment data has been collected.

Review the [setup guide](https://github.com/thepianistdirector/commonwild/pull/20), [simulation commands](https://github.com/thepianistdirector/commonwild/pull/21), [Chronicle](https://github.com/thepianistdirector/commonwild/pull/23), [sound cues](https://github.com/thepianistdirector/commonwild/pull/24), [theme](https://github.com/thepianistdirector/commonwild/pull/25), [tile kit](https://github.com/thepianistdirector/commonwild/pull/26) and [villagers](https://github.com/thepianistdirector/commonwild/pull/27) before starting overlapping work. These are unmerged proposals. The current Q13, Q03 and Q32 claims were recorded separately. An open draft does not establish eligibility or completion.

## Milestone task ledger

- **T1 — Contributor-ready docs, ambitious 4-quarter roadmap, owner direction, and baseline CI:** Merged ([#2](https://github.com/thepianistdirector/commonwild/pull/2)).
- **T2 — Tanduna contributor quests catalog and GitHub issues:** Merged ([#3](https://github.com/thepianistdirector/commonwild/pull/3)).
- **T3 — Godot 4.7.2 project scaffold and headless test harness:** Merged ([#4](https://github.com/thepianistdirector/commonwild/pull/4)): scaffold (`project.godot`, `sim/version.gd`, `tests/run_tests.gd`, `tests/test_smoke.gd`, `.github/workflows/godot-tests.yml`).
- **T4 — Quarter plan, readable roadmap and project images:** Merged ([#17](https://github.com/thepianistdirector/commonwild/pull/17)). The vision and quarters are in `tanduna/roadmap.json`.
- **T5 — Original quarter publication:** [#18](https://github.com/thepianistdirector/commonwild/pull/18) recorded plan `tpub_e54000b9c895f3cf1e20eda8e633e092` and proposal `prp_35929c206d12ee3de3fcc191bb313ec8`. Tanduna subsequently replaced 32 tasks across that plan and the starter plan.
- **Simulation:** The historical `wip/T4-sim-core` work overlaps the current CW-Q13. Review [the command draft](https://github.com/thepianistdirector/commonwild/pull/21) before starting.

## Verified checks

- `python3 scripts/validate_repo.py` — checks required contributor files, `LICENSE` AGPLv3 header/version, expected section/id markers in `README.md`/`ROADMAP.md`/`AGENTS.md`, `.github/review-models.json` schema, and hygiene (no local paths or secrets).
- `godot --headless --path . --script res://tests/run_tests.gd` — runs headless GDScript suites in GitHub Actions CI (`ubuntu-latest`, Godot 4.7.2) and fails non-zero if 0 tests match a filter.
