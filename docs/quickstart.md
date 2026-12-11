# Your first green run

Set aside ten minutes with Git, Python 3.12 and the free [Godot 4.7.2 Standard build](https://github.com/godotengine/godot/releases/tag/4.7.2-stable) available. Extract the build for your system and put the executable on PATH as `godot`. You can run the checks without opening the editor.

## 1. Get a clean copy

In a new folder, run the following commands. Expect Git to create a directory called `commonwild`, then Godot to print a version beginning with `4.7.2.stable`.

```sh
git clone --single-branch --branch main https://github.com/thepianistdirector/commonwild.git
cd commonwild
godot --version
```

## 2. Check the project

Run these from the folder containing `project.godot`.

```sh
python3 scripts/validate_repo.py
python3 scripts/validate_quests.py
godot --headless --path . --script res://tests/run_tests.gd
```

The first check prints PASS for governance and hygiene. The second prints PASS for the historical catalog (58 entries at `9f14b554`). The last runs the headless suites. At that revision the summary reads `2 passed, 0 failed, 2 total`. More tests may land. Look for at least one pass, zero failures and exit status zero. These checks work before there is a playable scene.

## 3. Pick a quest

Open the [Tanduna roadmap](https://tanduna.com/projects/commonwild#roadmap-waves). Pick an open, unclaimed revision. Check its **Depends on** line against merged PRs, including prerequisites from other plans. Compare **Change only** with the files you need. Check [open PRs](https://github.com/thepianistdirector/commonwild/pulls) for overlap. Claim through your linked account before starting.

For example, CW-Q13 asks what happens when one basket of stone is gathered twice with the same sequence number. The second attempt must leave the hash alone. A first test can compare the carried count and hash before and after that retry.

## 4. Send one focused pull request

Follow [CONTRIBUTING](../CONTRIBUTING.md) and the [agent guide](../AGENT-WORK.md) if applicable.

- Name the quest ID from its title and link the revision. Use the specified branch or quest line.
- Start with the failing check and record what failed.
- Stay inside the allowed paths and respect exclusions.
- Paste actual output for all required checks. Include OS, base, assistance, manual observations and limits.
- Leave acceptance and merge to maintainers after CI and review.

## If something fails

- **Command missing or wrong Godot version.** Check the executable name on PATH, reopen the shell and repeat the version check.
- **Script missing.** Check that the current directory contains both `project.godot` and `scripts`. Run the checks from there.
- **Zero tests.** Remove the suite filter and run the full command above. Confirm the requested suite exists at your revision before claiming coverage.
