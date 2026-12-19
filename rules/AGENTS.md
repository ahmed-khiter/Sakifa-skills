# Saqifa Delivery Guardrails (`saqifa-skills` Plugin Rules)

These safety and engineering rules stay active whenever the `saqifa-skills` plugin is enabled:

1. **DEV-Only Guarded Writes:** Never execute any Camunda or Keycloak write tool against Staging or Production, regardless of `MCP_MODE`. Every DEV write MUST follow `preview` -> explicit developer confirmation -> `execute`. SQL Server, ArcGIS, and Elasticsearch MCPs are strictly read-only.
2. **Zero Secret / PII / IP Leaks:** Never write passwords, API keys, tokens, connection strings, real internal IP addresses, or unmasked employee/citizen personal data (emails, mobile numbers, national IDs) into code, configs, `.saqifa-work/` artifacts, or PR descriptions. Never log base64 payloads (log `[base64, size: N chars]`).
3. **No `ex.Message` Leaks:** Catch exceptions at the Service method boundary, log internally with `{nameof(Method)}` and `businessKey`, and return user-friendly **Arabic** messages. Never use `SetErrorDetails`, `LoadErrorDetails`, or `Generate_ErrorResponse(..., ex, ...)`.
4. **Human-Approval Gates (HB 19 Rule 7):** Never edit `ocelot.json`, `SharedConfig/*`, `MDMBU.Tests.sln`, deployed BPMN definitions, package versions, or shared public APIs without explicit human approval. Never run EF migrations against non-local databases or call `Database.Migrate()` at startup.
5. **Non-Negotiable Platform Contracts:**
   - **Architecture:** Strictly `Controller -> Service -> Repository`; return `CustomApiResponse<T>` (`CustomAPIResponseGenaric<T>` in Angular — never rename).
   - **Transactions:** Commit DB state (`CreateExecutionStrategy()` + `ReadCommitted`) **before** remote calls (Camunda, GIS, SMS, Payment) or Hangfire enqueueing; put `[AutomaticRetry(Attempts = 0)]` on the **interface** method.
   - **Camunda 7 (HB 11):** Allowed elements only; `${decision == 2}` forward path; validate against `DecisionStatusEnum`; never accept system values (`7`, `8`, `101`, `1000`) from user input.
   - **GIS / ArcGIS:** Use `GISServerConfig`/`GISServicesConfig` and `Core.GIS`; always `returnTrueCurves: false`; explicit `outFields`; default WKID `9357`; always `DISTRICT_ID` (never `DISTRICTCODE`); log full payload/response uncut on GIS REST failures (D239).
   - **UI:** Arabic-only RTL templates (no i18n engine).
