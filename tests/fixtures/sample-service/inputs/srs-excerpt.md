# Business Analysis & SRS Excerpt — PermitRenewal (تجديد رخصة إنشائية)

- **Work Item**: `AB#4821`
- **Service Name**: `PermitRenewal` (`تجديد رخصة إنشائية`)
- **Prepared By**: Business Analysis Team
- **Date**: 2026-12-19 09:00 GMT+3

## 1. User Story

As a **Citizen** or **Licensed Engineering Office**, I want to submit an online request to renew an existing construction permit before its expiry date, so that the municipality can review spatial compliance, collect any applicable renewal fee, and issue an official signed renewal certificate PDF.

## 2. Functional Flow (BA Summary)

1. **Request Submission**: The applicant (Citizen or Engineering Office) selects an existing permit and associated land parcel on the map, uploads supporting attachments, and submits the renewal request.
2. **Initial Technical & Compliance Review**:
   - After submission, the request should undergo **parallel review** by the Technical Reviewer and the Municipal Compliance Specialist simultaneously before moving to management approval.
   - Reviewers can **Approve**, **Return to Applicant** for missing documents, or **Reject** with an Arabic reason.
3. **Department Manager Decision**:
   - The Department Manager reviews the technical recommendation and chooses **Approve** or **Reject**.
4. **Optional Fee Payment**:
   - If renewal falls inside the fee-bearing extension window, the system issues an invoice through the Payment integration and waits for settlement before finalizing. If the renewal is fee-exempt (e.g., first grace-period extension), the workflow skips payment directly to certificate issuance.
5. **Certificate Issuance**:
   - During review, employees can preview a watermarked draft (`مسودة`) PDF.
   - Upon final approval (and payment when required), the system generates and archives the final signed PDF certificate with QR code, barcode, and official approval date.

## 3. Data & GIS Requirements (Draft)

- Store the applicant details, original permit number, parcel reference, renewal duration (months), and fee status.
- When saving the parcel location, **update district code** from the GIS `Parcels` layer (`DISTRICTCODE`) so reporting dashboards can filter requests by district.
- Lock the parcel during active renewal processing so no conflicting renewal request is opened on the same parcel.

## 4. Access & Business Rules (Draft)

- Citizen Portal (`CitizenSPA`) and Engineering Office users can submit and resubmit returned requests.
- Employee Portal (`ClientApp`) roles: `Technical Reviewer`, `Department Manager`, `Permit Renewal Admin`.
- Unclear whether Engineering Office resubmissions must obey the holiday/working-hours check or bypass it when responding to a return task, and whether `Department Manager` may edit submitted parcel attributes during approval.
