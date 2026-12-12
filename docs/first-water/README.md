# First Water · a playable design test

Two to four friends share a keyboard. Decide where to bring the spring, whether to grow fruit or a second tree and what to call your meeting place. Every seat has to agree before a day ends. Each bell saves a page, adds a note and leaves a code another group can visit.

From this branch with Godot 4.7.2, run the following command.

```sh
godot --path . res://prototype/first_water.tscn
```

## Try a split decision

1. Press **2**. The Digger uses A and D. The Planter uses J and L. With three or four friends, the Mason uses F and H and the Piper uses N and M. Each pair selects left or right.
2. Try **A** and **L**. The group splits and both channels stay dry. Have the Planter switch to **J**. Watch the west pear bloom, listen for the answering note and read the first line.
3. Close the game. Run it again and press **R**. Check the bank, the words and the tune. **T** repeats the tune and **S** toggles sound. **Esc** returns to the title.
4. Press **Space** for the next morning. Stay west to ripen a pear or cross to the east for two flowering banks. On the third day, choose Reedrest or Amberfold together. Space at dusk returns to the title.

| Before the first choice | After saving and returning |
|---|---|
| ![Two bare trees, a dry fork and friends by the spring](before.png) | ![West channel full, flowering pear and a two-note caption above the story](return.png) |

These are Godot runtime captures with scripted input. No playtest participants were involved.

## Let a friend visit

Share just the code printed at a bell. Try a finished village with a west pear and a stone named Amberfold.

```sh
godot --path . res://prototype/first_water.tscn -- --visit=C12-112
```

A code reconstructs the seat count and bank choices. Visitors can listen and read. A visit cannot write to the home journal. The code carries no names or network details. Anyone can make a code, so it cannot prove authorship.

## Check the loop

```sh
godot --headless --path . --script res://tests/run_tests.gd -- --suite=first_water
godot --headless --path . --script res://prototype/check_loop.gd
```

The first command checks the rules, all eight three-day paths and damaged saves. The second injects key events into the scene, compares the Chronicle and PCM samples after reopening, and checks visitor isolation. It uses disposable journal files.

## Limits and credits

One local journal keeps the last two verified bells. Starting over and ringing a new bell replaces the current entry. Unfinished choices disappear when you leave. This isolated prototype tests shared decisions. It does not implement walking, inventories, network identity, LAN play, pack loading or the full First Bell simulation. The keyboard is shared on trust. Anyone at it can act for another seat.

Original procedural scenery, bell phrase, Chronicle lines and the two runtime captures by the Commonwild project with Codex, generated from the [prototype source](../../prototype/), CC0-1.0. Text uses Godot’s bundled default font under its engine distribution terms. Code and documentation are AGPL-3.0-only.

## Who dug the channel?

Seats use local nicknames. Ash plays A and D, Pip plays J and L, Moss plays F and H and Wren plays N and M. Press **X** before the first bell to exchange the Digger and Planter jobs. Earlier picks clear so both friends can confirm the change. Reach the west bank together. Pip dug west and Ash planted the pear. Close and return with **R**.

Play again without swapping and keep the same bank. The tree and its tune should stay the same. The first line should credit the other pair of hands. These names identify seats at one keyboard. A visit code or a legacy save only knows the roles. Neither can tell you who played.

If storage fails at a bell, the choice stays in memory. Press **R** or gamepad A to retry. Escape can discard a failed write. If the write finished but verification failed, retry checks that same page. You cannot discard a choice that may already be on disk. If a page was damaged or another session saved first, reload the verified choice with **R** or gamepad A. At the title, **R** retries reading home and **B** retries Reed Marsh. Gamepad A retries an unreadable journal, starting with home. A visit code cannot recover an unsaved marsh decision. On a shared machine, a gamepad’s left and right directions use its seat’s bank and consent keys.

## Take a pear to Reed Marsh

1. Finish all three days at home. Pass the **C1** code to friends for a first visit. On their title screen press **V**, type the code, press Enter and listen. It opens a read-only village. Escape goes home.
2. At home, press **O** at dusk to offer a seed. Read what it carries before agreeing. Each seat uses its right key to agree or its left to decline. One refusal clears all votes. Escape also clears them. No code is sent automatically.
3. For a second visit type the **S1** code under **V**. Inspect the original village, then choose the size of the visiting group with **2**, **3** or **4**. Nothing is planted until the new group agrees on a bank.
4. West starts Reed Lanterns. East starts High Tide Choir. The first interval comes from the original pear. The rest is your valley’s answer. **B** at the title reopens this festival. **R** still opens home.

![Scripted Godot capture of a pear from Amberfold transformed into the Reed Lanterns festival in Reed Marsh](festival.png)

The offer contains the home seat count, three choices, format version and a transcription checksum. Credit comes from the source valley and landmark. There are no personal names, local notes or claim records. The code is a reusable gift between people who trust one another. Anyone can construct one. A checksum cannot authenticate a giver, prevent forwarding or revoke an already shared copy.

