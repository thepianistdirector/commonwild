# Commonwild

> Build a village together. Watch its ecology, stories and music remember your choices.

Most multiplayer world-building games turn friendship into violence, grind, or rented corporate servers that vanish when the studio moves on. **Commonwild** is an open-source (`AGPL-3.0-only`) cooperative living-settlement sandbox being built in Godot 4.7.2 and typed GDScript, designed so 2 to 4 friends can build a village together—routing water, growing orchards, naming landmarks—and watch their physical choices transform local ecology, village folklore, and an adaptive musical score, leaving behind a portable, player-owned village artifact they keep, remix, and share forever with zero combat and zero monetization.

**Status:** Contributor-ready governance baseline; Wave 1 (`First Bell`) implementation starts next. No playable build or release exists yet. See [PROGRESS.md](PROGRESS.md) for current verified state and [BLOCKERS.md](BLOCKERS.md) for owner-only items.

[Project on Tanduna](https://tanduna.com/projects/commonwild) · [12-Month Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Open Quests](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest)

![AI-generated concept reference for Commonwild](https://tanduna.com/project-references/commonwild-concept.png)

*AI-generated concept reference for visual direction. This is not a screenshot of working software.*

## 12-month vision

Within 12 months, Commonwild aims to become the open-source benchmark for non-violent cooperative living worlds:

- **Q1 (`v0.1` First Bell):** A deterministic, replayable 2–4 player LAN/direct village session in Mosslight Hollow (3 days: water routing, orchard pollination, named landmark, dusk Chronicle, crash-safe save/resume).
- **Q2 (`v0.2` Living Ecology & Adaptive Score):** Multi-season arcs across 3 distinct biomes, data-driven flora/fauna ecology, illustrated emergent Chronicles, and a multi-stem adaptive score that remembers your landmarks.
- **Q3 (`v0.3` Creator Commons):** A creator pack studio and CLI validator so artists, musicians, writers, and programmers can ship hot-reloadable village packs in under an hour—with the base game itself loaded as a reference pack.
- **Q4 (`v1.0` The Living Atlas):** Portable `.commonwild` settlement packages you can publish, tour read-only without mutating the original, and draw inspiration from locally, plus an optional open-source self-hostable relay so friends play online without vendor lock-in.

Read the full quarterly arc and what must be true to hit each stage in [ROADMAP.md](ROADMAP.md).

## How to run and validate

No playable build exists yet; the Godot 4.7.2 project scaffold and headless test harness are ready for Wave 1 simulation work.

```bash
# Repository governance and hygiene checks
python3 scripts/validate_repo.py

# Headless Godot 4.7.2 test suite (or filter one suite with -- --suite=smoke)
godot --headless --path . --script res://tests/run_tests.gd
```

CI runs both Python validators and the headless Godot 4.7.2 test suite on GitHub's free `ubuntu-latest` hosted runners.

## How to contribute

We want Godot/GDScript engineers alongside indie artists, musicians, writers, and small-group playtesters (2–4 friends).

1. **Pick a quest** from [GitHub issues labeled `quest`](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest) (`good first issue` marks small starter tasks). Quest publication on [Tanduna](https://tanduna.com/projects/commonwild) is pending sync (see [BLOCKERS.md](BLOCKERS.md)) and will also be available once live.
2. Read [CONTRIBUTING.md](CONTRIBUTING.md), [AGENTS.md](AGENTS.md), and the [Commonwild contribution skill](skills/commonwild-contribution/SKILL.md).
3. Branch from `main`, write or run the check named in the quest, and open a GitHub pull request with real check output.

Using a coding agent? Follow [AGENT-WORK.md](AGENT-WORK.md) for bounded task briefs and evidence standards.

## License

Repository documentation and source code use GNU Affero General Public License v3.0 (`AGPL-3.0-only`). See [LICENSE](LICENSE). Every non-code asset (art, audio, fonts, writing) must carry explicit provenance and a compatible license (`CC0-1.0`, `CC-BY-4.0`, `OFL-1.1`, or equivalent).
