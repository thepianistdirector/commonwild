# Commonwild Blockers

Decisions or actions that only the project owner can take. Newest entries first; remove an entry once resolved.

## 2026-12-08 — Publish project and quests to tanduna.com via Tanduna MCP

Task/PR: Tracking issue #1 (`https://github.com/thepianistdirector/commonwild/issues/1`)
Branch: `main`
Blocked on: The `tanduna` MCP tools are now provisioned, but every call (`projects.search`, `projects.get` for `commonwild`) fails at 14:18Z with Cloudflare error 1102 ("Worker exceeded resource limits", marked not retryable, owner action required).
Options: Tanduna's maintainers fix the Worker, then sync the roadmap story and `tanduna/quests.json` to the project page / Keep quests live in `tanduna/quests.json` and the GitHub issues labeled `quest` in the meantime.
Recommendation: Contributors use the GitHub `quest` issues now; `tanduna/quests.json` is ready to load onto the Tanduna page as soon as the MCP calls succeed.
Evidence: `tanduna_projects_search` and `tanduna_projects_get` on 2026-12-08 14:18Z both returned HTTP 503 / Cloudflare 1102.
