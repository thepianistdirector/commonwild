# Contributing to Commonwild

Commonwild welcomes contributions from developers (Godot 4.7.2 / GDScript, Python tooling), artists, musicians, writers, and small-group playtesters (2–4 players). Contribute directly via GitHub issues and pull requests today; [Tanduna](https://tanduna.com/projects/commonwild) quest claiming will also be enabled once publication sync finishes (tracked in [BLOCKERS.md](BLOCKERS.md)).

## Quickstart contribution flow

1. **Choose a quest or issue:**
   - Browse [open GitHub issues labeled `quest`](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest) (start with `good first issue` for bounded onboarding tasks). Once [Tanduna](https://tanduna.com/projects/commonwild) quest sync is live, you will also be able to claim quests there.
   - Read [ROADMAP.md](ROADMAP.md), [AGENTS.md](AGENTS.md), and the [Commonwild contribution skill](skills/commonwild-contribution/SKILL.md).
2. **Confirm scope:**
   - Check the quest's dependencies, allowed scope paths, acceptance criteria, and validation command.
   - If you want to propose something outside existing quests, open a GitHub issue first to align on scope and keep combat and monetization out of bounds.
3. **Build test-first on a focused branch:**
   - Branch from `main`, write or extend the failing test/check first, then make the smallest coherent change that passes it.
   - Keep unrelated edits out of your pull request.
4. **Verify and submit:**
   - Run `python3 scripts/validate_repo.py` and the quest's named test command.
   - Open a pull request linking the issue/quest, summarizing the problem and solution, listing exact commands run and observed results, and naming any limitations.

## Working with coding agents

Coding agents are welcome as assistants within reviewed pull requests. Use [AGENT-WORK.md](AGENT-WORK.md) for bounded task briefs and handoff notes.

- Clearly state which tool/model assisted and what verification was actually executed.
- Report exact commands run and real outputs; never fabricate test results, screenshots, playtests, or builds.
- Never include credentials, private prompts, or local machine paths (e.g. `/Users/...` or `/home/...`) in code, tests, or PR descriptions.

## Quality expectations

- **Determinism and host authority:** Simulation logic in `sim/` must be pure, seeded, and testable headlessly without UI or network state mutating resources directly.
- **Explicit failure states:** Invalid, repeated, or concurrent actions must return clear reason codes rather than silently corrupting state.
- **Accessibility and clarity:** Keyboard and controller usability, readable feedback, and honest recovery states are first-class requirements.
- **Minimal dependencies:** Do not add third-party code dependencies without documenting maintenance, license compatibility with `AGPL-3.0-only`, and runtime impact.

## Licensing and asset provenance

- Code and documentation contributions are licensed under `AGPL-3.0-only` (see [LICENSE](LICENSE)).
- Art, audio, fonts, and writing contributions must include creator/source, exact license (e.g., CC-BY-4.0, CC0-1.0, or OFL-1.1), and required attribution text. Do not submit third-party assets with unclear rights; the AGPL code license does not override third-party asset terms.
