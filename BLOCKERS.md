# Commonwild Blockers

Decisions or actions that only the project owner can take. Newest entries first; remove an entry once resolved.

## 2026-12-08 — Project images not yet on the Tanduna page

Task/PR: quarter-plan PR (`docs/depth-roadmap`)
Blocked on: `tanduna.projects.add_image` with inline base64 cannot carry images of this size intact, and its new `imageUrl` input returned "Could not download imageUrl…" for the files in `docs/assets/tanduna/` on the connected repository.
Options: Tanduna fixes `imageUrl` downloads from the repository / a maintainer uploads the images from the web page meanwhile.
Recommendation: a maintainer uploads them from the web page; the files, alt text and captions are ready in `docs/assets/tanduna/` (listed in `images.json`, cover first).
