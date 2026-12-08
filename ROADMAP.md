# Commonwild 12-Month Vision & Roadmap

This roadmap captures the owner-approved direction (2026-12-08) and preserves the original `CW-GAME-001` through `CW-GAME-006` task identities and dependency order. Unimplemented work is marked honestly; nothing is marked complete until verified code and checks are merged.

## Why Commonwild exists

Multiplayer world-building today forces a bad trade: either turn friendship into combat and grind, or rent your shared memories from a corporation whose servers can vanish overnight.

**What Commonwild changes:** Small groups of friends, families, and indie creatives get a **non-violent, player-owned living world** where cooperation itself is the core mechanic. Diverting a spring, nurturing a dry orchard back to life, naming a stone bridge, or ringing the dusk bell literally reshapes the settlement's ecology, the folklore recorded in its Chronicle, and the harmonic stems of its music. Every finished village becomes a permanent, portable artifact you own, replay, remix, and share—with zero combat, zero monetization, and zero corporate lock-in.

## 12-month north star (by December 2027)

Make Commonwild the **open-source benchmark for cooperative living worlds**: a polished, moddable 2–4 player Godot 4 game with an active **Creator Commons** of cross-discipline community packs (code, art, writing, music) and a **Living Atlas** of portable community settlements that groups can tour read-only and draw local inspiration from—playable over LAN/direct from day one and optionally connectable through open, self-hostable community relays once approved.

*(Owner decisions: `2026-12-08-commonwild-commonwild-north-star-49b885`, `2026-12-08-commonwild-commonwild-ambition-12m-9ddad7`, `2026-12-08-commonwild-commonwild-first-audience-7eb310`.)*

### Initial audience (first 3 months)

- Godot 4 / GDScript engineers who care about deterministic simulation, clean architecture, and reliable multiplayer.
- Indie artists, musicians, and writers who want a living, open-source canvas where their work ships with visible attribution.
- Small groups of 2–4 friends willing to playtest early builds and tell us honestly where cooperation shines or stalls.

### First release (v0.1) proof bar

`v0.1` must prove one complete, deterministic **First Bell** session:

- **Three in-game days in Mosslight Hollow:** gather and carry resources, route water, grow and pollinate an orchard, name a shared landmark, and reach a clean dusk ending.
- **2–4 players over LAN / direct address:** host-authoritative simulation where parallel actions never duplicate resources or desync state.
- **Save and resume:** persistence preserving day, placements, water/ecology flows, and Chronicle inputs, with safe recovery from corrupt files.

*(Owner decision: `2026-12-08-commonwild-commonwild-first-release-proof-a0a778`.)*

### Hard out of scope

- **Combat** and **monetization** are permanently out of scope.
- Community-hosted servers or optional paid relays remain **open for future phases** (never enabled or funded without explicit owner approval; `v0.1` stays LAN/direct-only).

*(Owner decision: `2026-12-08-commonwild-commonwild-out-of-scope-e19da2`.)*

---

## Quarterly 12-Month Arc

### Q1 (Months 1–3) — `v0.1` First Bell: The Deterministic Living Village *(Wave 1)*

- **What a user can do:** Download native builds (macOS/Linux/Windows), host a 2–4 player LAN/direct session in **Mosslight Hollow** in under 30 seconds, gather/carry resources, dig water channels that visibly irrigate dry soil, raise a fruiting orchard, name a shared landmark, save/resume cleanly mid-session, and reach an earned 3-day **Dusk Chronicle** ending—with full keyboard and gamepad support.
- **Observable outcomes:**
  - Pure headless GDScript simulation (`sim/`) passes deterministic replay checks in GitHub Actions CI on every PR.
  - 2, 3, and 4 players connect and act in parallel with zero duplicate-resource races under host authority.
  - At least two uncoached human playtest groups (2–4 players) complete a 3-day session and understand water -> orchard -> dusk without verbal coaching.
- **What must be true to hit Q1:** Simulation stays 100% decoupled from Godot presentation/UI from commit one; every state change routes through bounded command intents; save writes are atomic and preserve the last valid file on corruption.

### Q2 (Months 4–6) — `v0.2` Living Ecology, Adaptive Score & Multi-Season Chronicles *(Wave 1 Expansion)*

