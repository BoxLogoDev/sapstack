---
name: sap-cloud
description: >
  This skill handles SAP S/4HANA Cloud Public Edition tasks including Clean Core principles,
  Key User Extensibility (Custom Logic, Custom Fields, Custom CDS Views, Custom Business Objects),
  3-Tier Extension Model (Tier 1 Key User, Tier 2 Side-by-Side, Tier 3 On-Stack),
  Fit-to-Standard workshops, Cloud ALM (Application Lifecycle Management),
  Feature Scope Description (FSD), release upgrade management, and transport of extensions (software collections).
  Use when user mentions Cloud PE, Public Cloud, Clean Core, Key User Extensibility, Custom Logic, Custom Fields,
  Custom CDS, Fit-to-Standard, Cloud ALM, FSD, quarterly release, release upgrade, 클라우드, 퍼블릭 클라우드, 클린 코어.
allowed-tools: Read, Grep
---

## 1. Environment Intake Checklist

When any Cloud PE issue or extension task is reported, collect before answering:

- **Cloud PE Version**: 2502 / 2508 / 2602 / 2608 (major releases come in February and August; YYMM)
- **Landscape and Tenant**: 3-system landscape (Development with customizing and development tenants / Test / Production), or an older 2-system landscape
- **Extension Tier**: Tier 1 (Key User Extensibility) / Tier 2 (Side-by-Side BTP) / Tier 3 (On-Stack ABAP Cloud)
- **Deployment Model**: Cloud PE (never suggest on-premise SE38/SE80/SMOD/CMOD — they are not available)
- **Industry Sector**: Manufacturing / Finance / Retail / Public Sector / Other
- **Change Control**: Are you in Fit-to-Standard phase or Operations phase?

---

## 2. Clean Core Principles (Non-Negotiable)

SAP S/4HANA Cloud PE enforces **Clean Core** — no modifications to SAP standard code or tables.

| Activity | On-Premise (ECC/S/4HANA OP) | Cloud PE |
|----------|------------------------------|----------|
| Modification of SAP objects | △ Possible, not recommended | ✗ Not possible |
| Classic exits (SMOD/CMOD) | ✓ | ✗ Not available |
| Workflow | ✓ Classic (SWDD) and flexible workflow | △ Flexible workflow apps, no classic workflow builder |
| Configuration | ✓ Full IMG (SPRO) | △ SAP Central Business Configuration (CBC) and configuration apps |
| BAdI Implementation | ✓ SE18/SE19 | △ Released cloud BAdIs only (Custom Logic app or ADT) |
| Implicit/explicit enhancements | ✓ | ✗ Not available |
| Extra fields on standard tables | ✓ Append structures | △ Custom Fields app |
| Transport Mechanism | ✓ TMS (tp/R3trans) | △ Software collections and transport apps; no customer STMS |

**Not available to customers in Cloud PE (SAP GUI development and administration):**
- SE11, SE38, SE80, SE16N
- SMOD / CMOD, SWDD
- SPRO, SM30, STMS
- SPAM / SAINT (software maintenance is done by SAP)

---

## 3. Key User Extensibility — Tier 1 (Self-Service)

### 3.1 Custom Fields (Extensibility Add-Ons)

Add business fields without coding.

**How to Create Custom Fields:**

1. Open the Fiori app **Custom Fields**
2. Select the **business context** (for example Procurement: Purchasing Document) and create the field
   - Technical names are generated with a fixed prefix, for example `YY1_ApprovalCode`
   - Data type: text, number, amount, quantity, date, checkbox, code list and others
   - Label and translations
3. **Enable the usages** the field needs: UIs and reports, forms, APIs. A field that is not enabled for a usage does not show up there
4. **Publish**
5. **UI Integration**: place the field with UI adaptation in the app if it is not visible yet
6. **Transport**: export in a software collection and import it in the next system (section 6.2)

**Limitations:**
- Only business contexts that SAP offers can be extended
- A custom field alone has no logic. Defaults, derivations and checks need Custom Logic
- After publishing, the type cannot be changed and the length cannot be reduced

**Example:** Add "승인 요청 코드" (approval code) to the PO header:
- App: Custom Fields (no T-code)
- Business context: purchasing document (header)
- Field: `YY1_ApprovalCode` plus the suffix of the business context
- Result: after publishing and UI adaptation the field is available in the PO app (no coding needed)

---

### 3.2 Custom Logic (Released BAdIs, Restricted ABAP)

