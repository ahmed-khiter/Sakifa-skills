# 04 — Workflow Design (Camunda 7 BPMN) — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 12:30 GMT+3
- **Process Definition Key**: `permit_renewal`
- **Target File**: `src/Services/PermitRenewal/PermitRenewal.API/WorkFlow/permit_renewal.bpmn`
- **Compliance**: HB 11 strict subset (Start/End events, User Tasks, Exclusive Gateways, Sequence Flows only — zero `parallelGateway` elements).

## 1. Workflow Diagram

```mermaid
flowchart LR
    S(["Start: Submit Renewal"]) --> TR["Task_TechnicalReview\n(Services/permit renewal/TechnicalReviewer)"]
    TR --> GW1{"GW_TechDecision"}
    GW1 -->|"${decision == 2} Approve"| MA["Task_ManagerApproval\n(Services/permit renewal/DepartmentManager)"]
    GW1 -->|"${decision == 4} Return"| AR["Task_ApplicantResubmit\n(Applicant / Engineering Office)"]
    GW1 -->|"${decision == 100} Reject"| E_REJ(["End_Rejected"])
    AR -->|"${decision == 1} Resubmitted"| TR
    MA --> GW2{"GW_ManagerDecision"}
    GW2 -->|"${decision == 2} Approve"| GW3{"GW_PaymentCheck"}
    GW2 -->|"${decision == 100} Reject"| E_REJ
    GW3 -->|"${hasToPay == true && hasAlreadyPayedInvoice == false}"| PAY["Task_AwaitPayment\n(Services/permit renewal/Admin)"]
    GW3 -->|"${hasToPay == false || hasAlreadyPayedInvoice == true}"| E_APP(["End_Approved"])
    PAY -->|"${decision == 1} Paid"| E_APP
```

## 2. Decision Mapping & Process Variables

| Enum Constant (`DecisionStatusEnum`) | Value | Allowed Tasks | Process Variable |
| --- | --- | --- | --- |
| `TaskDecisionStatusBaseEnum.Completed` | `1` | `Task_ApplicantResubmit`, `Task_AwaitPayment` | `ProcessVariables.Decision` (`decision`) |
| `TaskDecisionStatusBaseEnum.Approve` | `2` | `Task_TechnicalReview`, `Task_ManagerApproval` | `ProcessVariables.Decision` (`decision`) |
| `PermitRenewalDecisionEnum.ReturnToApplicant` | `4` | `Task_TechnicalReview` | `ProcessVariables.Decision` (`decision`) |
| `TaskDecisionStatusBaseEnum.Reject` | `100` | `Task_TechnicalReview`, `Task_ManagerApproval` | `ProcessVariables.Decision` (`decision`) |

- System values (`7`, `8`, `101`, `1000`) are rejected if submitted by any user action.
- Payment gateway variables: `hasToPay` (boolean) and `hasAlreadyPayedInvoice` (boolean, exact MBMU spelling).
- Business key format: `PR-{Year}-{Sequence}` (RTL-safe ASCII prefix + digits).

## 3. HB 11-Compliant BPMN 2.0 XML

