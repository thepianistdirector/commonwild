# Project images

The files in this folder are the project's Tanduna page images; [`images.json`](images.json) lists their alt text and which one is the cover.

These images show the intended look and ideas of Commonwild. They are **illustrations made with an image model, not screenshots**: no playable build exists yet. They contain no text, no real people and no brands.

| File | Shows | Size |
|---|---|---|
| `cover.jpg` | Mosslight Hollow at dusk: spring, water channels, fields, orchard, landmark stone and bell tower. Used as the project cover. | 1664 × 936 JPEG (16:9) |
| `scene-irrigation.jpg` | A game-like top-down view: dry soil, a dug water channel, and moist soil with saplings. | 1664 × 936 JPEG (16:9) |
| `loop-diagram.jpg` | The First Bell loop as a picture: spring, channel, orchard, named landmark and dusk bell around the Chronicle book. | 1664 × 936 JPEG (16:9) |
| `atlas-mock.jpg` | A concept of the Living Atlas: six different finished villages on a map table, one selected. | 1664 × 936 JPEG (16:9) |

## Tool and provenance

- **Tool:** the Codex CLI (version 0.172.0) and its built-in image generation tool, run on 2026-12-08 through the maintainer's account pool.
- **Post-processing:** the generator returned 1672 × 941 images; each was centre-cropped to exactly 16:9 (1664 × 936) and re-encoded as JPEG (about 350–440 KB each) to fit Tanduna's image limits. No other edits.
- **Licence:** AI-generated, no human authorship claimed. The project dedicates them to the public domain under `CC0-1.0`.

## Prompts

Each prompt was the shared paragraph followed by a blank line and the paragraph for that file.

**Shared paragraph**

> Paint a wide 16:9 gouache storybook illustration for Commonwild, an original cozy cooperative village game. Aim for 2048 × 1152 pixels. Use a soft top-down three-quarter view, moss green, warm clay ochre, slate blue water, cream and dusk amber, gentle rim light and visible paper grain. Keep the mood calm, nonviolent and hopeful. Absolutely no text, letters, numbers, signs, logos, UI labels, watermarks, real people, brands or weapons.

**`cover.jpg`**

> Aerial establishing shot of Mosslight Hollow at golden dusk, viewed from a high hillside. The upper-left quarter is quiet amber sky fading into far hills. The rest looks steeply down across the entire settlement. A small spring feeds a network of hand-dug channels leading from dry ochre plots to dark damp fields with green crops. Beside them stand a young fruiting orchard, a distinctive cleft landmark stone and a modest wooden tower with a warmly glowing bell. Exactly four distant villagers cooperate along one channel in the middle distance, each figure only as tall as a cottage doorway, about two percent of the image height. Frame the landscape as the subject.

**`scene-irrigation.jpg`**

> Look steeply down on one playable patch of farmland. Fill the frame edge to edge with the ground plane of a regular square tile grid, roughly twelve tiles across. The left third is dry cracked ochre soil. A freshly dug narrow channel runs down the middle, carrying slate blue water. The right third is moist dark soil with small sprouting saplings. Exactly two tiny stylised villagers work on separate tiles, one carrying red clay, one carrying a basket of seeds. Each figure fits inside a single tile. Show the crops, clay and water from above. Keep every row legible and the camera high enough that the horizon stays outside the picture.

**`loop-diagram.jpg`**

> On cream paper, arrange exactly five separate painted vignettes around a circle. Clockwise from the top they show a bubbling spring, a freshly dug channel, a blossoming orchard tree, a distinctive cleft landmark stone identifiable by shape alone, and a glowing dusk bell in its wooden frame. A single flowing painted stream joins all five around the outside. At the centre place a small open handmade book. Its pages show only little painted village drawings. Keep all five silhouettes separate from the book.

**`atlas-mock.jpg`**

> Paint an illustrative village-selection concept. A wooden map-table frame holds exactly six miniature village paintings in a tidy three-column, two-row grid, all fully visible. Top row, left to right: a marsh causeway on stilts, a cedar ridge settlement, an orchard hollow. Bottom row: terraced river fields, a lantern-lit meadow village, a stone arch bridge village. Highlight only the orchard hollow with a soft amber edge glow. Use a few small decorative pictorial icons carved into the wood. The whole interface is a handmade object.