For business logic beyond custom fields, implement a **released cloud BAdI** in the **Custom Logic** app. The web editor accepts a restricted ABAP language version.

**Typical entry points:**

1. **Calculations/Derivations** — fill a custom field from other data
2. **Validations** — return a message that blocks invalid data (only in BAdIs that offer a message parameter)
3. **Default Values** — pre-fill fields on creation

What a BAdI can read and change is fixed by its interface. Read its documentation in the app before you promise a result.

**Restrictions:**
- ✗ No access to unreleased SAP tables, function modules or classes
- ✗ No direct write to SAP tables, no `COMMIT WORK`
- ✓ `SELECT` from released CDS views
- ✓ Released classes and APIs; custom business objects

**Example:** Validate PO quantity vs. contract — implement the released purchasing check BAdI, read the contract through a released CDS view and return an error message.

```abap
" Sketch: parameter names depend on the BAdI interface
IF purchaseorderitem-orderquantity > contract_quantity.
  " append an error message to the message table of the BAdI
ENDIF.
```

---

### 3.3 Custom CDS Views (Read-Only Analytics)

Expose custom data models for reporting without modifying SAP tables.

**Use Case:** Create custom analytics on top of SAP data.

- Example: "Monthly spend by cost center vs. budget"
- Technology: CDS (Core Data Services)
- Consumption: analytical queries in Fiori, custom communication scenario (OData), SAP Analytics Cloud

**Steps:**

1. Open the Fiori app **Custom CDS Views** and create a view
2. Choose a released CDS view as data source and add associations
3. Add calculated fields, aggregation and filters
4. Choose the scenario: standard CDS view, analytical cube/dimension/query or external API
5. Publish. For external access create a communication scenario and arrangement

**Limitations:**
- Read-only
- Released CDS views as source, not SAP tables

---

### 3.4 Custom Business Objects (Transactional Objects)

For completely new entities (not extending existing SAP objects).

**Example:** "Internal Service Request" (separate from Purchase Order)

**Steps:**

1. Open the Fiori app **Custom Business Objects**, define nodes (header / items) and fields
2. Select what to generate: UI, service, back end
3. Add logic for determination and validation, if needed
4. Publish and assign the generated UI through a custom catalog extension

For a larger object with its own behavior, build a RAP business object on-stack (Tier 3) or an app on BTP (Tier 2).

---

## 4. 3-Tier Extension Model

This repo numbers the routes as below. SAP's older ABAP guidance uses "3-tier" for something else (tier 1 ABAP Cloud, tier 2 API wrappers, tier 3 classic ABAP). Ask which one is meant.

### Decision Tree: Which Tier for Your Use Case?

```
START
  ↓
Does your need fit Cloud PE standard?
  ├─→ YES → Use Standard Configuration (no extension needed)
  ├─→ NO → Do custom fields, a released BAdI, a CDS view or a simple custom object cover it?
  │          ├─→ YES → TIER 1 (Key User Extensibility)
  │          ├─→ NO → Own users, own lifecycle, own data or non-SAP integration?
  │                    ├─→ YES → TIER 2 (BTP side-by-side app)
  │                    └─→ NO → Close to SAP data, same transaction, released objects available?
  │                              ├─→ YES → TIER 3 (On-Stack ABAP Cloud)
  │                              └─→ NO → Redesign the process (Fit-to-Standard)
```

### Tier 1: Key User Extensibility (In-Cloud, No Coding*)

| Capability | App | Who |
|---|---|---|
| Custom Fields | Custom Fields | Key user / functional consultant |
| Validation, derivation | Custom Logic | Functional consultant with ABAP basics |
| Reporting | Custom CDS Views, Custom Analytical Queries | Key user / functional consultant |
| New simple object | Custom Business Objects | Key user / functional consultant |

*Custom Logic needs restricted ABAP.

**Delivery:** through your own transport cycle. It does not wait for an SAP release.

---

### Tier 2: Side-by-Side Extension (BTP, Managed Service)

For use cases requiring:
- External systems integration (CRM, ERP, custom legacy system)
- Non-SAP data models
- Complex workflows across systems
- Custom UIs (Web app, Mobile, IoT)

**Technology Stack:**

- **BTP** (Business Technology Platform)
- **CAP** (Cloud Application Programming model, Node.js or Java) or RAP on the BTP ABAP environment
- **Fiori / Custom HTML5** (Frontend)
- **Event Mesh** (async integration)

