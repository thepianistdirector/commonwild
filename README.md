# Commonwild

> Build a village together. Watch its ecology, stories and music remember your choices.

Commonwild is an open-source (`AGPL-3.0-only`) cooperative living-settlement sandbox built with Godot 4.7.2 and typed GDScript where 2 to 4 players shape Mosslight Hollow together—routing water, planting orchards, naming landmarks, and watching physical choices reshape local ecology, folklore, and adaptive music across finite sessions.

**Status:** Contributor-ready planning and governance baseline; Wave 1 implementation (`First Bell`) is starting now. No playable build or release exists yet. See [PROGRESS.md](PROGRESS.md) for current verified state and [BLOCKERS.md](BLOCKERS.md) for open owner decisions.

[Project on Tanduna](https://tanduna.com/projects/commonwild) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Open Quests](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest)

![AI-generated concept reference for Commonwild](https://tanduna.com/project-references/commonwild-concept.png)

*AI-generated concept reference for visual direction. This is not a screenshot of working software.*

## Vision and first release

- **12-month north star:** Ship the playable 2–4 player **First Bell** vertical slice, open community **Creator Commons** packs (code, art, writing, music), and build a shareable local **Living Atlas**.
- **First release (`v0.1`):** Prove a complete, deterministic three-day **First Bell** loop in Mosslight Hollow (water routing, orchard growth, shared landmark, dusk ending) playable by 2–4 players over LAN/direct hosting with atomic save/resume.
- **Explicitly out of scope:** Combat and monetization. Community servers or optional relays remain open for future phases if approved by the maintainer, while `v0.1` stays LAN/direct with zero required paid infrastructure.

## How to run and validate

No game executable exists yet. You can run the current repository checks with Python 3:

```bash
python3 scripts/validate_repo.py
```

Once Wave 1 (`project.godot` and the headless simulation suite) lands, this section will list the exact Godot 4.7.2 headless test and run commands.

## How to contribute

We welcome Godot/GDScript developers as well as indie artists, musicians, writers, and small-group playtesters (2–4 players).

1. **Pick a quest** on [Tanduna](https://tanduna.com/projects/commonwild) or from [GitHub issues labeled `quest`](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest) (look for `good first issue` for smaller starter tasks).
2. Read [CONTRIBUTING.md](CONTRIBUTING.md), [AGENTS.md](AGENTS.md), and the [Commonwild contribution skill](skills/commonwild-contribution/SKILL.md).
3. Work on a focused branch, add or run the check named in the quest, and open a GitHub pull request linking the quest/issue with your real check output.

If you use a coding agent, see [AGENT-WORK.md](AGENT-WORK.md) for the bounded task handoff format and evidence requirements.

## License

Repository documentation and source code are licensed under GNU Affero General Public License v3.0 (`AGPL-3.0-only`). See [LICENSE](LICENSE). Every non-code asset (art, audio, fonts, writing) must carry explicit provenance and a compatible license; do not assume the code license covers third-party assets.