Home and Reed Marsh have separate journals. The new group’s first bell replaces the current marsh entry. Old role-only pages and visits cannot issue offers. An interrupted vote expires on exit. A direct seed visit is possible without storing any visit history.

Reproduce with `godot --headless --path . --script res://prototype/check_exchange.gd`. It drives keyboard events and compares both home files by SHA-256 after each visit. The image above comes from that run and shares the procedural art credits above.

## Ask for the pear

After a bell at home or in Reed Marsh, press **K**. The local chronicler can find a line from a day you finished. Try this after watering west twice and choosing the east landmark.

1. Press **Q**, type `first pear` and press Enter. You get the planting. You meant the harvest.
2. Press **2** for Orchard. The new line reads “One pear ripened.” Enter now discards the old suggestion. **U** undoes a card edit. It never rewinds the village.
3. Try **Q** and `fruit`. Review the line and press Enter again to keep it. **N** adds a pair of notes. Escape returns to the bell. Advancing or leaving the village drops this working card.

A small English naive Bayes classifier uses sixteen original, hand-labelled examples in [memory.gd](../../prototype/memory.gd). It selects fixed excerpts from completed events. It cannot invent facts, learn from your village or send queries. Single words can mislead it. Pick a numbered chapter directly to skip it. This is an offline experiment, with no account or model downloads.

Run `godot --headless --path . --script res://prototype/check_chronicler.gd` to replay the correction and check the saved day.

## Take a chapter home

At the keepsake desk, pick one numbered chapter. **A** toggles between that chapter and all completed chapters. **N** includes the two pitches shown for each excerpt. Press **E** to see every line that will leave the desk, then Enter to save or Escape to cancel. Nothing is sent.

Look under the Godot project data folder in `user://keepsakes` for the folder shown on screen. In the editor use **Project → Open User Data Folder**. Every export gets a new folder. Ignore any incomplete folder ending in `.partial`.

- Read or edit the selected line in `chapter.md`. Open `memory.json` to inspect the permitted chapters, selection, format and opaque editing revision.
- When requested, `motif.abc` holds one editable two-note ABC tune per chapter. A score is a transcription, with no recorded performance or synth timbre.
- Give a collaborator only the files you choose. Even an Orchard-only export with notes reveals both banks. The interval identifies the second bank and the outcome tells you whether the first was the same. Press Escape and N to omit notes. No seat aliases, game codes, journal files or search terms are copied. Existing copies cannot be revoked.

For a manual round trip, select Stone at dusk, include all chapters and save. Put a small UTF-8 file named `proposal.json` beside `memory.json`. Copy the exact revision string and choose a chapter from that copy.

```json
{"revision":"replace-with-the-exported-revision","focus":"orchard"}
```

Press **I** for a preview from the latest folder. Enter accepts, a numbered key corrects and **U** undoes. A new edit, including undo, invalidates older replies. An unreadable or oversized reply (over 512 bytes) can be replaced and retried. Save again to keep a new copy. Returning files never edit the journal. Only a chapter choice can come back. Changes to prose or notation stay with the collaborator.

Reproduce the file and scene checks with `godot --headless --path . --script res://prototype/check_packet.gd`.

## Examine a memory offline

Use Godot 4.7.2 as `godot` on PATH and Python 3.10 or newer. Run these from the repository root. [The example](example.json) is a synthetic export of a west pear, a dry spell and Amberfold. It has a fixed revision for tests.

```sh
copy=docs/first-water/example.json
python3 scripts/memory.py village.recall "$copy" --query fruit
python3 scripts/memory.py motif.trace "$copy" --query fruit
python3 scripts/memory.py keepsake.draft "$copy" --query fruit
```

Expect “One pear ripened.”, 294 and 440 Hz about seven semitones apart, then a suggestion for `orchard`. Omit the query to inspect the selected chapter. A search ranks chapters by topic, so a query for “fruit” can also find a dry year with two flowering banks. A missing topic returns `no_match`. If pitches were withheld, `motif.trace` returns `notes_withheld`. Neither operation consults the journal.

For your own village export all three chapters, leaving the desk open. You can also reopen that export later. Replace the example path with your copy of `memory.json`. Save just the JSON from the last command as a new `proposal.json` in that folder. Press **I** in the game to review it. A suggestion based on the sample cannot update your desk.

### Callable API

```python
import json
from pathlib import Path
from scripts.memory import call

packet = json.loads(Path("docs/first-water/example.json").read_text())
assert call("motif.trace", packet, "fruit")["semitones"] == 7
```

Inside Godot, call `preload("res://prototype/operations.gd").run("motif.trace", packet, "fruit")` with a Dictionary. All adapters use that implementation and the same chapter classifier as the desk. The Python bridge starts one headless Godot process per call. Errors have an `error` field. The CLI exits nonzero and reports errors on stderr. This local API has no HTTP listener.