**Architecture:**

```
Cloud PE SAP
     ↓
  Released APIs / Events
     ↓
BTP App ← Custom Logic
     ↓
External Services (3rd-party APIs)
     ↓
Custom UI (Fiori, Mobile, Web)
```

**Example:** Integration with vendor procurement system

```
Cloud PE → Integration Suite → BTP App → Vendor System
   ↑_________________________↓
      (async: purchase order created → notify vendor)
```

**Release Cycle:** Flexible (deployed directly to BTP, not tied to the Cloud PE release)

---

### Tier 3: On-Stack ABAP Cloud (High-Control, Complex Logic)

SAP calls this **developer extensibility**. It needs the 3-system landscape with a development tenant.

For use cases requiring:
- Own RAP business objects, tables and services close to SAP data
- Logic that must run in the same transaction as the SAP object
- More than the Custom Logic editor offers

**Constraints:**
- Must use **released SAP APIs only** (check the released objects in ABAP Development Tools or api.sap.com)
- ABAP language version "ABAP for Cloud Development". `SELECT` works on released CDS views and own tables
- No change to standard tables or code
- Delivered by transport requests that are released in ADT and imported with the transport apps

**Technology:**

- **ABAP Cloud** in ABAP Development Tools (ADT)
- **RAP** (ABAP RESTful Application Programming Model)
- **CDS** (Core Data Services)

**Example:** a validation in an own RAP business object

```abap
METHOD checkQuantity.
  READ ENTITIES OF zr_request IN LOCAL MODE
    ENTITY Request FIELDS ( Quantity MaxQuantity ) WITH CORRESPONDING #( keys )
    RESULT DATA(requests).

  LOOP AT requests INTO DATA(request) WHERE Quantity > 0.
    IF request-Quantity > request-MaxQuantity.
      APPEND VALUE #( %tky = request-%tky ) TO failed-request.
    ENDIF.
  ENDLOOP.
ENDMETHOD.
```

---

## 5. Fit-to-Standard Methodology

**Goal:** Minimize custom extensions by adapting business process to SAP Cloud PE standard.

### 5.1 Fit-to-Standard Workshop

SAP Activate runs these workshops per scope item in the Explore phase. The three-step split below is an example; the number of days depends on scope.

**Participants:** Business process owner, functional consultant, IT lead, solution architect

**Phase 1: Current State**
1. Map customer's current business processes (draw swimlanes)
2. Document all deviations from SAP standard
   - Custom fields in use?
   - Custom screens?
   - Custom reports?
   - Manual workarounds?

**Phase 2: Future State — Standard SAP**
1. Walk through SAP Cloud PE standard processes (scope items and process flows in SAP Signavio Process Navigator)
2. Identify which customer requirements are **already satisfied** by SAP
3. Document remaining gaps (true business needs vs. legacy habits)

**Phase 3: Gap Analysis**
1. For each gap, decide:
   - **Fit**: Change business process to match SAP standard (no extension needed)
   - **Extend**: Custom field / custom logic (use Tier 1/2/3)
   - **Workaround**: Manual process (not ideal, but sometimes business decision)

**Example Gap Resolution:**

| Current (Legacy) | SAP Standard | Decision |
|---|---|---|
| "Approval workflow must go to 3 approvers" | Flexible workflow supports multi-level approval | **Fit** — use standard SAP workflow (no custom code) |
| "Cost center must be proposed" | Default values can be configured | **Fit** — configure default values (no custom logic) |
| "PO must be rejected if an own field is empty" | Released BAdI for the purchase order check | **Extend** — Tier 1 Custom Logic |
| "Vendors need their own portal" | Not part of the core scope | **Extend** — Tier 2 or an SAP cloud solution |

### 5.2 Delta Design (Post-Workshop)

Create document (delivered to customer). Example structure:

```
DELTA DESIGN DOCUMENT
====================

1. Processes Fitting Standard (0 extensions needed)
   - Purchasing (PO to GR to IV)
   - Accounts Payable
   - Sales Order to Invoice

2. Required Extensions (Tier 1/2/3)
   a) Custom Field: Cost Center Sub-Division (Tier 1)
   b) Custom Logic: PO check (Tier 1, released BAdI)
   c) Side-by-Side: Vendor Portal (Tier 2, BTP CAP)
   For each: effort estimate, owner, target go-live

3. Workarounds (Manual Steps)
   - Monthly reconciliation report

4. Data Migration
   - SAP S/4HANA Migration Cockpit, one-time
```

