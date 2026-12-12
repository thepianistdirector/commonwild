# Commonwild

**Would you know your village by its song?** Two to four friends share one spring in Mosslight Hollow. Dig west and a pear tree flowers there. Go back in a dry spell. Will you save the fruit or bring the other bank to life? The trees, the tune and the Chronicle remember your answer.

**Play the [First Water draft](https://github.com/thepianistdirector/commonwild/tree/5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6/docs/first-water)** on one keyboard with Godot 4.7.2. Come back by ear, send a seed to Reed Marsh or take one page of the story offline. **First contribution** · [Check a return](docs/return-tests.md) by swapping jobs while watering the same tree. Report whose name moved and whether the tune changed.

**On main** at `9f14b554` you can [run the checks](#try-the-checks). It is a scaffold. The playable experiment is under review. No release, LAN session or public Atlas is available here. [Find work](docs/first-bell-quests.md) · [Visit Tanduna](https://tanduna.com/projects/commonwild) · [See the year ahead](ROADMAP.md)

![Mosslight Hollow at dusk, with a spring on the hillside and an orchard below](docs/assets/tanduna/cover.jpg)

*Concept illustration. [Image sources and licences](docs/assets/tanduna/IMAGES.md).*

## Try First Water

Use the [verified draft checkout](docs/return-tests.md#open-the-playable-draft) in a separate folder. It includes the experiments through [#35](https://github.com/thepianistdirector/commonwild/pull/35). Keep personal saves separate. A new bell replaces the current journal entry, even if you launch from another folder.

### A first evening

1. Press **2**, then **X**. Pip takes the shovel. Try **A** and **L**. The friends disagree and the channel stays dry. Change Pip’s choice to **J**. Look west for flowers and listen for a second note. The first line should say “Pip dug west. Ash planted the flowering pear.”
2. Quit, launch the scene again and press **R**. Press **Space**, then **D** and **L** to water the other bank. Both trees flower. Had you stayed west, one pear would have ripened. Choose **Space**, **D**, **L** again to name the stone Amberfold.
3. At dusk press **O**. If both friends agree with **D** and **L**, another group can type the offered code under **V**. On the receiving keyboard, press Enter, **2**, **A**, **J** for Reed Lanterns. Press **G**, **A**, **L** to float a cutting east. The two flowering banks become a white garland. One refusal cancels an offer. Anyone with the code can forward it.
4. Back at the home title, press **H** and use **1–4** to play four possible village calls. Can you agree on yours? **C** shows pitches. **R** skips the challenge.

At a bell, **K** opens a local chronicler. Ask for a chapter, correct a wrong guess and preview what you save. Share just the chosen text and optional notes. The orchard notes and outcome together can reveal both banks. [Try the offline tools](docs/return-tests.md#take-just-one-line) without an account, network or MCP client.

The scene uses its own procedural art, synthesized bells and fixed seat nicknames. The [other creative drafts](PROGRESS.md) await integration. No visual style is final. The cover above is concept art. The linked gameplay images come from scripted Godot runs.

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

Check the [revision snapshot and dependencies](docs/first-bell-quests.md) before claiming work. [Contribution rules](CONTRIBUTING.md) · [Agent workflow](AGENT-WORK.md)

## License

Code and documentation use [AGPL-3.0-only](LICENSE). Credit and license each picture, recording, font and piece of writing separately. Commonwild has no combat or monetization.