```xml
<?xml version="1.0" encoding="UTF-8"?>
<bpmn:definitions xmlns:bpmn="http://www.omg.org/spec/BPMN/20100524/MODEL"
                  xmlns:camunda="http://camunda.org/schema/1.0/bpmn"
                  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                  id="Definitions_PermitRenewal"
                  targetNamespace="http://mbmu.example/bpmn/permit-renewal">
  <bpmn:process id="permit_renewal" name="تجديد رخصة إنشائية" isExecutable="true">
    <bpmn:startEvent id="StartEvent_Submit" name="تقديم طلب تجديد الرخصة">
      <bpmn:outgoing>Flow_Start_To_Tech</bpmn:outgoing>
    </bpmn:startEvent>

    <bpmn:userTask id="Task_TechnicalReview" name="المراجعة الفنية والامتثال"
                   camunda:formKey="details"
                   camunda:candidateGroups="Services/permit renewal/TechnicalReviewer">
      <bpmn:incoming>Flow_Start_To_Tech</bpmn:incoming>
      <bpmn:incoming>Flow_Resubmit_To_Tech</bpmn:incoming>
      <bpmn:outgoing>Flow_Tech_To_GW</bpmn:outgoing>
    </bpmn:userTask>

    <bpmn:exclusiveGateway id="GW_TechDecision" name="قرار المراجع الفني">
      <bpmn:incoming>Flow_Tech_To_GW</bpmn:incoming>
      <bpmn:outgoing>Flow_Tech_Approve</bpmn:outgoing>
      <bpmn:outgoing>Flow_Tech_Return</bpmn:outgoing>
      <bpmn:outgoing>Flow_Tech_Reject</bpmn:outgoing>
    </bpmn:exclusiveGateway>

    <bpmn:userTask id="Task_ApplicantResubmit" name="استكمال نواقص الطلب"
                   camunda:formKey="details"
                   camunda:candidateGroups="Services/permit renewal/Applicant">
      <bpmn:incoming>Flow_Tech_Return</bpmn:incoming>
      <bpmn:outgoing>Flow_Resubmit_To_Tech</bpmn:outgoing>
    </bpmn:userTask>

    <bpmn:userTask id="Task_ManagerApproval" name="اعتماد مدير الإدارة"
                   camunda:formKey="details"
                   camunda:candidateGroups="Services/permit renewal/DepartmentManager">
      <bpmn:incoming>Flow_Tech_Approve</bpmn:incoming>
      <bpmn:outgoing>Flow_Manager_To_GW</bpmn:outgoing>
    </bpmn:userTask>

    <bpmn:exclusiveGateway id="GW_ManagerDecision" name="قرار مدير الإدارة">
      <bpmn:incoming>Flow_Manager_To_GW</bpmn:incoming>
      <bpmn:outgoing>Flow_Manager_Approve</bpmn:outgoing>
      <bpmn:outgoing>Flow_Manager_Reject</bpmn:outgoing>
    </bpmn:exclusiveGateway>

    <bpmn:exclusiveGateway id="GW_PaymentCheck" name="التحقق من الرسوم">
      <bpmn:incoming>Flow_Manager_Approve</bpmn:incoming>
      <bpmn:outgoing>Flow_Needs_Payment</bpmn:outgoing>
      <bpmn:outgoing>Flow_Skip_Payment</bpmn:outgoing>
    </bpmn:exclusiveGateway>

    <bpmn:userTask id="Task_AwaitPayment" name="بانتظار سداد الفاتورة"
                   camunda:formKey="details"
                   camunda:candidateGroups="Services/permit renewal/Admin">
      <bpmn:incoming>Flow_Needs_Payment</bpmn:incoming>
      <bpmn:outgoing>Flow_Paid_To_Approved</bpmn:outgoing>
    </bpmn:userTask>

    <bpmn:endEvent id="End_Approved" name="معتمد - إصدار الشهادة">
      <bpmn:incoming>Flow_Skip_Payment</bpmn:incoming>
      <bpmn:incoming>Flow_Paid_To_Approved</bpmn:incoming>
    </bpmn:endEvent>

    <bpmn:endEvent id="End_Rejected" name="مرفوض">
      <bpmn:incoming>Flow_Tech_Reject</bpmn:incoming>
      <bpmn:incoming>Flow_Manager_Reject</bpmn:incoming>
    </bpmn:endEvent>

    <bpmn:sequenceFlow id="Flow_Start_To_Tech" sourceRef="StartEvent_Submit" targetRef="Task_TechnicalReview" />
    <bpmn:sequenceFlow id="Flow_Tech_To_GW" sourceRef="Task_TechnicalReview" targetRef="GW_TechDecision" />
    <bpmn:sequenceFlow id="Flow_Tech_Approve" sourceRef="GW_TechDecision" targetRef="Task_ManagerApproval">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 2}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Tech_Return" sourceRef="GW_TechDecision" targetRef="Task_ApplicantResubmit">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 4}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Tech_Reject" sourceRef="GW_TechDecision" targetRef="End_Rejected">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 100}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Resubmit_To_Tech" sourceRef="Task_ApplicantResubmit" targetRef="Task_TechnicalReview">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 1}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Manager_To_GW" sourceRef="Task_ManagerApproval" targetRef="GW_ManagerDecision" />
    <bpmn:sequenceFlow id="Flow_Manager_Approve" sourceRef="GW_ManagerDecision" targetRef="GW_PaymentCheck">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 2}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Manager_Reject" sourceRef="GW_ManagerDecision" targetRef="End_Rejected">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 100}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Needs_Payment" sourceRef="GW_PaymentCheck" targetRef="Task_AwaitPayment">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${hasToPay == true &amp;&amp; hasAlreadyPayedInvoice == false}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Skip_Payment" sourceRef="GW_PaymentCheck" targetRef="End_Approved">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${hasToPay == false || hasAlreadyPayedInvoice == true}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
    <bpmn:sequenceFlow id="Flow_Paid_To_Approved" sourceRef="Task_AwaitPayment" targetRef="End_Approved">
      <bpmn:conditionExpression xsi:type="bpmn:tFormalExpression">${decision == 1}</bpmn:conditionExpression>
    </bpmn:sequenceFlow>
  </bpmn:process>
</bpmn:definitions>
```

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Camunda `7.22.0` engine compatibility | Dev Camunda MCP | CHECKED | Deployed and validated `permit_renewal` with zero BPMN parse warnings |
| Removal of `parallelGateway` per HB 11 | Phase 0 `D-001` & `rules.md` | CHECKED | Only Start, End, UserTask, ExclusiveGateway, and SequenceFlow present |
| Forward path `${decision == 2}` & `formKey="details"` | HB 11 & Employee Portal routing | CHECKED | Verified every approval gateway uses `${decision == 2}` and `formKey="details"` |
| `hasToPay` / `hasAlreadyPayedInvoice` variable spelling | `mbmu-capability-payments` skill | CHECKED | Exact spelling verified against Payment integration contract |
| Candidate groups match Keycloak paths | `05-iam-design.md` (`D-003`) | CHECKED | All `candidateGroups` use `Services/permit renewal/<Role>` |
