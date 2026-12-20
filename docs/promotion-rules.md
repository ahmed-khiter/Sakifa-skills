# Source of Truth & Artifact Promotion Rules

**Last Reviewed:** 2026-12-20  
**Owner:** Platform Engineering & Service Owners

---

## Core Principle

- **`.saqifa-work/<service-slug>/`** is an **untracked, ephemeral working directory** used to chain stages, track state (`service-manifest.yaml`), and record per-run telemetry (`run-metrics.yaml`). It MUST NEVER be committed to the repository.
- **Tracked repository documentation** (`docs/services/<ServiceName>/` and `src/Services/<ServiceName>/...`) is the **single source of truth** for the team, reviewers, and future AI sessions.
- Therefore, selected artifacts MUST be **promoted** (copied, reviewed, and committed) to their canonical tracked paths at explicit gates, approved by named owners, and tracked in `service-manifest.yaml -> promotions[]`.

---

## Mandatory Promotion Table

| Source Artifact (`.saqifa-work/<slug>/`) | Canonical Tracked Destination | Promotion Gate | Required Approver(s) | Mandatory? |
|---|---|---|---|---|
| `02-phase-0-decision-log.md` | `docs/services/<ServiceName>/phase-0-decision-log.md` | Phase 0 Lock (end of `grill-srs`, before `design-db`) | Product Owner + GIS Owner (if GIS) + Security Owner | **Yes** |
| `04-workflow-design.md` (BPMN XML block) | `src/Services/<ServiceName>/<ServiceName>.API/WorkFlow/<process_key>.bpmn` | Workflow / Phase 3 Implementation | Service Owner + Platform Owner (before DEV/Prod deploy) | **Yes** (if `capabilities.workflow == true`) |
| `08-implementation-plan.md` | `docs/services/<ServiceName>/implementation-prompt-plan.md` | Plan Gate (end of `plan-implementation`, before `implement-phase`) | Service Owner / Lead Developer | **Yes** |
| `10-developer-handoff-and-runbook.md` (Part A) | `docs/services/<ServiceName>/AGENTS.md` | Handoff Gate (end of `handoff-and-guides`, before `prepare-pr`) | Service Owner + Secondary Owner | **Yes** |
| `11-user-guide-ar.md` | `docs/services/<ServiceName>/user-guide-ar.md` | Handoff Gate (end of `handoff-and-guides`, before `prepare-pr`) | Product Owner / Operations Lead | **Yes** |

---

## Ephemeral Artifacts (NEVER Promoted to Git)

Keep these strictly inside untracked `.saqifa-work/<service-slug>/`:
- `service-manifest.yaml` (ephemeral session state)
- `run-metrics.yaml` (ephemeral telemetry)
- `01-service-intake.md`
- `02-ba-clarification-brief.md` (external email/Teams brief; locked answers live in `phase-0-decision-log.md`)
- `03-database-design.md`, `05-iam-design.md`, `06-gis-design.md`, `07-ui-design.md` (working blueprints; enduring invariants are distilled into `AGENTS.md`)
- `09-verification-report.md` (live DEV trace; never commit operational logs)
- `12-pr-audit-and-description.md` (paste into PR body; do not commit)

---

## Enforcement Points

1. **`/saqifa-skills:start-service`**: Initializes `service-manifest.yaml -> promotions[]` with `status: "PENDING"` for every mandatory destination based on detected capabilities.
2. **`/saqifa-skills:grill-srs`**: Upon Phase 0 lock, promotes `02-phase-0-decision-log.md` to `docs/services/<ServiceName>/phase-0-decision-log.md` (with explicit approver names) and marks the promotion `PROMOTED` with GMT+3 timestamp.
3. **`/saqifa-skills:handoff-and-guides`**: Promotes Part A of `10-developer-handoff-and-runbook.md` to `docs/services/<ServiceName>/AGENTS.md` and `11-user-guide-ar.md` to `docs/services/<ServiceName>/user-guide-ar.md`, updating `service-manifest.yaml -> promotions[]`.
4. **`/saqifa-skills:prepare-pr` & `audit-pr.ps1 -WorkDir <dir>`**: Deterministically blocks the PR (`BLOCKING`, exit code `1`) if any mandatory promotion is still `PENDING`, if a `PROMOTED` target file does not exist on disk in the repository, or if `.saqifa-work/` files appear in `git status`.
