# Commonwild roadmap

## 12-month north star

A village should remember how friends treated it. Two to four people bring water to a sapling in Mosslight Hollow. When they return, they can find the same tree by its blossom, recognize its melody and read who helped whom. First Bell aims to put that memory in a file the group keeps. Creator Commons lets people add their own plants, songs and stories. The local Living Atlas lets another group visit without changing the original.

These are targets for December 2026 through November 2027. [Progress](PROGRESS.md) records what has been checked. [The quest guide](docs/first-bell-quests.md) reconciles the published waves and their dependencies.

## First release (v0.1) proof bar

First Bell must run from title to the third dusk bell over LAN or direct address. Test two, three and four players. Gather and carry materials, route water, grow and pollinate the orchard, recover from a weak outcome and name a shared landmark. Race for the last item. It must change hands once. Rejoin, resume and replay without losing the last good save.

### The first ten minutes we want to test

- **Minutes 0–2.** One friend stands at the spring. Another chooses a bank. Point to the spot where a pale channel stops. A third friend can carry clay and a fourth can tend the sapling.
- **Minutes 2–5.** Connect the cut and plant together. One player alone should see what is missing. The dry branch opens, a second note answers the first and a line names the two contributions. Show the cue in captions too.
- **Minutes 5–8.** Let the other bank dry. Ask the group to trace the break, save the wilted tree and decide what to name their meeting place.
- **Minutes 8–10.** Quit and return. Can friends find their tree, recognize the phrase and read what changed? Repeat with a different bank. Record observed actions and points of confusion separately from automated checks.

### Six demo targets · 8 December 2026 to 1 March 2027

| Window | Demo | Evidence to bring |
|---|---|---|
| 8–21 Dec | A basket remembers | Gather once, repeat the command and recover a saved, named village with the same hash. |
| 22 Dec–4 Jan | A tree survives | Break a channel, rescue a tree and read the cause in a three-day replay. |
| 5–18 Jan | A readable hollow | Walk from spring to orchard, find the dry tile and fix it with keyboard or pad. |
| 19 Jan–1 Feb | A friend returns | Point out the breach, hear or read the bloom cue and rejoin with the same basket. |
| 2–15 Feb | A story worth keeping | Start at the title, reach dusk and turn the last page with large text and motion off. |
| 16 Feb–1 Mar | A village on another desk | Try three desktop builds, verify credits and recovery, then compare two uncoached groups on different builds. |

### Q1 · Dec 2026–Feb 2027 · First Bell · Come back to our tree

Finish three days in Mosslight Hollow, recover from a broken channel, raise and name a stone together, then return to the same orchard after quitting.

**What must be true**

- Compare a replay with a resumed save for groups of two, three and four. Check the plant, cue and Chronicle together. Observe two different uncoached groups on successive builds.
- Compare a replay with a resumed save for groups of two, three and four. Check the plant, cue and Chronicle together. Observe two different uncoached groups on successive builds.
- Compare a replay with a resumed save for groups of two, three and four. Check the plant, cue and Chronicle together. Observe two different uncoached groups on successive builds.
- Any session replays exactly from a seed and its commands, and saves never destroy the last good file.
- Water routed from the spring makes the orchard grow, and a dry spell can be survived.
- Two to four friends on the same network host, join, rejoin and play one village with nothing duplicated.
- A group plays all three days from title screen to dusk ending without anyone explaining the rules.
- Downloads for Linux, Windows and macOS, a player guide, Spanish, and credits for every asset.
- Two uncoached playtest groups, and an honest yes, no or not-yet verdict on the v0.1 promise.

### Q2 · Mar–May 2027 · Living Ecology · Hear the seasons

Try the same planting in Mosslight Hollow, a salt marsh and a cedar ridge. Follow pollinators for four seasons and listen for the landmark motif.

**What must be true**

- Replay each valley across four seasons. Change one water route and trace the effects on soil, pollination, fruit and score. Reopen the v0.1 fixtures unchanged.
- Replay each valley across four seasons. Change one water route and trace the effects on soil, pollination, fruit and score. Reopen the v0.1 fixtures unchanged.
- Replay each valley across four seasons. Change one water route and trace the effects on soil, pollination, fruit and score. Reopen the v0.1 fixtures unchanged.
- Play a four-season story in three different valleys.
- Watch soil, water, plants and pollinators change season by season.
- Hear music that remembers your landmarks and seasons.
- Open every v0.1 save and replay in v0.2 without loss.
- Keep four-player sessions smooth on an ordinary laptop.

### Q3 · Jun–Aug 2027 · Creator Commons · Write a valley song

An artist, musician, writer and programmer each preview and validate a declarative pack. Play one session with all four contributions.

**What must be true**

- Load the base village through the same contract. Show four credits in play and point an author to the exact field when a licence or dependency is missing.
- Load the base village through the same contract. Show four credits in play and point an author to the exact field when a licence or dependency is missing.
- Load the base village through the same contract. Show four credits in play and point an author to the exact field when a licence or dependency is missing.
- Make, preview, check and share a pack from documentation alone, without engine code.
- Play a session mixing packs from four different creators, each credited on screen.
- Get plain-language messages for every pack problem.
- Load the base game through the same pack format the community uses.

