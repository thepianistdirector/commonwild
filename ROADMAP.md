# Commonwild Roadmap

Commonwild is a free, open-source game where two to four friends build a small village together, with no fighting and no shop. This roadmap says what we build next, in what order, and what each step lets people do. Nothing here is marked done until it is merged, tested and, where it matters, played by real people.

The same roadmap appears on the [Commonwild page on Tanduna](https://tanduna.com/projects/commonwild), where every step below is a quest anyone can pick up.

## What Commonwild changes

Most games about building a world together either turn friends into rivals or keep your world on a company's server that can disappear. In Commonwild, working together *is* the game. You dig a channel from the spring, the dry field turns green, the saplings you planted bloom, the group names a landmark, and at dusk someone rings the village bell. The village remembers: its plants, its music and a short written history (the Chronicle) all change with what your group actually did. When you finish, the village is a file you keep, replay and share.

## 12-month north star (by December 2027)

By the end of 2027 a small group can download Commonwild, play a calm three-day village session together over their home network, add community-made plants, music, stories and maps without touching code, and visit other groups' finished villages to borrow an idea for their own. Everything is free and open source, and every asset shows who made it.

*(Owner decisions: `2026-12-08-commonwild-commonwild-north-star-49b885`, `2026-12-08-commonwild-commonwild-ambition-12m-9ddad7`, `2026-12-08-commonwild-commonwild-first-audience-7eb310`.)*

### First release (v0.1) proof bar

v0.1, the **First Bell** release, must prove one complete session in the starting valley, Mosslight Hollow:

- **Three in-game days:** gather and carry materials, route water, grow an orchard, name a shared landmark and reach a calm dusk ending.
- **Two to four players** on the same network or by direct address, where two people grabbing the same thing never duplicates it.
- **Save and resume** that keeps everything and never destroys the last good save.

*(Owner decision: `2026-12-08-commonwild-commonwild-first-release-proof-a0a778`.)*

### Hard out of scope

- **Combat** and **monetization** are permanently out of scope.
- Community-run servers or optional relays stay open for later phases, but nothing paid or hosted is added without explicit owner approval; v0.1 is home-network and direct-address only.

*(Owner decision: `2026-12-08-commonwild-commonwild-out-of-scope-e19da2`.)*

---

## The next 3 months (8 December 2026 – 1 March 2027)

The whole quarter is planned as six two-week waves of quests, all published on Tanduna. Each wave ends with something that is true for players. Five starter quests (CW-Q02, Q03, Q04, Q05 and Q12) are already open for code, writing, art, sound and playtesting, so every kind of contributor can land a first piece while the waves below run. Later quests depend on earlier ones, and each quest says what must be merged first.

### December 2026: the village exists and remembers

We start with the pieces nobody sees but everything needs. Players' actions change the village, every refused action says why, days pass and the bell rings, saves are safe, and any session can be replayed exactly. Writers sketch Mosslight Hollow and the three-day arc on paper first. By early January, water reaching a field makes the orchard grow, a dry spell can be survived, and the village writes its own Chronicle, all checked by automatic tests.

**Waves:** 1 The village remembers what you do · 2 Water makes things grow.

### January 2027: see it, then share it

The village appears on screen. One person can walk around Mosslight Hollow with a keyboard or a gamepad, dig a channel and watch water flow and saplings grow, among villagers you can tell apart and to a calm theme. In the second half of the month the village becomes multiplayer: one player hosts, friends on the same network join, and a stress test proves that four people grabbing the same things never duplicates anything. Dropping out and rejoining keeps your things.

**Waves:** 3 See and walk the village · 4 Play together with friends.

### February 2027: the full session and the first release

We assemble the full session, from title screen to dusk ending, with music and captions, settings and accessibility options, a translation table and friends found on the local network without typing an address. Then we build downloads for Linux, Windows and macOS, write a player guide and a troubleshooting page, credit every asset on screen, and add Spanish. Two real groups play it without coaching; v0.1 is ready when they understand water, orchard and dusk on their own.

**Waves:** 5 The full First Bell session · 6 Download and play v0.1.

### Waves at a glance

| Wave | Dates | Name | True when it is done | Quests |
|---|---|---|---|---|
| 1 | 8–21 Dec | The village remembers what you do | The village accepts every action, explains every refusal, keeps time across three days, saves safely and replays exactly. | CW-Q13, Q06, Q07, Q14, Q15, Q19, Q48, Q49, Q50 |
| 2 | 22 Dec–4 Jan | Water makes things grow | Water makes the orchard grow, a dry spell can be recovered from, and the village writes its own Chronicle. | CW-Q16, Q17, Q18, Q47, Q20, Q24, Q34, Q26, Q51 |
| 3 | 5–18 Jan | See and walk the village | One person can walk around Mosslight Hollow, dig a channel and watch water and saplings respond on screen, with sound. | CW-Q21, Q22, Q08, Q23, Q25, Q32, Q52, Q53 |
| 4 | 19 Jan–1 Feb | Play together with friends | Two to four friends on the same network can host, join, rejoin and play one village with nothing duplicated. | CW-Q09, Q27, Q28, Q29, Q30, Q31, Q33, Q35 |
| 5 | 2–15 Feb | The full First Bell session | A group can play all of First Bell, from title screen to dusk ending, without anyone explaining the rules. | CW-Q36, Q37, Q38, Q39, Q40, Q45, Q54, Q55 |
| 6 | 16 Feb–1 Mar | Download and play v0.1 | Anyone can download First Bell v0.1 for Linux, Windows or macOS, play it with friends in English or Spanish and see who made every asset. | CW-Q41, Q42, Q43, Q44, Q46, Q56, Q57, Q58 |

That is 50 quests in the six waves, plus the five open starters. Every quest, with its goal, steps, checks and allowed files, is in [`tanduna/quests.json`](tanduna/quests.json) and on [the Tanduna roadmap](https://tanduna.com/projects/commonwild/roadmap). The machine-readable vision and quarters are in [`tanduna/roadmap.json`](tanduna/roadmap.json). The wave grouping, with each quest's dependencies, is in [`tanduna/quarter-plan.json`](tanduna/quarter-plan.json).

---

## 12 months: what you can do at the end of each quarter

### Q1 (December 2026 – February 2027): v0.1 First Bell

**At the end of the quarter you can:** download Commonwild for your computer, invite up to three friends on your home network, and play a three-day village session where your water channels, orchard and named landmark change what you see, hear and read, then save it and come back later. Today you cannot play anything.

**What must be true:** the village logic stays separate from graphics so it can be tested in seconds; every change goes through small checked actions; saves never destroy the last good file; two uncoached groups understand the session on their own.

### Q2 (March – May 2027): v0.2 Living ecology and seasons

**At the end of the quarter you can:** play a longer story across four seasons in three different valleys (Mosslight Hollow, a salt-marsh causeway and a cedar ridge), watch water, soil, plants and pollinators react season by season, hear music that remembers your landmarks, and replay any session exactly from a small file. The Q1 target is a three-day session in one valley.

**What must be true:** plants, seasons and Chronicle lines live in data files rather than code, old saves and replays keep working, and the game stays smooth on an ordinary laptop with four players.

### Q3 (June – August 2027): v0.3 Creator Commons

**At the end of the quarter you can:** as an artist, writer, musician or programmer with no engine experience, make a small pack (new plants, a landmark, a folk tale, a music layer or a map), preview it live, check it with one command and play a session that mixes packs from four different people, each credited in the game. Today adding content means editing the project itself.

**What must be true:** the base game loads through the same pack format the community uses, the pack checker explains every problem in plain words, and no asset enters without a licence and a credit.

### Q4 (September – November 2027): v1.0 The Living Atlas

**At the end of the quarter you can:** export a finished village as one file, publish it to a curated Living Atlas, walk through another group's village without being able to change it, take one of their seeds, stories or seasonal challenges home to your own village, and, if you want, play over the internet through a free, self-hostable community relay with an invite code. Today a village cannot leave the computer it was made on.

**What must be true:** the village file format is stable and replays stay compatible, visiting provably cannot change the original, the Atlas has clear rules for credit and moderation, and any hosted relay needs explicit owner approval before it costs anything.

---

## In 3 years (2029): a commons of villages

Commonwild becomes the place where small groups make calm, shared worlds and keep them. Hundreds of community packs (valleys, plants, songs, folk tales, festivals) and thousands of finished villages live in the Living Atlas, each one credited to the people who made it. The game is translated into at least ten languages and fully playable with a keyboard, a gamepad, captions and large text. Clubs, families, libraries and classrooms run their own free community realms on a cheap computer, so a group in one country can visit a village built by a class in another, borrow its rain-garden challenge and play it in their own language. Making a pack is a weekend hobby that needs no programming.

## In 5 years (2031): an open standard for cooperative worlds

The parts that make Commonwild work (a village simulation that replays exactly, a pack format any creator can use, and a village file that anyone can open) become a small open standard that other cooperative games, teachers and community projects reuse. Villages outlive every server: a village made in 2027 still opens and replays in 2031. Teachers use Commonwild to show how water, soil and shared work shape a place; artists and musicians use it to publish living, playable work under open licences. Commonwild is proof that a multiplayer world can be cooperative, owned by its players and maintained by a community instead of a company.

---

## Preserved roadmap task registry (`CW-GAME-001` – `CW-GAME-006`)

Original task identities, dependency order, and acceptance criteria are preserved below so historical plans and Tanduna quests map 1:1.

### Phase 1: First Bell (Q1)

#### CW-GAME-001 — Deterministic Mosslight Hollow simulation greybox

**Status:** Planned; built by quests CW-Q02, Q03, Q06, Q07, Q13, Q14, Q16–Q20, Q47 and Q50 (starters and waves 1–2). The Godot scaffold it needed is merged.  
**Dependencies:** Repository setup and T3 Godot 4.7.2 scaffold.  
**Goal:** Deterministic Mosslight Hollow simulation greybox.

**Acceptance criteria**
- [ ] A fixed seed plus the same command sequence produces the same settlement snapshot.
- [ ] Every primary action changes state or returns a visible reason.
- [ ] Save and resume preserve day, placements, flows, and Chronicle inputs.

#### CW-GAME-002 — Host-led 2–4 player First Bell vertical slice

**Status:** Planned; built by quests CW-Q04, Q05, Q08, Q09, Q12, Q15, Q21–Q46, Q48, Q49 and Q51–Q58 (starters and waves 1–6).  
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
