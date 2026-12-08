# Commonwild Blockers

Decisions or actions that only the project owner can take. Newest entries first; remove an entry once resolved.

## 2026-12-08 — Quarter plan not yet published: quest text fixes wait for Tanduna's edit feature

Task/PR: quarter plan (Tanduna proposal `prp_6fe1db5fa0e78289dc5024e7b85affee`, review CHANGES_REQUESTED)
Blocked on: Tanduna's review asked for dependency and scope fixes in a few quest texts. The owner asked us not to create more copies of quests, and Tanduna is adding a direct edit of quest text. The fixes to apply when it ships:
- CW-Q18 depends on CW-Q06 (it extends `sim/ecology_water.gd`).
- CW-Q46 depends on CW-Q40, may edit `localization/strings.csv`, and new UI text uses translation keys.
- CW-Q54 may edit the lobby (`scenes/ui/lobby.tscn`, `presentation/lobby.gd`) so discovered games can be joined (already in `tanduna/quests.json`).
- CW-Q57 depends on CW-Q55; CW-Q42 depends on CW-Q55; CW-Q23 depends on CW-Q16 and CW-Q17; CW-Q40 depends on CW-Q38 and CW-Q54.
- The proposal text says dependencies point to earlier quests in earlier waves or earlier in the same wave.
Options: apply the edits and resubmit once text edit ships / recreate the affected quests now (more copies).
Recommendation: wait for the edit feature, then resubmit the same plan for its last allowed review.

## 2026-12-08 — Project images not yet on the Tanduna page

Task/PR: quarter-plan PR (`docs/depth-roadmap`)
Blocked on: `tanduna.projects.add_image` accepts only inline base64, which an agent cannot pass intact for images of this size. Tanduna is adding an `imageUrl` input that reads from the connected repository.
Options: upload from `docs/assets/tanduna/` (listed in `images.json`, cover first) once `imageUrl` is live / a maintainer uploads them from the web page meanwhile.
Recommendation: wait for `imageUrl`; the files, alt text and captions are ready in `docs/assets/tanduna/`.