### Q4 · Sep–Nov 2027 · Living Atlas · Visit without changing the past

Share one original village file through a curated local catalog. A second group visits, sees the makers and grows a borrowed seed in its own valley.

**What must be true**

- Compare source hashes before and after a visit. Explain missing packs, verify consent and show the borrowed seed in a separate save with attribution.
- Compare source hashes before and after a visit. Explain missing packs, verify consent and show the borrowed seed in a separate save with attribution.
- Compare source hashes before and after a visit. Explain missing packs, verify consent and show the borrowed seed in a separate save with attribution.
- Export and import a village with its Chronicle, plants and landmarks intact.
- Visit another group's village with a guarantee that visiting cannot change it.
- Take a seed, story or seasonal challenge from the Atlas into your own village.
- Explore a free, self-hostable relay only after explicit owner approval. Local file exchange must work offline.
- Clear Atlas rules for credit, consent and moderation.

## Beyond year one

**2029.** Aim for hundreds of credited packs, thousands of visits to shared villages and ten languages. Test a school club’s first pack from a translated guide with keyboard, controller, captions and large text.

**2031.** A village made in 2027 should still replay. Publish the format and check compatibility with at least three independent projects. See the [machine-readable targets](tanduna/roadmap.json).

Combat and monetization stay out. Hosting and relays require separate owner approval. The [project mandate](AGENTS.md) records the original decisions.

## Preserved roadmap task registry (`CW-GAME-001` – `CW-GAME-006`)

Original task identities, dependency order, and acceptance criteria are preserved below for historical reference. Several early quests now share one review.

### Phase 1: First Bell (Q1)

#### CW-GAME-001 — Deterministic Mosslight Hollow simulation greybox

**Status:** Planned. See the [current quest guide](docs/first-bell-quests.md).

**Dependencies:** Repository setup and T3 Godot 4.7.2 scaffold.  
**Goal:** Deterministic Mosslight Hollow simulation greybox.

**Acceptance criteria**
- [ ] A fixed seed plus the same command sequence produces the same settlement snapshot.
- [ ] Every primary action changes state or returns a visible reason.
- [ ] Save and resume preserve day, placements, flows, and Chronicle inputs.

#### CW-GAME-002 — Host-led 2–4 player First Bell vertical slice

**Status:** Planned. See the [current quest guide](docs/first-bell-quests.md).

**Dependencies:** `CW-GAME-001`  
**Goal:** Host-led 2–4 player First Bell vertical slice.

**Acceptance criteria**
- [ ] Two, three, and four players join and act in parallel.
- [ ] The group rings three bells, reads resulting changes, and recovers from one weak outcome.
- [ ] The group names a landmark, saves, and reaches a clean ending without combat or grind.

### Phase 2: Creator Commons (Q3)

#### CW-GAME-003 — Versioned contribution-pack format and reference packs

**Status:** Planned.  
**Dependencies:** `CW-GAME-001`, `CW-GAME-002`  
**Goal:** Versioned contribution-pack format and reference packs.

**Acceptance criteria**
- [ ] Packs declare stable IDs, dependencies, attribution, license, supported version, and validation fixture.
- [ ] Missing or incompatible content returns a specific author-facing message.
- [ ] The original vertical slice loads from packs.

#### CW-GAME-004 — Creator workflow with four cross-discipline reference contributions

**Status:** Planned.  
**Dependencies:** `CW-GAME-003`, `CW-GAME-002`  
**Goal:** Creator workflow with four cross-discipline reference contributions.

**Acceptance criteria**
- [ ] An artist, writer, musician, and programmer can each make, preview, validate, and package one small addition from documentation.
- [ ] The combined pack completes a First Bell session.
- [ ] Attribution remains visible.

### Phase 3: Living Atlas (Q4)

#### CW-GAME-005 — Finite settlement package and visit-safe presentation

**Status:** Planned.  
**Dependencies:** `CW-GAME-003`, `CW-GAME-004`  
**Goal:** Finite settlement package and visit-safe presentation.

**Acceptance criteria**
- [ ] Export and import preserve visible settlement state and Chronicle.
- [ ] Unavailable optional packs are reported clearly.
- [ ] A visitor can tour without mutating the original package.

#### CW-GAME-006 — Curated Living Atlas prototype

**Status:** Planned.  
**Dependencies:** `CW-GAME-005`  
**Goal:** Curated Living Atlas prototype.

**Acceptance criteria**
- [ ] One group publishes to a prototype catalog and another inspects provenance and required packs.
- [ ] The second group visits and selects one seed, memory prompt, or seasonal challenge to use locally.
- [ ] The exchange does not merge world ownership or create a global economy.

## Completion evidence

A milestone or task is marked complete only after its acceptance criteria are demonstrated in merged code, automated checks pass in GitHub Actions CI, and—where required—real human playtest observations are recorded.
