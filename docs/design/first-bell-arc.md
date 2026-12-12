# First Bell · Where the water turned

This is a writing brief for Mosslight Hollow. The events are proposed inputs to the Chronicle. None of the lines should appear simply because the clock advanced.

## Day one · Listen for a reply

A pale furrow ends a spade’s length short of the pear roots. At the spring, the Digger can see the water. Downhill, the Planter can see where it needs to go. One points, the other brings clay. A third friend can lay a holding channel and a fourth can tend the next planting.

Let the group follow the darkening soil to the last bend. The spring’s single low note gets an answer the moment water reaches the field. The first bell sounds twice, low then high. It means the route is worth remembering. At the next dawn, let friends find it again by sound or caption.

## Day two · Choose what to keep

The morning starts with a question. Should we send the last two baskets of clay to the knoll or keep water by the roots? The spring will run short today. Show the far end of its reach before asking for a choice.

A holding channel beside the tree can keep the roots damp. Without it, a leaf may fold. One friend can trace the short route back to the spring while another restores flow inside the recovery window. The moment to watch is the leaf opening again. If they arrive late, the bent tree stays in the orchard. The book can remember the dry spell without inventing a rescue.

The second bell holds a lower note a little longer. It means the village has lived through a hard afternoon, even if one branch is still bare.

## Day three · Give directions home

The knoll catches the morning light. Take turns bringing clay and stone. The last stone should leave room for a name. Ask where the group would meet if someone came back late. Try Reedrest for the bend or Amberfold for the bank that holds the sun.

An open flower is enough to mark the day. A ripe pear earns its own line only if the simulation reports one. A newly planted sapling has just two later day starts before dusk. To test harvest in CW-Q20 under the CW-Q16 growth rule, propose an existing young tree alongside the new planting in the map fixture. Map and simulation owners must agree before changing either brief.

At the third bell, five bronze tones overlap. Let the last chord ring as the book opens. The camera draws back. Leave the bent tree in view. Read the actual route, any recovery and the chosen name together. Keep the finished village and Chronicle locally. Offer a return only after a verified save. On failure, show the retry and preserve the previous page.

## Twelve moments to listen for

| Moment | Trigger | Only record when |
|---|---|---|
| First dark soil | `water_reached_field` | Water reaches a field for the first time |
| First white petal | `first_blossom` | A tree actually flowers |
| First ripe pear | `first_fruit` | A tree reaches fruit |
| Folded leaf | `tree_wilted` | A tree enters wilt |
| Open leaf | `tree_recovered` | A tree regains its earlier stage |
| Full spring | `dry_spell_ended` | The spell ends, regardless of tree health |
| Foundation | `landmark_started` | The first contribution lands |
| Upright stone | `landmark_raised` | The build reaches its final stage |
| A place to meet | `landmark_named` | A name is accepted |
| Answering bell | `bell_rung` | The completed day is 1 |
| Long bell | `bell_rung` | The completed day is 2 |
| Dusk bell | `bell_rung` | The completed day is 3 |

Use the day of the accepted ring before advancing the clock. Filter by `day` where present before seeded selection. The three bell lines also use the actual day placeholder. Bind `landmark` to the accepted name. Ignore missing events and never print unfilled fields.

## How friends enter the book

These six co-actions are proposed derived events for later integration. Require two distinct actors. Bind `player_a` and `player_b` to their display names, never account identifiers. Choose one variant per event. For example, when Ash restores water to Pip’s wilting tree, the page can read “Ash brought water back to Pip’s tree. One leaf lifted.”

| Co-action | Trigger | Evidence |
|---|---|---|
| Shared cut | `channel_shared` | Two builders on one connected run, in either order |
| Shared harvest | `harvest_shared` | Both picked from the same orchard |
| Rescue | `sapling_shared` | A restored flow, B planted the recovered tree |
| Agreed name | `name_agreed` | A and B confirmed the accepted landmark name |
| Return | `friend_returned` | A rejoined while B was present |
| Last bell | `dusk_shared` | A and B participated in the third ring |

No chat log is needed. A name alone cannot establish agreement. Keep any line without sufficient evidence silent.

## Check the event bindings

Run `python3 -m unittest scripts.validate_chronicle_templates -v` from the repository root. The check first validates the original lines, then changes a day, trigger or binding in memory. Each altered example must fail. For a shared cut, try a straight channel with the second player digging first. Both lines should still fit without a bend or flowing water.
