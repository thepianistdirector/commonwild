# What do we remember?

Start on the [playable draft](https://github.com/thepianistdirector/commonwild/tree/7738a95ba4856ac054811fc4d0c1e0bc4cb520e5/docs/first-water) using the [quickstart](../README.md#try-first-water). These small review exercises have local names. They do not create or replace Tanduna quests. Each link shows the change against its immediate predecessor. For a full playthrough use the last branch, which includes the others.

## The first test to try

Have two friends take A/D and J/L. Hold the bank constant. Water west with A and J. After the first bell, close and reopen with R. Note the tree, the tune and the person who dug. Repeat on a disposable village, pressing X before either choice. Expect a flowering west tree and the same interval both times. The second account should credit Pip for digging and Ash for planting. A new bell replaces the current home entry. Keep personal saves separate.

## Review one outcome

Run the scene with `godot --path . res://prototype/first_water.tscn`. For each row run the corresponding script with the command below, replacing `check_loop` with the exact script stem. Each script creates its own test pages. If you change an expectation, first demonstrate that the old behavior fails it. Bring the key sequence, the first divergent frame or line, the commit and the test output.

```sh
godot --headless --path . --script res://prototype/check_loop.gd
godot --headless --path . --script res://tests/run_tests.gd
```

| Review and base | Start here | Pass condition and boundary | Script |
|---|---|---|---|
| [Hands #28](https://github.com/thepianistdirector/commonwild/pull/28) after [First Water #22](https://github.com/thepianistdirector/commonwild/pull/22) | Swap jobs before watering. | The credits change. The tree, sound and visit code agree. Aliases identify local seats only. | `check_loop` |
| [Gift #29](https://github.com/thepianistdirector/commonwild/pull/29) after Hands | Refuse one offer, then agree. | A visit stays read-only. An offer starts a separate festival. Both home file hashes survive. A checksum cannot authenticate consent. | `check_exchange` |
| [Question #30](https://github.com/thepianistdirector/commonwild/pull/30) after Gift | Ask for “first pear” after making fruit. | Correct the planting to the harvest. The earlier proposal expires and undo works. Keep the journal unchanged. | `check_chronicler` |
| [Copy #31](https://github.com/thepianistdirector/commonwild/pull/31) after Question | Export only Stone. | No notes or seat aliases travel. A reply choosing Water fails. Ignore malformed files. No free-text edits come back. | `check_packet` |
| [Trace #32](https://github.com/thepianistdirector/commonwild/pull/32) after Copy | Ask about fruit from the example. | The CLI and callable API agree on the interval. A local MCP session cannot choose other files. No hosted model. | `check_packet` with `-- --cli` and Python tests below |
| [Call #33](https://github.com/thepianistdirector/commonwild/pull/33) after Trace | Return with H and pick another tune. | Retry, wait for the last friend and recover identical PCM. This checks playback, never a person’s memory. | `check_echo` |
| [Cutting #34](https://github.com/thepianistdirector/commonwild/pull/34) after Call | In Reed Marsh choose G. Send west and miss the catch. | Cancel, retry and grow a garland in the east. Reopen to the same fifth note with four local credits. One graft per garden. | `check_graft` |
| [Borrowed page #35](https://github.com/thepianistdirector/commonwild/pull/35) after Cutting | Open an exported page on a fresh desk. | Review a reply after quitting, refuse unavailable notes and save a narrower copy without a village. Old copies remain usable. | `check_reopen` |

## Take just one line

The integrated assistant is a small English classifier over completed chapters. Try Q at the K desk. It can choose the wrong moment. Pick a numbered chapter instead and review with E. Keep just the text by default. With everyone’s agreement add the two pitches with N or all chapters with A. Enter writes Markdown, selected JSON and optional ABC notation into a new local folder. Share only what you mean to disclose.

From the playable branch with Godot 4.7.2 and Python 3.12 on PATH, try the synthetic example.

```sh
python3 scripts/memory.py village.recall docs/first-water/example.json --query fruit
python3 scripts/memory.py motif.trace docs/first-water/example.json --query fruit
python3 scripts/memory.py keepsake.draft docs/first-water/example.json --query fruit
godot --path . res://prototype/first_water.tscn -- --keepsake=docs/first-water/example.json
python3 -m unittest discover -s tests/python -p test_memory.py -v
```

Expect “One pear ripened.”, an interval of seven semitones and a proposal selecting `orchard`. The same operations run in GDScript, through a Python API and over optional local MCP stdio. [See the API, packet and recovery steps](https://github.com/thepianistdirector/commonwild/tree/7738a95ba4856ac054811fc4d0c1e0bc4cb520e5/docs/first-water). Review a response with I before accepting it. Withheld chapters and music stay unavailable. Treat every copy as forwardable. A connected client may send its inputs elsewhere.

## What would convince us next?

Keep trials separate from assisted play. Before the first session, choose identical terrain and equipment for all groups. Log the route, pitches, roles and agreed build with participant consent. After 30 days play four unlabeled calls in randomized order, once each. Keep the landmark fixed and vary water and orchard choices. Record a first choice before any hint or replay. Track missed returns and accessibility support separately. The proposed bar is eight correct choices among ten enrolled groups. No such result has been measured.

For the full Atlas trial use independent villages on two machines. Compare the source archive hash before both visits and after the second group reopens its new tree. Inspect the maker credit and the local adaptation. Repeat without permission and with a missing pack. Both saves should be unchanged in each failure. The draft exercises local codes and files. It does not establish pack portability, verified identity, LAN recovery or accessibility with players.
