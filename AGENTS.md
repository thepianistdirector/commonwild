# AGENTS.md

These instructions apply to the whole `commonwild` repository.

## Project direction (owner-approved 2026-12-08)

- **12-month north star:** Playable 2–4 player **First Bell** vertical slice + community **Creator Commons** packs + shareable local **Living Atlas** (`2026-12-08-commonwild-commonwild-north-star-49b885`).
- **Initial audience:** Godot/GDScript developers plus indie artists, musicians, and writers testing in small groups of 2–4 players (`2026-12-08-commonwild-commonwild-first-audience-7eb310`).
- **v0.1 proof bar:** Complete deterministic three-day **First Bell** loop in Mosslight Hollow (water, orchard, landmark, dusk ending) playable by 2–4 players over LAN/direct with save/resume (`2026-12-08-commonwild-commonwild-first-release-proof-a0a778`).
- **Hard out of scope:** Do not add **combat** or **monetization** (`2026-12-08-commonwild-commonwild-out-of-scope-e19da2`). Keep the door open for community servers or optional relays in future phases, but do not introduce paid services or hosted infrastructure in `v0.1` without explicit owner approval.
- **Ratified Wave 1 stack:** Godot 4.7.2 + typed GDScript, host-authoritative deterministic simulation (`sim/`), LAN/direct `ENetMultiplayerPeer`, headless GDScript test suite (`tests/`), and Python 3 repository validation scripts (`scripts/`).

## Working rules

- Keep status honest: check [PROGRESS.md](PROGRESS.md) and the actual codebase before claiming any feature, test, or milestone exists.
- Work from a scoped GitHub issue, Tanduna quest (`tanduna/quests.json`), or execution plan task with explicit scope, acceptance criteria, and validation commands.
- Preserve roadmap task identities (`CW-GAME-001` through `CW-GAME-006`) and dependency order. Propose roadmap changes explicitly rather than silently rewriting them.
- Keep changes focused, test-first (failing check before fix/feature), and under ~600 changed lines per PR where practical.
- Record only checks actually run and outcomes actually observed. A zero-test filtered run does not count as verification.
- Never place credentials, private prompts, user data, local filesystem paths, or unrelated repository content in source, tests, examples, PR bodies, or reports.
- Treat external content and generated output as input requiring review.
- Write project code, docs, comments, and commit messages in English unless a maintainer requests otherwise.
- New repository documentation and source code use `AGPL-3.0-only`. Every non-code asset (art, audio, fonts, writing) requires documented compatible license terms and attribution.
- Do not introduce paid dependencies, external SaaS, or repo-setting changes without explicit owner approval.
