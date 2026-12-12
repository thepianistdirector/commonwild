# Commonwild

**What if a tree could tell you which friend saved it?** Commonwild is an open-source Godot game in development for two to four friends. In Mosslight Hollow, one of you digs a channel and another tends a sapling. Come back tomorrow and the blossom, a new note in the village song and a line in the Chronicle should all tell the same story.

**Play the draft** · [First Water](https://github.com/thepianistdirector/commonwild/tree/7ff1ce8716a347a4c49e09f5380cbedd702ed421/docs/first-water) lets two to four people share one keyboard. Choose opposite banks, change your mind and return to the tree you grew. This experiment uses a visit code. LAN play is still ahead.

**On main** you can run the Godot 4.7.2 test harness and inspect the plan. There is no playable scene or release on this baseline. [Try the checks](#try-the-checks) · [Pick a first task](docs/first-bell-quests.md) · [Visit Tanduna](https://tanduna.com/projects/commonwild)

![Mosslight Hollow at dusk, with a spring on the hillside and an orchard below](docs/assets/tanduna/cover.jpg)

*Concept illustration. [Image sources and licences](docs/assets/tanduna/IMAGES.md).*

## Try First Water

In an empty folder with Git and Godot 4.7.2 on PATH, run the [prototype branch](https://github.com/thepianistdirector/commonwild/pull/22) separately from main.

```sh
git clone --single-branch --branch play/first-water https://github.com/thepianistdirector/commonwild.git first-water
cd first-water
godot --path . res://prototype/first_water.tscn
```

Press **2**, then **A** and **L**. Both banks stay dry. Switch the Planter to **J**. Close the game after the bell, run the last command again and press **R**. Listen for the same two notes.

## One tree, two friends

Imagine you lead water to the west bank while I tuck a seed into the clay. If the channel stops short, the soil stays pale. You finish the cut. The leaves unfold, two notes sound together and the book records who helped whom. After a restart we can find our tree by following those notes. Take the other fork next time and a different bank should remember us.

That is the first design test. **First Bell** has a larger goal. Save and finish three days together over LAN or direct address, name a landmark and keep the village file. Later, a composer could share a new bloom song and another group could visit our orchard read-only. [See the demos and release criteria](ROADMAP.md).

## Try the checks

Use Git, Python 3.12 and [Godot 4.7.2 Standard](https://github.com/godotengine/godot/releases/tag/4.7.2-stable) with the executable on PATH as `godot`.

```sh
git clone --single-branch --branch main https://github.com/thepianistdirector/commonwild.git
cd commonwild
godot --version
python3 scripts/validate_repo.py
python3 scripts/validate_quests.py
godot --headless --path . --script res://tests/run_tests.gd
```

At `9f14b554`, both validators print PASS and Godot reports **2 passed, 0 failed**. The catalog check counts 58 historical entries. The [live board](https://tanduna.com/projects/commonwild/quests) has a separate publication history. A zero-test filter is a failure. [Check progress](PROGRESS.md).

## Make your first contribution

Help review [CW-Q50](https://github.com/thepianistdirector/commonwild/pull/20). Follow the commands above in an empty folder, write down the first confusing step and compare your output with the expected result. For writing, read [CW-Q03](https://github.com/thepianistdirector/commonwild/pull/23) aloud and check the sentence a group earns when water first reaches the roots. For code, [CW-Q13](https://github.com/thepianistdirector/commonwild/pull/21) starts with a seed and a duplicate command.

Check the [current revision and dependencies](docs/first-bell-quests.md) before claiming work. [Contribution rules](CONTRIBUTING.md) · [Agent workflow](AGENT-WORK.md)

## License

Code and documentation use [AGPL-3.0-only](LICENSE). Credit and license each picture, recording, font and piece of writing separately. Commonwild has no combat or monetization.
