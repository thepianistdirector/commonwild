# Contributing to Commonwild

Start with the [First Bell guide](docs/first-bell-quests.md). Writers can pair one action with a Chronicle line, artists can compare soil in grayscale and developers can reproduce a refused command.

1. Open the current [Tanduna task](https://tanduna.com/projects/commonwild/quests). Compare its ID, revision, claim and written dependencies with merged work on main. Resolve conflicts with a maintainer before claiming. Older GitHub issues can describe superseded scope.
2. Claim the available task through your linked account. Use the branch or quest link specified on its page. Follow the [mandate](AGENTS.md) and [project skill](skills/commonwild-contribution/SKILL.md). Capture the base SHA and stay within the allowed paths.
3. Run the [baseline checks](README.md#try-the-checks). Reproduce the problem first. For art or writing, start with the smallest reviewable contrast or fixture. Keep the full contribution in one focused PR.
4. Include the quest link, revision, commands and actual output, manual evidence, assistance and limits. Separate concept art, recorded gameplay, test results and human observations.
5. Leave review and merge to maintainers. Require green CI and independent approvals bound to the exact current head SHA. Identify the actual builder’s family first. For OpenAI-built work, require Opus 5.5 and Gemini 4 Neon. For other builders, follow the approved independent reviewer requirements for that family. Keep the change pending if the required independent reviewers are unavailable. Never count a review from the builder’s family or a previous head. A draft does not reserve a task or prove completion by itself.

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
