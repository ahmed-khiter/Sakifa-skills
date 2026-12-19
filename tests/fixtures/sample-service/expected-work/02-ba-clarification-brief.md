# 02 — BA, GIS & Security Clarification Brief — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 10:15 GMT+3
- **Stage**: `grill-srs` (Pre-Lock Clarification Round)
- **Blocking Questions Opened**: `3` (`BA: 1`, `GIS: 1`, `Security: 1`)

## 1. BA Questions (Workflow & Business Rules)

### `Q-001` [BLOCKING | Owner: BA | Domain: workflow]
- **English**: The draft BPMN (`inputs/business-draft.bpmn`) uses a `bpmn:parallelGateway` to split Technical Review and Compliance Review. MBMU Handbook Section 11 (HB 11) strictly prohibits parallel gateways in Camunda BPMN. Should we replace the parallel split/join with a single `Technical Review` user task (carrying an internal compliance checklist) that loops to `Applicant Resubmit` on Return, followed by `Department Manager Approval`?
- **العربية**: يستخدم مخطط BPMN المبدئي بوابة متوازية (`parallelGateway`) لفصل المراجعة الفنية عن مراجعة الامتثال، وهذا محظور وفقاً لقواعد الدليل التطويري (HB 11). هل نوافق على استبدال البوابة المتوازية بمهمة واحدة للمراجع الفني (تتضمن قائمة تحقق للامتثال) مع حلقة إعادة للمستفيد عند الإرجاع، تليها موافقة مدير الإدارة؟
- **Proposed Default**: Single `Technical Review` user task with compliance checklist + `Applicant Resubmit` loop + exclusive gateway (`${decision == 2}` for Approve).

## 2. GIS Questions (Spatial Contract)

### `Q-002` [BLOCKING | Owner: GIS | Domain: gis]
- **English**: Both `inputs/srs-excerpt.md` and `inputs/gis-layers.md` request persisting `DISTRICTCODE` from the `Parcels` layer. Under MBMU GIS rules, `DISTRICTCODE` is not unique across administrative boundaries; the canonical unique identifier is zero-padded string `DISTRICT_ID`. Should `PermitRenewal` read and store `DISTRICT_ID` (`nvarchar(20)`) under municipality projected reference `WKID 9357` and drop `DISTRICTCODE`?
- **العربية**: تطلب وثيقة المتطلبات حفظ حقل `DISTRICTCODE` من طبقة الأراضي (`Parcels`)، إلا أن معايير نظم المعلومات الجغرافية في المنصة تعتمد `DISTRICT_ID` (نصي مسبوق بأصفار وفريد) كمعرّف وحيد للحي. هل نعتمد `DISTRICT_ID` ضمن نظام الإحداثيات `WKID 9357` ونستبعد `DISTRICTCODE` نهائياً؟
- **Proposed Default**: Persist `DISTRICT_ID` (`nvarchar(20)`) under `WKID 9357`; forbid `DISTRICTCODE` in SQL, DTOs, and queries.

## 3. Security Questions (IAM & Access Policy)

### `Q-003` [BLOCKING | Owner: Security | Domain: security]
- **English**: (a) Must Engineering Office resubmissions on returned requests still pass `HolidayCheckingService` (working hours & municipal holidays)? (b) Should `Department Manager` have read-only access to parcel attributes during approval (submitting only decision + remarks)?
- **العربية**: (أ) هل يخضع إعادة إرسال الطلب من المكتب الهندسي بعد الإرجاع لفحص أوقات العمل والإجازات الرسمية (`HolidayCheckingService`)؟ (ب) هل تقتصر صلاحية مدير الإدارة أثناء الاعتماد على الاطلاع فقط على بيانات الأرض وإدخال القرار والملاحظات دون تعديل بيانات الأرض؟
- **Proposed Default**: Enforce `HolidayCheckingService` on all Engineering Office submissions and resubmissions; restrict Department Managers to decision-only edits via `HasEditAccess`.

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| `parallelGateway` present in BA draft | `inputs/business-draft.bpmn` | CHECKED | Lines 11 & 26 contain `bpmn:parallelGateway` violating HB 11 |
| `DISTRICTCODE` requested in BA inputs | `inputs/srs-excerpt.md`, `inputs/gis-layers.md` | CHECKED | Explicit mention of `DISTRICTCODE` contradicts MBMU GIS District Contract |
| Engineering Office holiday rule & Manager edit scope ambiguous | `inputs/srs-excerpt.md` Section 4 | CHECKED | Section 4 explicitly flags both items as unclear |
| Default compliance checklist fits inside Technical Reviewer role | `inputs/srs-excerpt.md` Section 4 | ASSUMED | Requires BA confirmation under `Q-001` before Phase 0 lock |
