# Mosslight Hollow · tile key

Use 32 × 32 px frames with nearest filtering, no spacing or margins. Read left to right from the top left. Place transparent trees and buildings over a ground cell. The lower edge of each shadow marks the base.

| Sheet | Columns × rows | Order |
|---|---|---|
| ground.png | 7 × 1 | Dry cracks, irrigated soil, rock, bedrock, path, spring, still channel |
| orchard.png | 5 × 1 | Sapling, young, blossom, fruit, wilted |
| flow.png | 4 × 4 | Four time steps across each row. Straight north–south, corner north–east, T without north, cross. Rotate the whole cell to orient it. |
| landmarks.png | 4 × 1 | Idle bell, ready bell, unnamed stone, named stone |

**Palette.** Clay #BB6844, dry earth #D79B5E, damp earth #694537, path #D8AC74, rock #82766C, bedrock #514F50, ink #273B39, pool #2C767D, current #6FD1C0, spruce #205145, leaf #548747, new growth #AACC58, cream #FFF2CD, pear #FFAC37 and roof #C94337. Dark edges and cream highlights carry the shape.

**Motion.** Step through columns 0, 1, 2, 3 and wrap directly to 0 at six frames per second. Each ripple advances two pixels per frame with eight-pixel spacing. Hold one frame for reduced motion. Keep a disconnected channel still.

**Reading without hue.** Dry earth cracks, wet earth has short horizontal furrows and water has a double bank. Look for two leaves, a small crown, five flowers, three hanging pears or a bent stem. The ready tower adds rays. A flag and plaque identify a named stone.