---

## 6. Cloud ALM (Application Lifecycle Management)

SAP's cloud tool for implementation and operations of cloud solutions. It guides and monitors; the change itself moves with the transport tools of the system.

### 6.1 Cloud ALM Phases

```
IMPLEMENTATION PHASE (Go-Live Preparation)
  ├─ Process, requirement and task management
  ├─ Test management (SIT, UAT, regression)
  └─ Deployment planning

OPERATIONS PHASE (Post Go-Live)
  ├─ Integration and job monitoring
  ├─ Health and user monitoring
  └─ Alerting and event handling
```

### 6.2 Transport of Extensions

| Content | How it moves |
|---|---|
| Key user items (Tier 1) | **Export Software Collection** in the source system, import in the next system with the import app for software collections, then forward to production |
| Developer objects (Tier 3) | Transport request released in ADT, then the same import app in Test and Production |
| Business configuration | SAP Central Business Configuration and customizing transport requests from the development system |
| BTP apps (Tier 2) | BTP CI/CD or SAP Cloud Transport Management |

**Process:**

1. **Developer / key user** → test in the source tenant (ABAP Unit, ATC for Tier 3)
2. **Export or release**
3. **Import into Test** → functional and regression test
4. **Forward and import into Production**

There is no one-click rollback. The way back is a new version of the collection or a new transport with the earlier state.

---

### 6.3 Release Management

SAP ships **two major releases a year (February and August)**. Between them come corrections and, in the 3-system landscape, continuous feature delivery.

| Activity | Frequency | Your Action |
|---|---|---|
| Corrections (hotfixes, patches) | Regular, by SAP | Watch the maintenance schedule |
| Major release upgrade | Twice a year | Review What's New and the Feature Scope Description |
| Extension check | Before each major release | Check for deprecated APIs and rerun tests |
| Regression testing | After the Test system upgrade | Regression suite, before Production is upgraded |

**Key:** Upgrades are **mandatory**. The Test system is upgraded before Production. Take the dates and downtimes from SAP's Upgrade & Maintenance Schedule.

---

## 7. Feature Scope Description (FSD)

For each major release, SAP publishes the **Feature Scope Description** (what is in the product) and **What's New** (what is new, changed, deprecated or deleted).

**How to Use Them:**

1. Open the product page of the release on the SAP Help Portal
2. Filter What's New by line of business and type of change
3. **Identify business impact**
   - New features we want to enable → activate the scope item or feature
   - Deprecated features we use → plan migration
   - Changed or deleted objects → test custom extensions immediately

**Example of an entry for your own impact list (invented content):**

```
Feature: Change in the PO approval workflow
Type: Changed
Available as of: <release>
Business Impact: Can retire our own approval step?
Action Required: Review current PO approval process
Extension Impact: Rerun tests of the custom logic on purchase orders
```

---

## 8. Korean Cloud PE Considerations

### 8.1 데이터 레지던시 (Data Residency)

- 데이터센터 위치는 계약 시 정해집니다. 한국 리전 제공 여부, 백업·DR 위치, 운영 인력의 해외 접근 범위는 **SAP 계약서와 SAP Trust Center에서 확인**하세요.
- 개인정보의 국외 이전(백업·원격 접근 포함)은 개인정보보호법상 요건 검토가 필요합니다. 금융회사는 전자금융감독규정의 클라우드 이용 절차도 확인하세요.

**Implication for Extensions:**
- Tier 2 BTP 앱은 별도 리전에서 돌아갑니다. BTP 서브어카운트 리전과 외부 API 전송 데이터를 따로 검토하세요.
- Tier 1/3 로직은 S/4HANA 테넌트 안에서 실행됩니다.

### 8.2 한국 비즈니스 프로세스 특성

표준 지원 여부는 한국 국가 버전의 scope item으로 확인하세요.

| Process | 확인할 점 | Extension Needed? |
|---|---|---|
| 부가세 (VAT) | 매출·매입세액 신고, 과세 10%/영세율/면세 세금코드 | 표준 구성 우선 |
| 원천세 (Withholding Tax) | 공급업체 지급분 원천세 (급여 원천세는 HR/급여 솔루션) | 표준 구성 우선 |
| 월마감 | 마감 태스크와 일정 관리 | 표준 구성 우선 |
| 자산회계 (Fixed Assets) | 정액법, 정률법 등 감가상각 키 | 표준 구성 우선 |
| 전자세금계산서 | SAP Document and Reporting Compliance의 한국 지원 범위 | scope 확인 후 결정 |
| 보조금 회계 | 정부지원금 추적 방식 | 필요 시 Custom Field |
| 관세 (Customs) | 관세사·통관 시스템 연동 | 필요 시 Tier 2 |

