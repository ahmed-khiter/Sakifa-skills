# Failure, Resume & Checked-vs-Assumed Rules

- **Last Reviewed:** 2026-12-19
- **Owner:** Platform Engineering / Skills Maintainers
- **Update Trigger:** Any change to stage-gate logic, `service-manifest.yaml`, `run-metrics.yaml`, or MCP error-handling semantics (`scripts/sync-skill-refs.ps1` MUST be re-run after every edit).

Every skill in `saqifa-skills` MUST obey these deterministic rules when an MCP fails mid-stage, an artifact is incomplete, or a stage is re-run.

---

## 1. MCP Failure Mid-Stage

If an MCP call times out, loses auth, returns `UPSTREAM_ERROR`, or fails mid-stage:
1. **Never fabricate or silently assume** the missing live state.
2. Immediately record the failing system in `service-manifest.yaml -> mcpPreflight.<sys>.status` (`ERROR` or `NOT_CHECKED`) with the GMT+3 timestamp.
3. Set the current stage in `service-manifest.yaml -> stages.<stage>.status` to **`PARTIAL`** (if usable partial output was saved) or **`BLOCKED`** (if the stage cannot safely proceed without that live check).
4. Record every affected item explicitly as **`NOT CHECKED`** (or **`ASSUMED`** if a temporary design placeholder is agreed with the developer) in the artifact's `## Checked vs Assumed` table.
5. Never execute a write tool (`execute`) when a prior read/preview failed or returned partial state.

---

## 2. Incomplete Artifact Detection

Before building on any previous stage's output:
1. Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage <current-stage>`.
2. If an artifact is missing, truncated, or missing mandatory sections (GMT+3 timestamp, required Mermaid diagram, `## Checked vs Assumed`, or `LOCKED` Phase 0), **STOP** and resume the incomplete stage rather than patching around missing decisions downstream.

---

## 3. Idempotent Stage Re-Run & Resume Rules

When a developer re-runs ANY stage (e.g., after receiving BA/GIS answers, fixing an MCP connection, or addressing PR review feedback):
1. **Load existing state first:** Read `.saqifa-work/<service-slug>/service-manifest.yaml`, `.saqifa-work/<service-slug>/run-metrics.yaml`, and the existing stage artifact.
2. **Resume — never wipe or duplicate:**
   - **Open Questions (`Q-001`, ...):** Update existing question entries in place by `id` (`status: "RESOLVED"`, fill `answer`). Assign the next sequential `Q-xxx` ONLY for genuinely new questions. NEVER create duplicate `Q-xxx` rows!
   - **Locked Decisions (`D-001`, ...):** Preserve existing `D-xxx` entries intact. If a stakeholder overrides a previously locked decision, add a new superseding `D-xxx` citing the superseded ID and rationale — NEVER silently mutate or duplicate IDs!
   - **Stage counters:** Increment `stages.<stage>.reRunCount` in `service-manifest.yaml` AND `reRunCount` (plus duration/gateFailures) in `run-metrics.yaml`.
3. **Re-validate after update:** Run `scripts/validate-manifest.ps1` (and `scripts/validate-metrics.ps1`) after every stage update.

---

## 4. Mandatory `## Checked vs Assumed` Table in Every Artifact

EVERY stage artifact (`01` through `11` and `enhance-*.md`) MUST end with a `## Checked vs Assumed` section:

```markdown
## Checked vs Assumed

| Item | Source | Status | Evidence / Notes |
|---|---|---|---|
| Deployed Camunda process key | Camunda MCP (`camunda_list_process_definitions`) | VERIFIED | Confirmed no collision on DEV (2026-12-19 10:15 GMT+3) |
| Parcel lock layer fields | ArcGIS MCP | NOT CHECKED | ArcGIS MCP offline — verify `CURRENTREQUEST_ID` before Phase 4 |
| Peak daily request volume | Developer estimate | ASSUMED | Assumed < 500/day; confirm with BA before production sizing |
```

Update `stages.<stage>.verifiedCount` and `stages.<stage>.assumedCount` in `service-manifest.yaml` to match the table counts!