- **What a user can do:** Play multi-season arcs (Spring Thaw, Summer Pollinator Surge, Autumn Harvest, Lantern Dusk) across **3 distinct biomes** (Mosslight Hollow, Saltmarsh Causeway, Cedar Ridge); watch water tables, soil fertility, flora, and pollinators react across seasons; read illustrated **Village Chronicles** grounded in actual session events; hear a **multi-stem adaptive musical score** where instruments enter and remember named landmarks; replay any session deterministically from a compact command log.
- **Observable outcomes:**
  - Data-driven ecology graph loads species, seasonal modifiers, and Chronicle templates from declarative JSON rather than hardcoded scripts.
  - Multi-stem audio mixer transitions smoothly across village states with loudness/accessibility controls and caption cues.
  - Stable 60 FPS on mid-range laptops with 4 active players and full seasonal ecology ticking.
- **What must be true to hit Q2:** Early indie artists, musicians, and writers land attributed CC0/CC-BY-4.0 starter kits in Q1–Q2; deterministic replay logs remain backward-compatible across patch releases.

### Q3 (Months 7–9) — `v0.3` Creator Commons: Modding Studio & Reference Packs *(Wave 2)*

- **What a user can do:** An artist, writer, musician, or programmer with no engine-internals experience can create, live-preview, validate, and bundle a versioned **Commonwild Pack** (new plants, landmarks, folklore arcs, music stems, or biome tiles) in under an hour—and play a complete 2–4 player session combining packs from 4 separate creators with visible in-game attribution.
- **Observable outcomes:**
  - Core First Bell content loads 100% through the exact same versioned pack contract used by community creators.
  - CLI validator (`validate_pack`) rejects broken references, incompatible versions, or missing asset licenses with pinpointed author-facing messages.
  - Four cross-discipline reference packs (art, writing, music, code) ship in-repo and pass end-to-end First Bell integration tests together.
- **What must be true to hit Q3:** Strict separation between declarative content packs (safe by default) and reviewed code extensions; hot-reloadable pack preview scene; zero unattributed assets accepted into the ecosystem.

### Q4 (Months 10–12) — `v1.0` The Living Atlas & Open Community Realms *(Wave 3)*

- **What a user can do:** Export any finished settlement as a self-contained, hash-verified `.commonwild` package; publish it to the curated **Living Atlas**; tour another group's settlement in **visit-safe read-only mode** (walking their orchard, reading their Chronicle, hearing their score) and borrow a seed, folklore prompt, or seasonal challenge into your own village without merging ownership or creating a global economy; optionally connect across the internet via an open-source, self-hostable community relay/lobby server so friends join with an invite code and zero port-forwarding.
- **Observable outcomes:**
  - Export/import round-trip preserves full visual state and Chronicle; missing optional packs degrade gracefully with clear provenance notices.
  - Visit-safe tour mode provably cannot mutate the source settlement archive.
  - Curated Living Atlas catalog launches with community-submitted villages and provenance inspection; any hosted relay infrastructure requires explicit owner sign-off before spend.
- **What must be true to hit Q4:** Stable `v1` settlement archive schema with deterministic replay compatibility; clear moderation/provenance rules for the public Atlas; optional open relay protocol kept strictly free of vendor lock-in or paywalls.

---

## Preserved Roadmap Task Registry (`CW-GAME-001` – `CW-GAME-006`)

Original task identities, dependency order, and acceptance criteria are preserved below so historical plans and Tanduna quests map 1:1.

### Wave 1: First Bell (Q1)

#### CW-GAME-001 — Deterministic Mosslight Hollow simulation greybox

**Status:** Planned (after T3 Godot scaffold).  
**Dependencies:** Repository setup and T3 Godot 4.7.2 scaffold.  
**Goal:** Deterministic Mosslight Hollow simulation greybox.

**Acceptance criteria**
- [ ] A fixed seed plus the same command sequence produces the same settlement snapshot.
- [ ] Every primary action changes state or returns a visible reason.
- [ ] Save and resume preserve day, placements, flows, and Chronicle inputs.

#### CW-GAME-002 — Host-led 2–4 player First Bell vertical slice

**Status:** Planned.  
**Dependencies:** `CW-GAME-001`  
**Goal:** Host-led 2–4 player First Bell vertical slice.

**Acceptance criteria**
- [ ] Two, three, and four players join and act in parallel.
- [ ] The group rings three bells, reads resulting changes, and recovers from one weak outcome.
- [ ] The group names a landmark, saves, and reaches a clean ending without combat or grind.

### Wave 2: Creator Commons (Q3)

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

### Wave 3: Living Atlas (Q4)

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
