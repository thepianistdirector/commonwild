# Commonwild

> Build a village together. Watch its ecology, stories and music remember your choices.

**Status:** Planning repository. No game has been implemented yet. There are no releases, usage claims, funding claims, or completed roadmap items.

For small groups who enjoy making and discovering together, Commonwild is a cooperative living-settlement sandbox where physical building choices become ecology, local folklore, and an adaptive musical identity, so each group can create a place that feels meaningfully its own.

[Project on Tanduna](https://tanduna.com/projects/commonwild) · [Current roadmap and publication status](https://tanduna.com/projects/commonwild/roadmap)

![AI-generated concept reference for Commonwild](https://tanduna.com/project-references/commonwild-concept.png)

*AI-generated reference for what we want to build. This is not a screenshot of working software.*

## Why build this

We want cooperation to leave something players can point to: a path they built, an orchard they restored, a shared landmark and a story they remember. The first question is whether a small, finite session makes those choices understandable and enjoyable. Creator packs and a local Living Atlas come only after the game works.

## First useful result

The First Bell: enter Mosslight Hollow, gather and carry resources, route water, plant an orchard, build together and reach a shared dusk ending across three short in-game days. The slice must support a real two-to-four-player session, save recovery, understandable controls and an uncoached playtest before expansion.

## Proposed technical starting point

Propose Godot 4 with typed GDScript, a bounded command-driven settlement simulation, host-owned canonical state and interpolated client presentation. Use supported native exports and LAN/direct-address hosting first; no paid relay or hosted account service. Pin the precise engine/template version and platform list in CW-002 before implementation.

Wave 1 must ratify the architecture, exact versions, supported platforms, licenses and verification commands. No product dependencies are installed in this repository yet.

## Expanded development plan

The new plan contains **12 waves and 48 tasks**. It is undergoing Tanduna's written-plan review and maintainer approval, including explicit repository/base bindings, model choices, tests and downloadable skills. It is not an implementation or release claim.

| Wave | Outcome area | Tasks |
| --- | --- | --- |
| 1 | Foundation for a playable village | 4 |
| 2 | Build and inspect the greybox | 4 |
| 3 | An ecology players can understand | 4 |
| 4 | Two to four people building together | 4 |
| 5 | The First Bell session arc | 4 |
| 6 | Save, recover and learn | 4 |
| 7 | Art, animation and a living score | 4 |
| 8 | Prove the cooperative slice | 4 |
| 9 | Creator pack foundations | 4 |
| 10 | A contributor can add something real | 4 |
| 11 | Portable settlements and a local Atlas | 4 |
| 12 | Share inspiration and prepare release | 4 |

Start with the foundation. Later work requires its prerequisites to be merged and accepted, and an execution revision pinned to the actual integrated base. A planning snapshot of today's documentation-only commit cannot prove that a future feature is ready to implement.

[ROADMAP.md](ROADMAP.md) preserves the original six-task outline as historical context. Use the expanded Tanduna plan and its current approval status for new work. Earlier rejected or replaced task versions remain history.

## Contribute through a reviewable task

1. Read the current Tanduna task and [CONTRIBUTING.md](CONTRIBUTING.md). Discuss open decisions before implementation. A GitHub issue can link the approved task and record any needed scope clarification.
2. Check its repository, exact base commit or resolved branch, dependencies, preferred model and explicitly allowed fallback, writable paths, required skill version, acceptance criteria and testing steps. Missing or provisional execution fields must be resolved before starting dependent work.
3. Use only a permitted model and effort. Record the actual tool/model evidence available; distinguish a requested model or self-declaration from a runtime-observed model. A result from an unapproved model is not an accepted contribution.
4. Make one bounded change, run the agreed checks and report passed, failed and untested behavior. A zero-test filtered command does not satisfy a testing requirement.
5. Return the work through a GitHub pull request with the task link and evidence. Lucas reviews and merges contributor PRs; choosing a task does not start an agent, merge code or publish a release automatically.

Code, design, documentation, testing and lawful assets can all be useful contributions. Do not invent users, test results, completed features or performance evidence.

## Public contribution skill

Read or download [commonwild-contribution](skills/commonwild-contribution/SKILL.md). The complete skill is a single public `SKILL.md` file and does not require private prompts or credentials. Use the commit-pinned download URL recorded in your task; the branch link below shows the latest document and is not an immutable execution binding.

[Download the current skill](https://raw.githubusercontent.com/thepianistdirector/commonwild/main/skills/commonwild-contribution/SKILL.md)

The skill explains project-specific invariants and evidence requirements. The task revision remains authoritative for the actual model, base, scope, permissions and checks. See [AGENT-WORK.md](AGENT-WORK.md) and [AGENTS.md](AGENTS.md) for the contribution boundaries.

## License

Repository documentation and future source code are licensed under AGPL-3.0-only. No art, audio, fonts, or community content are included yet. Every future non-code asset must carry explicit provenance and license terms compatible with its intended distribution; do not assume the code license settles third-party asset rights.

See [LICENSE](LICENSE) for the full GNU Affero General Public License version 3 text. SPDX identifier: `AGPL-3.0-only`.
