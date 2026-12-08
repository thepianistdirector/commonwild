# Commonwild

> Build a village together. Watch its plants, its music and its story remember what you did.

![Commonwild cover: a small valley village at dusk, with a spring, water channels, an orchard and a bell tower (illustration, not a screenshot)](docs/assets/tanduna/cover.jpg)

*Illustration made with an image model to show the intended look. It is not a screenshot; no playable build exists yet.*

**Commonwild is a free, open-source game where two to four friends build a small village together, with no fighting and no shop.** You dig a channel from the spring and watch a dry field turn green, plant an orchard and see it bloom, give a landmark a name, and ring the village bell at dusk. The village remembers: its plants, its music and a short written history, the Chronicle, all change with what your group actually did. When the session ends, the finished village is a file you keep, replay and share. No account, no company server, no ads.

[Commonwild on Tanduna](https://tanduna.com/projects/commonwild) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Quests on GitHub](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest)

## Who it is for

- **Friends and families** who want a calm game to play together on the same home network.
- **Artists, musicians and writers** who want their work in a living, open game, always credited by name.
- **Game developers** using Godot who like clean, testable game logic and reliable multiplayer.

## What works today

- The project skeleton: a Godot 4.7.2 project and an automatic test setup that runs on every pull request.
- A full plan for the next three months: six two-week waves with 50 quests (plus five open starters), published on [Tanduna](https://tanduna.com/projects/commonwild/roadmap), each saying exactly what to make and how it is checked.

## What does not exist yet

- There is **no playable game yet**: no village on screen, no art, no sound, no multiplayer and no download.
- The first playable release, **First Bell (v0.1)**, is planned for early March 2027.

## How you can help

Pick a quest on [Tanduna](https://tanduna.com/projects/commonwild) or in the [GitHub issues labelled `quest`](https://github.com/thepianistdirector/commonwild/issues?q=is%3Aissue+is%3Aopen+label%3Aquest). There are quests for code, art, sound, writing and playtesting; each lists its goal, the files you may change, and the check that proves it is done. Then:

1. Read [CONTRIBUTING.md](CONTRIBUTING.md) and, if you use a coding agent, [AGENT-WORK.md](AGENT-WORK.md) and the [contribution skill](skills/commonwild-contribution/SKILL.md).
2. Branch from `main`, run the check the quest names, and open a pull request with the real output.

## The road ahead

| When | What you will be able to do |
|---|---|
| Next 3 months (to March 2027) | Download First Bell v0.1 and play a three-day village session with up to three friends, then save and come back. |
| 12 months (to December 2027) | Play across seasons and valleys, add community-made packs without code, and visit other groups' finished villages in the Living Atlas. |
| 3 years (2029) | Choose from hundreds of community packs and thousands of shared villages, in ten or more languages, on free community-run realms. |
| 5 years (2031) | Use Commonwild's village and pack formats as an open standard for cooperative worlds; villages made today still open and replay. |

The full plan, month by month and wave by wave, is in [ROADMAP.md](ROADMAP.md).

![Illustration of the First Bell loop: spring, channel, orchard, named landmark and dusk bell around an open Chronicle book](docs/assets/tanduna/loop-diagram.jpg)

## How to run the checks

```bash
# Repository rules and hygiene
python3 scripts/validate_repo.py

# Game logic tests, headless (filter one suite with: -- --suite=smoke)
godot --headless --path . --script res://tests/run_tests.gd
```

Both run automatically on GitHub's free `ubuntu-latest` runners for every pull request.

## License

Code and documentation use the GNU Affero General Public License v3.0 (`AGPL-3.0-only`); see [LICENSE](LICENSE). Every art, audio, font or writing asset must state its creator, a compatible licence (`CC0-1.0`, `CC-BY-4.0`, `OFL-1.1` or equivalent) and where it came from. Project images and their prompts are listed in [docs/assets/tanduna/IMAGES.md](docs/assets/tanduna/IMAGES.md).