### 8.3 IT 거버넌스 (내부회계관리제도 대비)

- **감사증적** (Audit trail) — 변경 문서와 보안 감사 로그. 보관 기간은 상법·세법과 회사 정책에 맞춰 설정
- **이중승인** (Dual Control) — 전표 승인 워크플로우 구성
- **권한 분리** (Segregation of Duty) — Create ≠ Approve ≠ Post (business role 설계)

---

## 9. ECC vs S/4HANA vs Cloud PE Differences

### Functional Comparison

| Feature | ECC 6.0 | S/4HANA On-Prem | Private Edition (RISE) | Cloud PE |
|---|---|---|---|---|
| **Extensibility** | | | | |
| Classic custom ABAP (SE38) | ✓ | ✓ | ✓ | ✗ |
| Function Exits (SMOD) | ✓ | ✓ | ✓ | ✗ |
| Table Append | ✓ | ✓ | ✓ | ✗ (use Custom Fields) |
| RAP | ✗ | ✓ (from 1909) | ✓ | ✓ (Tier 3) |
| ABAP Cloud language version | ✗ | ✓ (from 2022) | ✓ | ✓ (Tier 3) |
| CDS views | △ (NW 7.40 SP05+) | ✓ | ✓ | ✓ (Tier 1/3) |
| **Integration** | | | | |
| RFC / BAPI from outside | ✓ | ✓ | ✓ | △ (released communication scenarios only) |
| OData / SOAP APIs | △ | ✓ | ✓ | ✓ (communication arrangements) |
| Events | ✗ | ✓ | ✓ | ✓ (BTP Event Mesh) |
| EDI (IDoc) | ✓ | ✓ | ✓ | △ (released communication scenarios only) |
| **Operations** | | | | |
| OS and DB patching | Customer | Customer | SAP | SAP |
| Backup, HA, DR | Customer | Customer | SAP (by contract) | SAP (by contract) |
| **Release Management** | | | | |
| Major release | Enhancement packages, no new release | Every two years from 2023 (2023, 2025) | Same releases as on-premise | Twice a year |
| Upgrade timing | Customer | Customer | Customer, with SAP | Fixed by SAP |

### Development & Deployment

| Aspect | ECC | S/4HANA On-Prem | Cloud PE |
|---|---|---|---|
| Development Environment | Own DEV/QAS/PRD systems | Own DEV/QAS/PRD systems | Development / Test / Production systems run by SAP |
| Code Promotion | TMS (Transport Management System) | TMS | Software collections, transport apps |
| Way back after an import | New transport with the earlier version | New transport with the earlier version | New collection version or transport |

---

## 10. Standard Response Format

All answers follow this structure:

**Issue** (사용자 보고사항 재정의)
→ **Environment** (Cloud PE 버전, extension tier, current state)
→ **Root Cause** (가능한 원인)
→ **Check** (Fiori app / Cloud ALM check / ADT in the development tenant if applicable)
→ **Fix** (단계별 해결 방법)
→ **Prevention** (설정/governance 권장)
→ **References** (관련 SAP docs / What's New / FSD)

---

## 11. References

- `plugins/sap-cloud/skills/sap-cloud/references/img/overview.md` — Cloud PE 구성 개요
- `plugins/sap-cloud/skills/sap-cloud/references/img/key-user-extensibility.md` — Custom Fields/Logic/CDS 구성
- `plugins/sap-cloud/skills/sap-cloud/references/img/fit-to-standard.md` — 워크숍 절차
- `plugins/sap-cloud/skills/sap-cloud/references/best-practices/operational.md` — Cloud PE 일상 운영 BP
- `plugins/sap-cloud/skills/sap-cloud/references/best-practices/period-end.md` — 기간마감 BP
- `plugins/sap-cloud/skills/sap-cloud/references/best-practices/governance.md` — 거버넌스 (릴리즈, 확장 통제)
- `plugins/sap-cloud/skills/sap-cloud/references/ko/quick-guide.md` — 한국어 퀵가이드
