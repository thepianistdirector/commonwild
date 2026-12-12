# What do we remember?

## Open the playable draft

These are review exercises for [First Water](https://github.com/thepianistdirector/commonwild/tree/5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6/docs/first-water). They do not create or replace Tanduna quests. The main branch at `9f14b554` has the test scaffold. To try the full experiment through #35, use Git and Godot 4.7.2 in a new directory. A new bell writes to the same user data folder across checkouts. Keep personal saves separate.

```sh
git clone --single-branch --branch main https://github.com/thepianistdirector/commonwild.git first-water
cd first-water
git fetch origin 5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6
git switch --detach 5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6
godot --path . res://prototype/first_water.tscn
```

Follow [a first evening](../README.md#a-first-evening). For a failed visit try V, type BAD and press Enter. The error should leave the return controls and replacement warning visible when you have a saved village. Press R to reopen it.

## The first test to try

Have two friends take A/D and J/L. Hold the bank constant. Water west with A and J. After the first bell, close and reopen with R. Note the tree, the tune and the person who dug. Repeat on a disposable village, pressing X before either choice. Expect a flowering west tree and the same interval both times. The second Chronicle should credit Pip for digging and Ash for planting. A new bell replaces the current home entry. Keep personal saves separate.

## Review one outcome

Run the scene with `godot --path . res://prototype/first_water.tscn`. For each row run the corresponding script with the command below, replacing `check_loop` with the exact script stem. Each script creates its own test pages. If you change an expectation, first demonstrate that the old behavior fails it. Bring the key sequence, the first divergent frame or line, the commit and the test output.

```sh
godot --headless --path . --script res://prototype/check_loop.gd
godot --headless --path . --script res://tests/run_tests.gd
```

| Review and base | Start here | Pass condition and boundary | Script |
|---|---|---|---|
| [Journal #22](https://github.com/thepianistdirector/commonwild/pull/22) | Interrupt a read of the newest page. | A transient failure keeps verification pending. A damaged or superseded page lets you reload. Two sessions cannot silently continue from the same old choice after the first saves. | `check_recovery` |
| [Hands #28](https://github.com/thepianistdirector/commonwild/pull/28) after [First Water #22](https://github.com/thepianistdirector/commonwild/pull/22) | Swap jobs before watering. | The credits change. The tree, sound and visit code agree. Aliases identify local seats only. | `check_loop` |
| [Gift #29](https://github.com/thepianistdirector/commonwild/pull/29) after Hands | Refuse one offer, then agree. | A visit stays read-only. An offer starts a separate festival. Both home file hashes survive. Keep the replacement warning through a split vote. Cancel and check the old festival. A checksum cannot authenticate consent. | `check_exchange` |
| [Question #30](https://github.com/thepianistdirector/commonwild/pull/30) after Gift | Ask for “first pear” after making fruit. | Correct the planting to the harvest. The earlier proposal expires and undo works. Keep the journal unchanged. | `check_chronicler` |
| [Copy #31](https://github.com/thepianistdirector/commonwild/pull/31) after Question | Export only Stone. | No notes or seat aliases travel. A reply choosing Water fails. Ignore malformed files. No free-text edits come back. | `check_packet` |
| [Trace #32](https://github.com/thepianistdirector/commonwild/pull/32) after Copy | Ask about fruit from the example. | The CLI and callable API agree on the interval. A local MCP session cannot choose other files. No hosted model. | `check_packet` with `-- --cli` and Python tests below |
| [Call #33](https://github.com/thepianistdirector/commonwild/pull/33) after Trace | Return with H and pick another tune. | Retry, wait for the last friend and recover identical PCM. This checks playback, never a person’s memory. | `check_echo` |
| [Cutting #34](https://github.com/thepianistdirector/commonwild/pull/34) after Call | In Reed Marsh choose G. Send west and miss the catch. | Cancel, retry and grow a garland in the east. Reopen to the same fifth note with four local credits. One graft per garden. | `check_graft` |
| [Borrowed page #35](https://github.com/thepianistdirector/commonwild/pull/35) after Cutting | Open an exported page on a fresh desk. | Review a reply after quitting, refuse unavailable notes and save a narrower copy without a village. Reject a damaged file and a bad visit code without losing either journal. | `check_reopen` and `check_startup` |

## Take just one line

The integrated assistant is a small English classifier over completed chapters. Try Q at the K desk. It can choose the wrong moment. Pick a numbered chapter instead and review with E. Keep just the text by default. With everyone’s agreement add the two pitches with N or all chapters with A. Enter writes Markdown, selected JSON and optional ABC notation into a new local folder. Even with just the orchard chapter, its outcome and the optional pitches reveal both bank choices. Leave notes off to withhold that interval.

From the playable branch with Godot 4.7.2 and Python 3.12 on PATH, try the synthetic example.

```sh
python3 scripts/memory.py village.recall docs/first-water/example.json --query fruit
python3 scripts/memory.py motif.trace docs/first-water/example.json --query fruit
python3 scripts/memory.py keepsake.draft docs/first-water/example.json --query fruit
godot --path . res://prototype/first_water.tscn -- --keepsake=docs/first-water/example.json
python3 -m unittest discover -s tests/python -p test_memory.py -v
```

Expect “One pear ripened.”, an interval of seven semitones and a proposal selecting `orchard`. The same operations run in GDScript, through a Python API and over optional local MCP stdio. [See the API, packet and recovery steps](https://github.com/thepianistdirector/commonwild/tree/5c52d4e6d3f4abd1904bdd7a6ef31710c96031d6/docs/first-water). Review a response with I before accepting it. Withheld chapters and music stay unavailable. Treat every copy as forwardable. A connected client may send its inputs elsewhere.

## What would convince us next?

Keep trials separate from assisted play. Before the first session, choose identical terrain and equipment for all groups. Log the route, pitches, roles and agreed build with participant consent. After 30 days play four unlabeled calls in randomized order, once each. Keep the landmark fixed and vary water and orchard choices. Record a first choice before any hint or replay. Track missed returns and accessibility support separately. The proposed bar is eight correct choices among ten enrolled groups. No such result has been measured.

For the full Atlas trial use independent villages on two machines. Compare the source archive hash before both visits and after the second group reopens its new tree. Inspect the maker credit and the local adaptation. Repeat without permission and with a missing pack. Both saves should be unchanged in each failure. The draft exercises local codes and files. It does not establish pack portability, verified identity, LAN recovery or accessibility with players.
