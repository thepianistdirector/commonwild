# Commonwild Roadmap

This roadmap reflects the project direction confirmed by the owner on 2026-12-08 and preserves the original `CW-GAME-001` through `CW-GAME-006` task identities and dependency order. Unimplemented items are marked honestly; nothing is complete until verified code and tests are merged.

## 12-month north star

Deliver a playable, replayable **2–4 player First Bell vertical slice** in Mosslight Hollow, turn its seams into **community creator packs** (code, art, writing, music), and enable a **shareable local Living Atlas** where groups can tour and borrow inspiration from each other's finite settlements.

*(Owner decisions: `2026-12-08-commonwild-commonwild-north-star-49b885`, `2026-12-08-commonwild-commonwild-first-audience-7eb310`.)*

### Initial audience (first 3 months)

- Godot 4 / GDScript developers building deterministic simulation, scene interaction, and LAN networking.
- Indie artists, musicians, and writers shaping Mosslight Hollow's visual, folklore, and adaptive audio identity.
- Small groups of 2–4 players playtesting early builds together.

### First release (v0.1) proof bar

`v0.1` must prove one complete, deterministic **First Bell** session:

- **Three in-game days in Mosslight Hollow:** gather and carry resources, route water, grow and pollinate an orchard, name a shared landmark, and reach a clean dusk ending.
- **2–4 players over LAN / direct address:** host-authoritative simulation where concurrent actions never duplicate resources or desync state.
- **Save and resume:** atomic persistence preserving day, placements, water/ecology flows, and Chronicle inputs, with safe recovery if a save file is corrupt.

*(Owner decision: `2026-12-08-commonwild-commonwild-first-release-proof-a0a778`.)*

### Hard out of scope

- **Combat** and **monetization** are permanently out of scope.
- Community-hosted servers or optional paid relays are **not** ruled out for future phases, but require explicit owner approval before any spend or hosted service is introduced; `v0.1` ships LAN/direct-only.

*(Owner decision: `2026-12-08-commonwild-commonwild-out-of-scope-e19da2`.)*

---

## Milestones and observable outcomes

### Milestone W1: First Bell (`v0.1` target)

**Observable outcome:** Two to four players connect over LAN/direct address, play through three days in Mosslight Hollow (water routing, orchard growth, shared landmark, Chronicle, dusk ending), save and resume cleanly, and confirm deterministic state from fixed seeds and command logs.

- **Stack:** Godot 4.7.2 + typed GDScript, host-owned simulation, LAN/direct `ENetMultiplayerPeer`.
- **Preserved roadmap tasks:**
  - **`CW-GAME-001` — Deterministic Mosslight Hollow simulation greybox** *(Status: Ready to build; dependencies: none)*
    - [ ] A fixed seed plus the same command sequence produces the exact same settlement snapshot and hash.
    - [ ] Every primary action changes state or returns a visible, typed rejection reason.
    - [ ] Atomic save and resume preserve day, placements, water/ecology flows, and Chronicle inputs, rejecting corrupt files without losing the last valid save.
  - **`CW-GAME-002` — Host-led 2–4 player First Bell vertical slice** *(Status: Planned; dependencies: `CW-GAME-001`)*
    - [ ] Two, three, and four players join over LAN/direct and act in parallel under host authority.
    - [ ] The group rings three bells, reads ecological and musical changes, and recovers from at least one weak outcome.
    - [ ] The group names a landmark, saves/resumes, and reaches a clean dusk ending without combat or grind.

### Milestone W2: Creator Commons

**Observable outcome:** External contributors (artist, writer, musician, programmer) can each create, preview, validate, and package a small addition from repository docs and have the combined pack complete a First Bell session with visible attribution.

- **Preserved roadmap tasks:**
  - **`CW-GAME-003` — Versioned contribution-pack format and reference packs** *(Status: Planned; dependencies: `CW-GAME-001`, `CW-GAME-002`)*
    - [ ] Packs declare stable IDs, dependencies, attribution, license, supported version, and validation fixture.
    - [ ] Missing or incompatible pack content returns a specific author-facing error.
    - [ ] The First Bell vertical slice loads its content from reference packs.
  - **`CW-GAME-004` — Creator workflow with four cross-discipline reference contributions** *(Status: Planned; dependencies: `CW-GAME-003`, `CW-GAME-002`)*
    - [ ] An artist, writer, musician, and programmer can each make, preview, validate, and package one small addition from documentation.
    - [ ] The combined pack completes a First Bell session.
    - [ ] Attribution remains visible in-game and in exported metadata.

### Milestone W3: Living Atlas

**Observable outcome:** Groups can export a finished finite settlement, tour another group's settlement safely without mutating it, inspect provenance/pack dependencies, and adopt a seed, memory prompt, or seasonal challenge locally.

- **Preserved roadmap tasks:**
  - **`CW-GAME-005` — Finite settlement package and visit-safe presentation** *(Status: Planned; dependencies: `CW-GAME-003`, `CW-GAME-004`)*
    - [ ] Export and import preserve visible settlement state and Chronicle.
    - [ ] Unavailable optional packs are reported clearly without crashing.
    - [ ] A visitor can tour a settlement package without mutating the original archive.
  - **`CW-GAME-006` — Curated Living Atlas prototype** *(Status: Planned; dependencies: `CW-GAME-005`)*
    - [ ] One group publishes a settlement package to a prototype catalog and another inspects provenance and required packs.
    - [ ] The second group visits and selects one seed, memory prompt, or seasonal challenge to use locally.
    - [ ] The exchange does not merge world ownership or introduce a global economy.

## Completion evidence

A milestone or task is complete only after its acceptance criteria are demonstrated in merged code, automated checks pass in CI, and (where required by the task) real human playtest observations are recorded.
