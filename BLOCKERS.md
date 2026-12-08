# Commonwild Blockers

Decisions or actions that only the project owner can take. Newest entries first; remove an entry once resolved.

## 2026-12-08 — Project images not yet on the Tanduna page

Task/PR: quarter-plan PR (`docs/depth-roadmap`)
Blocked on: `tanduna.projects.add_image` accepts only inline base64, which an agent cannot pass intact for images of this size. Tanduna is adding an `imageUrl` input that reads from the connected repository.
Options: upload from `docs/assets/tanduna/` (listed in `images.json`, cover first) once `imageUrl` is live / a maintainer uploads them from the web page meanwhile.
Recommendation: wait for `imageUrl`; the files, alt text and captions are ready in `docs/assets/tanduna/`.
