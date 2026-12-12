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
