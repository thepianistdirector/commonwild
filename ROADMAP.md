> Historical initial outline. The expanded 12-wave, 48-task plan is being reviewed on [Tanduna](https://tanduna.com/projects/commonwild/roadmap). These original task identities are retained for history; they are not a claim of approved or completed work.

# Commonwild roadmap

This is a proposed plan for a project starting from zero. Every item below is unimplemented. The order expresses dependencies, not dates or delivery promises. No token or developer-time estimates are configured.

## Before implementation

- Confirm the first implementation approach and repository structure in a GitHub issue.
- Convert the selected task into a bounded issue with affected paths, validation commands, and review evidence.
- Preserve the dependency order unless a maintainer records a reason to change it.
- Keep task state honest: documentation alone does not complete an implementation task.

## Wave 1: First Bell

**Outcome:** Build and validate the smallest closed 2–4 player loop in Mosslight Hollow.

### CW-GAME-001 — Deterministic Mosslight Hollow simulation greybox

**Status:** Planned; implementation has not started.  
**Dependencies:** No preceding task in this draft plan; repository setup and maintainer scoping still come first.  
**Goal:** Deterministic Mosslight Hollow simulation greybox.

**Acceptance criteria**

- [ ] A fixed seed plus the same command sequence produces the same settlement snapshot.
- [ ] Every primary action changes state or returns a visible reason.
- [ ] Save and resume preserve day, placements, flows, and Chronicle inputs.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.

### CW-GAME-002 — Host-led 2–4 player First Bell vertical slice

**Status:** Planned; implementation has not started.  
**Dependencies:** CW-GAME-001  
**Goal:** Host-led 2–4 player First Bell vertical slice.

**Acceptance criteria**

- [ ] Two, three, and four players join and act in parallel.
- [ ] The group rings three bells, reads resulting changes, and recovers from one weak outcome.
- [ ] The group names a landmark, saves, and reaches a clean ending without combat or grind.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.

## Wave 2: Creator Commons

**Outcome:** Convert the slice into documented contribution seams for code, art, writing, music, and world packs.

### CW-GAME-003 — Versioned contribution-pack format and reference packs

**Status:** Planned; implementation has not started.  
**Dependencies:** CW-GAME-001, CW-GAME-002  
**Goal:** Versioned contribution-pack format and reference packs.

**Acceptance criteria**

- [ ] Packs declare stable IDs, dependencies, attribution, license, supported version, and validation fixture.
- [ ] Missing or incompatible content returns a specific author-facing message.
- [ ] The original vertical slice loads from packs.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.

### CW-GAME-004 — Creator workflow with four cross-discipline reference contributions

**Status:** Planned; implementation has not started.  
**Dependencies:** CW-GAME-003, CW-GAME-002  
**Goal:** Creator workflow with four cross-discipline reference contributions.

**Acceptance criteria**

- [ ] An artist, writer, musician, and programmer can each make, preview, validate, and package one small addition from documentation.
- [ ] The combined pack completes a First Bell session.
- [ ] Attribution remains visible.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.

## Wave 3: Living Atlas

**Outcome:** Package, share, and visit finite community settlements and exchange curated portable contributions.

### CW-GAME-005 — Finite settlement package and visit-safe presentation

**Status:** Planned; implementation has not started.  
**Dependencies:** CW-GAME-003, CW-GAME-004  
**Goal:** Finite settlement package and visit-safe presentation.

**Acceptance criteria**

- [ ] Export and import preserve visible settlement state and Chronicle.
- [ ] Unavailable optional packs are reported clearly.
- [ ] A visitor can tour without mutating the original package.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.

### CW-GAME-006 — Curated Living Atlas prototype

**Status:** Planned; implementation has not started.  
**Dependencies:** CW-GAME-005  
**Goal:** Curated Living Atlas prototype.

**Acceptance criteria**

- [ ] One group publishes to a prototype catalog and another inspects provenance and required packs.
- [ ] The second group visits and selects one seed, memory prompt, or seasonal challenge to use locally.
- [ ] The exchange does not merge world ownership or create a global economy.

Before work starts, a maintainer must turn this plan into a scoped GitHub issue with the chosen implementation approach, affected paths, and validation commands. Estimates are not configured.


## Completion evidence

A task can be marked complete only after its acceptance criteria are demonstrated in the repository, the relevant checks pass, and a human maintainer accepts the pull request. A generated patch, agent report, or local claim is not completion evidence by itself.