### Optional MCP adapter

A local client can start `python3 scripts/memory.py stdio docs/first-water/example.json` in the repository root. The adapter accepts newline-delimited JSON-RPC over stdio, protocol 2025-06-18. Initialize, send the initialized notification, then list or call the three tools above. Each takes only an optional English `query` of at most 160 characters. Use the returned structured content for a proposed chapter. The adapter cannot save or accept it.

Choose the file yourself before starting. The session keeps that one export in memory. Restart to switch exports. Every chapter in the file is readable by the client. Use a trusted offline client to keep it local. A connected client could send tool results elsewhere. The game needs no client, credentials, hosted model or account. The format accepts fixed public lines from compatible histories, up to 8 KiB. Consistency checks do not establish who made a copy.

```sh
python3 -m unittest discover -s tests/python -p test_memory.py -v
godot --headless --path . --script res://prototype/check_packet.gd -- --cli
```

The first check drives a local protocol session and skips without Godot on PATH. The second sends a real scene export through the CLI, previews a returned choice, accepts it, undoes it and refuses reuse. No third-party client certification or player study is implied.

## Find our hollow by ear

Finish all three days. On a later visit press **H** at the title before you use **R**. Play the four calls with **1** through **4**. The first and last notes are shared. The middle notes remember where you sent the water and what you did about the dry spell.

Press **C** for a pitch guide in Hz. It starts on if you enter with sound off. Each friend uses their right key for “this one” or their left key to reconsider. Changing calls clears all votes. You can replay the same call without losing votes. A different village gives you another try. Find your tune and the original trees and credits return. Escape leaves the journal as it was. **R** always skips the puzzle.

![Scripted Godot capture after three seats picked another village, showing the optional pitch guide](echo.png)

The order changes each round. The other calls use the same group size and landmark with different earlier choices. This is a cooperative prompt, with unlimited retries and hints. It cannot measure recognition unaided. The image shares the procedural credits above. Reproduce the wrong turn, matching PCM and read-only return with `godot --headless --path . --script res://prototype/check_echo.gd`.

## What crossed the stream?

In Reed Marsh, return with **B** after the festival. Press **G** to float a cutting. It carries something the original group decided on the second morning. Tending the same tree twice brings golden fruit. Watering both banks brings a garland of white flowers.

1. Ash sends the cutting from either bank with A or D. Pick a starting bank across the water from where you want it to grow.
2. Pip catches it on the opposite bank with J or L. A miss leaves the cutting afloat.
3. With three friends, Moss braces the landing with F or H. With four, Wren echoes the original spring with N or M. Look for the spring in the first line of the prompt.
4. Escape cancels before the last hand. If the write fails, repeat the last move or cancel. If only verification fails, press **R** or gamepad A to check the same landing. If the landing page is damaged or another session changed it, use **R** or gamepad A again to reopen the last verified garden. Only a verified pass saves the new growth and adds a fifth note. Its pitch depends on the inherited orchard and the local landing. Reopen with **B** to read each helper’s part.

![Scripted Godot capture of an east garland after all four friends passed a cutting from the west](garland.png)

Try west, east, Amberfold at home. Offer the seed, choose Reed Lanterns with four friends and return. Press **G**, **A**, **L**, **H**, **N**. Look for the garland on the east bank. **K** can take the festival and the new line home together. Only local seats appear in the credits. The shared card carries the place and the result.

A garden can finish one graft. Older festival pages remain readable. Only a finished pass creates a new page. Run `godot --headless --path . --script res://prototype/check_graft.gd` to replay cancellation, recovery, a restart and the unchanged home files. The capture uses the procedural credits above.

## Open a borrowed page after the game closes

A friend can take just the exported JSON to a second computer. Start from the repository root and try the sample first.

```sh
godot --path . res://prototype/first_water.tscn -- --keepsake=docs/first-water/example.json
```

Replace the sample path with the path to the exported `memory.json`. The offline desk opens before loading either journal. It knows only the chapters and notes in the file. The scenery is a backdrop. It cannot recreate the original village.

To try a different local assistant, put its `proposal.json` beside the copy. Press **I** and inspect the suggestion. Change chapters to correct it. **A** narrows a multi-chapter copy and **N** can remove included notes. Press **E** and confirm to save a new copy. Escape returns to the title. Missing notes cannot be restored from a text-only copy.

A revision belongs to a snapshot. Reopening an unchanged original can still accept a reply made for that original. Send the revised file to collaborators after a correction. Keep the original if you want to go back. There is no shared server to revoke older copies or identify a sender. Reject files you do not trust.

Run `godot --headless --path . --script res://prototype/check_reopen.gd` to check the fresh desk, wrong-file recovery, scope and unchanged source.
