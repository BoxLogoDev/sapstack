---
name: sap-pm
description: >
  This skill handles SAP PM (Plant Maintenance / 설비보전) including Equipment Master
  (IE01/IE02/IE03), Functional Location (IL01/IL02/IL03), Maintenance Notifications
  (IW21/IW22/IW23), Maintenance Orders (IW31/IW32/IW33), Preventive Maintenance (IP01/IP10/IP30),
  Task Lists (IA01/IA05), Maintenance Planning, and Plant Maintenance Reporting (IW28/IW29/IW38/IW39).
  Use when user mentions PM, 설비보전, 설비관리, equipment, 설비, maintenance order, 보전오더,
  고장, breakdown, 고장코드, preventive maintenance, 예방보전, functional location, 기능위치,
  MTBF, MTTR, 점검, 정비, serial number, 시리얼, refurbishment, 재생정비, maintenance planning,
  maintenance strategy, 정비전략, equipment history, 설비이력, preventive tasks, 예방점검.
allowed-tools: Read, Grep
---

## 1. Environment Intake Checklist

Before answering PM questions, collect:
- **SAP Release**: ECC 6.0 (which EhP?) or S/4HANA (which release year?)
- **Deployment model**: On-premise / RISE / Cloud Public Edition
- **PM Organization**: Maintenance Plant, Maintenance Planning Plant (one planning plant can serve several maintenance plants)
- **Industry sector**: Manufacturing (automotive, chemicals, electronics), energy, pharma, food & beverage
- **Equipment strategy**: Single-level (equipment only) vs. two-level (equipment + functional locations)
- **Maintenance type focus**: Breakdown, preventive, predictive, contract, or combination?
- **Integration requirements**: MES, condition-based/predictive maintenance, mobile (SAP Service and Asset Manager), analytics

---

## 2. Equipment Master Data (IE01/IE02/IE03)

### Equipment Creation (IE01)

**Key T-codes & Menu Path**
- IE01: Create Equipment (Logistics → Plant Maintenance → Management of Technical Objects → Equipment → Create)
- IE02: Change Equipment
- IE03: Display Equipment
- IE10: Multiple Equipment Entry (several pieces of equipment with identical configuration)

### Critical Fields (EQUI and linked tables)

| Field | Table | Meaning | Notes |
|-------|-------|---------|-------|
| EQUNR | EQUI | Equipment number | 18 chars; internal or external number assignment |
| EQTYP | EQUI | Equipment category | 1 char (e.g. M = machines); defined in OIET, controls number range and views |
| EQART | EQUI | Object type (type of technical object) | Customer-defined grouping, e.g. pump, motor |
| EQKTX | EQKT | Equipment description | 40 chars, language-dependent |
| MATNR / SERNR | EQUI | Material and serial number | Filled when the equipment is serialized (IM-relevant) |
| SERGE | EQUI | Manufacturer serial number | From the nameplate |
| HERST / TYPBZ | EQUI | Manufacturer / model number | Free text |
| BRGEW / GEWEI | EQUI | Weight / weight unit | |
| INBDT | EQUI | Start-up date | Useful as the start of the evaluation period |
| HEQUI | EQUZ | Superior equipment | Time-dependent |
| IWERK / INGRP / GEWRK | EQUZ | Planning plant / planner group / main work center | Time-dependent |
| ILOAN | EQUZ | Link to location and account assignment (ILOA) | |
| TPLNR | ILOA | Functional location of installation | Optional; must exist first |
| SWERK / BUKRS / KOSTL / ANLNR | ILOA | Maintenance plant / company code / cost center / asset | Company code comes from the maintenance plant |

Which fields are mandatory is decided by field selection in Customizing, not by the table.

### Equipment Classification

Tables KLAH (class header), KSSK (assignment of object to class), AUSP (characteristic values):
- Standard class types: 002 (equipment), 003 (functional location)
- Characteristics: Model, Voltage, Capacity, etc.
- Used for: searching and reporting by technical characteristics

### Serial Number Management

- Serialized equipment links to a material and serial number (EQUI-MATNR / EQUI-SERNR)
- Serial number profile is a plant-level field of the material master (MARC-SERNP, e.g. in the plant data/storage and sales plant data views)
- Serial number profiles are defined in OIS2 (table T377P): they decide in which business operations (GR, GI, delivery, ...) serial numbers are entered and whether entry is mandatory
- EQUZ holds the equipment **time segments** (installation location, superior equipment, organization over time). Individual field changes are in the change documents (IE03 → Extras)

### Equipment Deletion

- Equipment is not deleted directly: set the deletion flag in IE02 (field EQUI-LVORM), then archive
- To take it out of use while keeping the history, use the "inactive" function (system status INAC)

---

## 3. Functional Location Master Data (IL01/IL02/IL03)

**Hierarchical structure** — represents plant's physical/logical organization

### Functional Location Creation (IL01)

**Key T-codes**
- IL01: Create Functional Location (Logistics → Plant Maintenance → Management of Technical Objects → Functional Location → Create)
- IL02: Change Functional Location
- IL03: Display Functional Location

### Hierarchy Example (Two-Level Strategy)

```
Production Line A (ZFUNCLOC-PRODLINE-A)
├─ Section 1 (ZFUNCLOC-PRODLINE-A-SEC1)
│  ├─ Equipment: Motor, Pump, Control Panel
└─ Section 2 (ZFUNCLOC-PRODLINE-A-SEC2)
   ├─ Equipment: Conveyor, Sensor
```

### Critical Fields (IFLOT and linked tables)

IFLO is a view that joins IFLOT with its text and location data.

| Field | Table | Meaning | Notes |
|-------|-------|---------|-------|
| TPLNR | IFLOT | Functional location | Up to 40 chars in the label; structure set by the structure indicator (OIPK) |
| PLTXT | IFLOTX | Description | Language-dependent |
| FLTYP | IFLOT | Functional location category | Defined in Customizing (OIPT activity "Define Category of Functional Location") |
| TPLMA | IFLOT | Superior functional location | Derived from the number structure or entered |
| IWERK / INGRP / LGWID | IFLOT | Planning plant / planner group / main work center | |
| ILOAN | IFLOT | Link to ILOA | SWERK, STORT (location), BUKRS, KOSTL are stored in ILOA |

### Account Assignment

- Cost center (ILOA-KOSTL): default for the order's settlement rule
- Settlement order, standing order, WBS element (ILOA): alternatives for cost collection
- The order itself is the cost collector; the settlement rule decides the final receiver

---

## 4. Maintenance Notification (IW21/IW22/IW23)

**Entry point for all maintenance requests** — whether breakdown or planned

### Notification Types (TQ80 Table)

| Notification Type | ID | Trigger | Example Use Case |
|-------------------|----|---------|----|
| Maintenance request | M1 | Someone requests a piece of work | "Please adjust the guard on line 2" |
| Malfunction report (고장) | M2 | Malfunction or breakdown | "Motor stopped working" |
| Activity report (업무보고) | M3 | Work already carried out, documented afterwards | "Replaced bearings on motor" |

Other types (for example a separate one for calibration) are customer-defined; copy a standard type in OQN0 and check your system's list.

### Key T-codes

| T-code | Description |
|--------|-------------|
| IW21 | Create notification (general; choose the type) |
| IW22 | Change notification |
| IW23 | Display notification |
| IW24 | Create malfunction report |
| IW25 | Create activity report |
| IW26 | Create maintenance request |
| IW28 | Change notifications (list editing) |
| IW29 | Display notifications (list) |

### Critical Fields (QMEL + QMIH Tables)

| Field | Table | Meaning | Notes |
|-------|-------|---------|-----------|
| QMNUM | QMEL | Notification number | 12 chars |
| QMART | QMEL | Notification type | M1, M2, M3 or customer-defined |
| QMTXT | QMEL | Short text | 40 chars; long text is stored as SAPscript text, not in a table field |
| QMDAT | QMEL | Notification date | |
| STRMN / LTRMN | QMEL | Required start / required end | Can be proposed from the priority |
| PRIOK | QMEL | Priority | Depends on the priority type of the notification type |
| AUFNR | QMEL | Assigned order | Filled when an order is created or assigned |
| EQUNR | QMIH | Equipment | |
| ILOAN | QMIH | Location data (ILOA-TPLNR = functional location) | |
| MSAUS | QMIH | Breakdown indicator | Needed for breakdown statistics |
| AUSVN / AUZTV | QMIH | Malfunction start date / time | |
| AUSBS / AUZTB | QMIH | Malfunction end date / time | |
| AUSZT | QMIH | Breakdown duration | |

For ad-hoc reads, the view VIQMEL combines QMEL, QMIH and ILOA.

### Damage Code & Root Cause Workflow

Codes come from **catalogs** (QS41: catalog type → code group, max. 8 chars → code, max. 4 chars). The catalog profile decides which code groups are offered.

| Level | Table | Code group / code | Question answered |
|-------|-------|-------------------|-------------------|
| Item: object part | QMFE | OTGRP / OTEIL | Which part? |
| Item: damage | QMFE | FEGRP / FECOD | What broke? |
| Cause | QMUR | URGRP / URCOD | Why did it break? |
| Task | QMSM | MNGRP / MNCOD | What is planned? |
| Activity | QMMA | MNGRP / MNCOD | What was done? |

- IMG activities: 'Maintain Catalogs', 'Define Catalog Profile', 'Change Catalogs and Catalog Profile for Notification Type' (search these titles in SPRO)
- Evaluation: MCI5 (damage analysis), IW69 (notification items)

### Notification Workflow

```
IW21 (Create) → IW22 (Edit, assign to equipment/FL) 
→ Create Maintenance Order (IW31, or IW34 from the notification) or Assign Existing Order (IW22 → order field)
→ Complete Notification (IW22 → Complete, system status NOCO)
→ Archive / History Report (IW28, IW29)
```

---

## 5. Maintenance Order (IW31/IW32/IW33)

**Execution unit** — operationalizes a notification into scheduled work with costing

### Order Types & Lifecycle

Order types are Customizing (OIOA) and differ by system. A common example set:

| Order Type (example) | Purpose | Settlement | Workflow |
|-----------|---------|-----------|----------|
| PM01 | Planned / general maintenance | By settlement rule, usually cost center | Recurring or planned |
| PM02 | Breakdown maintenance | By settlement rule, usually cost center | Ad-hoc |
| PM03 | Corrective or special maintenance | Cost center, internal order or WBS | One-time |
| Refurbishment order type | Refurbishment of repairable spares (IW81) | Material | Workshop |

External work is normally an external operation (control key) inside any of these types; it does not need its own order type.

### Lifecycle (Status Flow)

```
CRTD (Created) → REL (Released) → PCNF / CNF (Partially / Finally confirmed)
→ TECO (Technically completed) → CLSD (Closed)
```

**Key transitions:**
- CRTD → REL: IW32 → Release (authorizations are checked per order type and business operation)
- REL → TECO: IW32 → Complete (technically), after confirmations are entered in IW41
- TECO → CLSD: settle the order (KO88 / KO8G) so the balance is zero, then complete it for business in IW32/IW38. Settlement alone does not set CLSD

### Key T-codes

| T-code | Description |
|--------|-------------|
| IW31 | Create maintenance order |
| IW32 | Change maintenance order |
| IW33 | Display maintenance order |
| IW38 | Change PM orders (list editing, with statuses) |
| IW39 | Display PM orders (list) |
| IW37N | Change orders and operations (list) |

### Critical Fields (AUFK + AFKO + AFIH Tables)

| Field | Table | Meaning | Key Link |
|-------|-------|---------|----------|
| AUFNR | AUFK | Order number | 12 chars; key to AFKO and AFIH |
| AUART | AUFK | Order type | Customizing of the order type |
| KTEXT | AUFK | Description | 40 chars |
| KOSTV | AUFK | Responsible cost center | The receivers are in the settlement rule (COBRB) |
| OBJNR | AUFK | Object number | Status in JEST, costs in CO |
| ERDAT / IDAT2 | AUFK | Creation date / technical completion date | |
| GSTRP / GLTRP | AFKO | Basic start / finish date | |
| GSTRI / GETRI | AFKO | Actual start / confirmed finish date | Filled from confirmations |
| EQUNR / ILOAN | AFIH | Equipment / location data | TPLNR through ILOA |
| QMNUM | AFIH | Notification | QMEL |
| ILART | AFIH | Maintenance activity type | |
| WARPL / ABNUM | AFIH | Maintenance plan / call number | MPLA, MHIS |
| STAT | JEST | System/user status | JEST-OBJNR = AUFK-OBJNR, JEST-INACT = blank |

### Operations & Component Planning

**Operations (AFVC + AFVV tables)** — individual tasks within the order (linked by AFKO-AUFPL)

| Field | Table | Meaning |
|-------|-------|---------|
| VORNR | AFVC | Operation number |
| LTXA1 | AFVC | Operation short text |
| STEUS | AFVC | Control key (internal / external processing) |
| ARBID | AFVC | Work center (internal ID; CRHD-OBJID → ARBPL) |
| ARBEI / ISMNW | AFVV | Planned work / actual work |
| DAUNO | AFVV | Normal duration |

**Components (RESB table)** — spare parts required

- Stock components create a reservation (RESB: MATNR, BDMNG required, ENMNG withdrawn); non-stock components create a purchase requisition
- Missing parts: availability check in the order, CO24
- Backflush: components flagged for backflushing are issued (movement type 261) at confirmation

### Maintenance Labor & Costs

**Labor hours collection (IW41 confirmation)**
- Actual labor time entered at operation level
- Valued with the activity price of the work center's cost center and activity type (KP26)

**Spare parts cost (MIGO)**
- GI from warehouse → MIGO 261 → charged to maintenance order
- Non-stock parts → PO assigned to the order → GR → invoice → cost posting

**Overhead allocation (KGI2)**
- The order's costing sheet calculates overhead; it is posted to the order with KGI2 (individual) at period end, **before** settlement
- KO88 only moves the collected costs to the receivers
- Example: order cost 5,000 EUR + 20% overhead = 6,000 EUR on the order → settled to the cost center

### External Services (Subcontracting)

- Operation with an external control key → the order creates a purchase requisition (the order type setting decides: from release, immediately, or never)
- Then PO → GR or service entry (ML81N) → invoice (MIRO); the costs are posted to the order

---

## 6. Preventive Maintenance (IP01/IP10/IP30)

**Automated scheduling of recurring maintenance tasks**

### Maintenance Plans (IP01/IP02)

| T-code | Description |
|--------|-------------|
| IP01 | Create maintenance plan |
| IP02 | Change maintenance plan |
| IP03 | Display maintenance plan |
| IP10 | Schedule a single maintenance plan |
| IP30 | Deadline monitoring (mass scheduling run) |

### Plan Types

| Plan Type | Create | Trigger Condition | Example |
|-----------|--------|-------------------|----------|
| Single cycle plan | IP41 | One time or counter cycle | Every 30 days, or every 1,000 hours |
| Strategy plan | IP42 | Maintenance strategy with several packages | 1M / 3M / 12M |
| Multiple counter plan | IP43 | Several cycles (time and counters) linked by OR or AND | 500 hours or 6 months |

Condition-based work (for example a limit value exceeded) starts from a measurement document (IK11), not from a plan type of its own.

### Maintenance Strategy (IP11)

**Strategy = the time or performance cycles (packages)** used by strategy plans. It contains no work steps, materials or costs; those are in the task list, whose operations are assigned to the packages.

Example: strategy with packages
- 1M: every 1 month
- 3M: every 3 months
- 12M: every 12 months

### Scheduling Data (MPLA / MPOS / MHIS)

| Field | Table | Meaning |
|-------|-------|---------|
| WARPL | MPLA | Maintenance plan number |
| STRAT | MPLA | Maintenance strategy (T351, packages T351P) |
| WAPOS | MPOS | Maintenance item |
| EQUNR | MPOS | Reference object of the item |
| AUART / QMART | MPOS | Order type or notification type of the call object |
| PLNTY / PLNNR / PLNAL | MPOS | Assigned task list |
| ABNUM | MHIS | Call number (scheduling history) |

Scheduling parameters (call horizon, shift factors, tolerances, scheduling period) are kept in the plan. For strategy plans they are proposed from the strategy.

### Task Lists for Maintenance (IA01/IA05)

**Reusable checklists & instructions**

| T-code | Description |
|--------|-------------|
| IA01 | Create equipment task list |
| IA05 | Create general task list |
| IA06 | Change general task list |

**Task list structure (PLKO + PLPO)**
- Header: group and counter, description; equipment and functional location task lists belong to their object, a general task list to none
- Operations: step 10, 20, 30... each with work center + time + materials

**Example: Pump Inspection Task List (TASKLIST-PUMP-INSPECT)**
```
Step 10: Visual inspection (0.5 hrs, work center: MAINT_VISUAL)
Step 20: Vibration check (1.0 hr, equipment: VIBRATION_METER)
Step 30: Temperature measurement (0.5 hrs, sensor: TEMP_PROBE_001)
Step 40: Oil sampling (0.25 hrs, material: OIL_SAMPLE_BOTTLE)
Step 50: Report findings (0.5 hrs, work center: MAINT_ADMIN)
Total: 2.75 hours
```

---

## 7. Maintenance Scheduling (IP10 / IP30)

### IP10 — Schedule a Single Maintenance Plan

**Generates notifications/orders** for one maintenance plan (start, manual call, cycle start)

- Input: maintenance plan (IP01) + latest counter readings
- Output: QMEL (notifications) or AUFK (orders) for upcoming maintenance
- Run frequency: on demand; the regular mass run is IP30

### IP30 — Deadline Monitoring (Mass Scheduling)

**Schedules all selected maintenance plans and creates the call objects that are due** — typically a periodic background job (SM36)

To see which calls are due or overdue, use the scheduling overview (IP24 list / IP19 graphical):

The IP19 graph and the IP24 list show planned, called, skipped and completed calls. Compare the planned date with today to find overdue calls.

**Usage (IP24):**
- Filter by: planning plant, work center, priority
- Action: schedule the overdue plans (IP10 / IP30) so that the call objects are created

### Counter Readings (IMPTT / IMRG Tables)

**Measuring points and counters** (IMPTT, created in IK01) and their measurement documents (IMRG) — track usage-based maintenance triggers

| Counter Type | Example | Unit |
|--------------|---------|------|
| Operating hours | Production line hours | Hours |
| Cycles | Number of production runs | Cycles |
| Distance | Vehicle mileage (for mobile equipment) | km |
| Quantity | Material processed (e.g., tons in cement plant) | Units |

**Recording counter reads:**
- IK11: Create a single measurement document
- IK34: Collective entry of measurement documents
- Readings feed into plan scheduling (IP10/IP30): the system projects the planned date from the readings and the estimated annual performance

---

## 8. Breakdown Maintenance & MTBF/MTTR

### Breakdown Notification Entry (IW21)

**Operator or manager reports failure:**

1. IW24 (or IW21 with type M2) → Equipment/FL + breakdown indicator + malfunction start + damage code + priority
2. System assigns the notification number
3. Assign to maintenance team (main work center)
4. Create order (IW34 from the notification, breakdown order type, e.g. PM02)
5. Release order (REL status) → work begins
6. Confirm work (IW41), enter the malfunction end in the notification → complete technically (IW32, TECO)
7. Settle order (KO88) → cost posted to the receiver

### Malfunction Start/End Time (QMIH)

| Field | Table | Meaning | Impact on KPI |
|-------|-------|---------|---|
| AUSVN / AUZTV | QMIH | Malfunction start date / time | Start of downtime clock |
| AUSBS / AUZTB | QMIH | Malfunction end date / time | End of downtime |
| AUSZT | QMIH | Breakdown duration | Calculated from start and end |
| MSAUS | QMIH | Breakdown indicator | Without it the notification does not count as a breakdown |
| GSTRI / GETRI | AFKO | Actual start / confirmed finish of the order | Repair time in dates only |

**Downtime calculation:**
- Total Downtime = malfunction end − malfunction start
- Repair time inside it needs the confirmation times (IW41); waiting time = downtime − repair time

### MTBF (Mean Time Between Failures) Calculation

**Formula:** Total Equipment Uptime / Number of Failures

**Uptime period:** evaluation period minus downtime (for the whole life, start from INBDT)

**Failure count:** notifications with the breakdown indicator (QMIH-MSAUS)

**SAP tracking:**
- EQUI-INBDT: equipment start-up date
- Notifications by equipment: IW29, or VIQMEL with EQUNR and MSAUS
- MCJB for the standard evaluation (it reports MTTR and MTBR, time between repairs)

Example:
- Equipment start-up: 2022-01-01
- As of 2024-05-11: 861 days
- Breakdown notifications: 12
- MTBF ≈ 861 days / 12 = 71.75 days (downtime ignored)

### MTTR (Mean Time To Repair) Calculation

**Formula:** Total Repair Time / Number of Repairs

**Repair time sourced:**
- Downtime per breakdown notification (QMIH-AUSZT), or the actual work and times of the confirmations (IW47)
- Decide once whether MTTR includes waiting time, and use the same definition everywhere

Example:
- Motor MOTOR-001: 8 breakdowns over 12 months
- Total actual repair hours logged: 44 hours
- MTTR = 44 / 8 = 5.5 hours per breakdown

### KPI Reporting (IW28/IW29)

**IW28 / IW29 — Notification Lists**
- IW28 changes, IW29 displays: all notifications with filters (date range, equipment, status)
- Output: Excel-friendly listing with damage code, priority, creation date, completion date

**MCI5 / MCI7 / MCJB — PMIS Analyses**
- MCI5 damage analysis, MCI7 breakdown analysis, MCJB MTTR/MTBR for equipment (S/4HANA: LIS-based, still available but not the target architecture)
- Drilldown: which equipment/codes are failure-prone
- Used to drive preventive maintenance plan decisions

---

## 9. Refurbishment & Serial Number Management

### Refurbishment of Repairable Spares (Instandsetzung)

**Repairable material that goes from "defective" to "refurbished" stock** — separate from the overhaul of an installed machine, which is a normal maintenance order

**Order type:** one flagged in Customizing with 'Indicate Order Types for Refurbishment Processing'

**Process:**
1. Keep the material with split valuation, e.g. one valuation type each for new, refurbished and defective
2. Create refurbishment order (IW81): material, quantity, valuation type from / to
3. GI the defective part and spare parts to the order (261)
4. Do the work, confirm (IW41)
5. GR the refurbished part to stock from the order (IW8W)
6. Settlement (KO88) → the difference goes to the material (depends on price control)

### Serial Number Management

**Link between equipment and material master (MATNR + SERNR)**

#### Setup in Material Master (MM01)

- Org level: Plant
- Field: serial number profile (MARC-SERNP)
- The profile (OIS2) lists the business operations and, for each one, whether serial numbers are not used, optional, mandatory or automatic

#### Recording Serial Number in Equipment (IE01/IE02)

- EQUI-SERNR: SAP serial number (18 chars), unique together with the material
- EQUI-SERGE: manufacturer serial number (30 chars), free entry from the nameplate; not checked against the serial number profile

#### Serial Number and Installation History

- Installation, dismantling and change of superior equipment: time segments in EQUZ (IE03 → usage list)
- Goods movements of a serial number: serial number history (IQ03)
- Field changes such as SERGE: change documents of the equipment
- Track an exchanged motor as its own piece of equipment (dismantle the old one, install the new one with IE4N) instead of overwriting the serial number

---

## 10. PM-CO Integration & Cost Collection

### Settlement (KO88)

**Posts the costs collected on the order to the receiver** (cost center, internal order, WBS element, asset, material)

**Key T-codes:**
- KO88: Settle individual order
- KO8G: Settle multiple orders (batch)
- IW32 → Settlement Rule: maintain the settlement rule in the order (allowed receivers come from the settlement profile, OKO7)

### Settlement Rule Setup

- The settlement profile (OKO7) of the order type defines the allowed receivers and the default
- The allocation structure defines which cost elements are used for the settlement (same cost element, or a settlement cost element)
- The distribution rule in the order: receiver + percentage or equivalence number + settlement type (PER / FUL)
- The default receiver usually comes from the reference object: the cost center of the equipment or functional location
- IMG: 'Maintain Settlement Profiles', 'Settlement Rule: Define Time and Creation of Distribution Rule'

### Plan / Actual Comparison

PM orders are settled at actual cost. Production-type variance categories (KKS1 / KKS2) are not used for them; compare estimated, planned and actual costs in the order (IW33 → Costs) or in lists (IW39).

**Best practice:**
- Run KO88 / KO8G as a test run first
- Check orders without a settlement rule or with a locked receiver
- Then run the actual settlement

### Cost Planning

**Annual maintenance budget planning** — by equipment category, order type, cost center

Example budget structure:
- Motors → Preventive budget = 50,000 EUR
- Motors → Breakdown budget = 30,000 EUR (contingency)
- Total annual motor maintenance budget = 80,000 EUR

**Tracking:**
- Open POs and requisitions show as commitments on the order (KOB2)
- After settlement: S_ALR_87013611 (Cost Centers: Actual/Plan/Variance) compares maintenance spend vs. plan

---

## 11. ECC vs S/4HANA — PM Specific Differences

| Feature | ECC 6.0 | S/4HANA |
|---------|---------|---------|
| **Core tables** | QMEL, QMIH, EQUI, EQUZ, IFLOT, AUFK, AFIH | Same tables; CDS views are added on top |
| **Order status** | JEST | JEST; newer releases add phases and subphases for order types that use phase-based maintenance |
| **Fiori apps** | Limited | e.g. **Manage Maintenance Notifications and Orders**, **Find Maintenance Order**; the classic T-codes stay available on-premise |
| **Mobile maintenance** | Add-on products | **SAP Service and Asset Manager** (separate license) |
| **Preventive maintenance** | IP10 (single plan) / IP30 (mass run) | Same |
| **Predictive maintenance** | Separate product | Separate product (SAP Asset Performance Management) |
| **Reporting** | IW28/IW29 lists, PMIS (LIS) | Lists stay; PMIS (LIS) still usable but SAP plans the future analytics on CDS views |
| **Mass data load** | Batch input possible | Batch input not recommended; use the APIs/BAPIs |
| **Authorization** | PFCG roles | PFCG roles, plus Fiori catalogs in business roles |

---

## 12. 한국 현장 특이점 (Korean Manufacturing Context)

### 한국 제조 현장의 SAP PM 운영 고려사항

**3교대 근무 환경에서의 설비 관리**
- Maintenance team: 24시간 교대근무 (Day / Evening / Night shifts)
- Notification 입력: 실시간 (각 라인의 작업자 → PM팀). 자동 통보는 워크플로 설정이 있어야 동작
- 야간 고장 처리: 긴급 외주 연동 (별도 오더 유형을 쓰려면 OIOA에서 고객 정의)
- 근무 시간 외 작업: 야간용 활동 유형(activity type)이나 임금 유형으로 구분해 확인(IW41) 입력

**안전관리와 PM 법적 연계 (산업안전보건법)**
- 안전검사 대상 기계(크레인, 리프트, 압력용기 등, 제93조)는 검사 주기를 보전계획(IP41)으로 관리하고 결과를 오더나 통보에 첨부
- 서류 보존(제164조): 서류 종류에 따라 3년 또는 2년. 대상 서류와 기간은 law.go.kr의 현행 조문으로 확인하고, 사내 규정이 더 길면 그 기간을 적용
- 점검 기록: QMEL-AFIH 링크(통보 ↔ 오더)가 끊긴 건이 없는지 정기 점검
- 외부 검사기관 위탁: 외부 작업(외부 처리 관리 키)과 PO로 처리

**MES ↔ SAP PM 연동**
- MES → 운전시간·사이클 → 측정문서(IK11, 대량은 BAPI/인터페이스)로 카운터 갱신
- 카운터 기반 보전계획은 IP30 실행 시 측정값으로 계획일을 다시 계산해 호출
- Example: 10,000시간 주기 → 누적값 전송 → IP30 → 통보 또는 오더 생성

**외주 보전 관리 (Contract Maintenance with Vendors)**
- 전문 정비업체 위탁: 오더의 외부 작업 → 구매요청 → PO (ME21N)
- 위탁사 작업 추적: PO 공급업체 기준으로 업체별 KPI 평가
- 비용: PO → GR 또는 서비스 입력(ML81N) → IV (MIRO) → 오더 → KO88로 정산

**설비별 소비자부품 (Consumable Parts) 발주**
- 고빈도 부품: 오일, 필터, 그리스, 밀폐제 등
- 재고 부품: 오더 구성부품 → 예약 → MRP가 보충
- 비재고 부품: 오더 구성부품 → 구매요청 자동 생성 (생성 시점은 오더 유형 설정)
- PO 전환과 승인은 구매의 릴리스 전략을 따름

**설비 감가상각과의 연계 (Asset Management Integration)**
- 설비 마스터의 조직 데이터에 고정자산을 연결 (ILOA-ANLNR). 자산 생성 시 설비 자동 생성·동기화는 FI-AA 설정이 있을 때만 동작
- 설비별 누적 보전비와 자산 순장부가액을 비교해 교체 검토

---

## 13. Standard Response Format

Follow sapstack Universal Rules:

**Issue** → **Root Cause** → **Check (T-code + Table.Field)** → **Fix (Steps)** → **Prevention** → **SAP Note**

### Example: "Equipment shows MTBF 15 days — why so low?"

**Issue:** Motor MOTOR-001 has 8 breakdowns in 4 months (120 days / 8 = MTBF 15 days)

**Root Cause Hypotheses:**
1. Notifications wrongly flagged as breakdown, or wrong codes
2. Operator misuse (overloading) → visible in the cause codes (QMUR-URCOD)
3. Design defect or bad component batch → same damage code on sister equipment
4. Preventive maintenance never executed → check scheduling overview (IP24)

**Check:**
```
IW29 → Equipment = MOTOR-001, date range 4 months
  → Count notifications with the breakdown indicator (QMIH-MSAUS)
IW69 → Items with damage and cause codes (QMFE-FECOD, QMUR-URCOD)
MCI5 → Damage analysis by equipment
  → Identify if one cause is concentrated (indicates pattern)
IP24 → MOTOR-001
  → Check if any preventive calls are overdue
```

**Fix (if preventive maintenance overdue):**
1. IP16 → Find the maintenance plan for MOTOR-001
2. IP30 → Run deadline monitoring for these plans (single plan: IP10)
3. Release the created orders (IW38) → status REL
4. Schedule work teams

**Fix (if root cause = design defect):**
1. Raise it with the equipment vendor
2. Escalate to engineering (order or project for the redesign)
3. Set a user status on the equipment (IE02) to show the restriction
4. Increase safety stock of spare parts (MM02) until replacement arrives

**Prevention:**
- Track breakdown order cost by equipment → identify underbudgeted equipment
- Monthly review: MCJB MTTR/MTBR by equipment → correlate with age/design
- Update task lists and plans → shorter inspection interval for low-MTBF items
- Training: accurate breakdown indicator, times and damage codes in notifications

**SAP Notes (if applicable):**
- Search the SAP Support Portal with the exact symptom; do not quote a note number you have not checked

---

## 14. References

- `references/ko/quick-guide.md` — Maintenance order creation workflow (fast path)
- `references/ko/SKILL-ko.md` — Korean field language guide for PM terms
- SAP Help: SAP S/4HANA documentation, Asset Management (https://help.sap.com)
- Configuration: SPRO → Plant Maintenance and Customer Service
- Table documentation: EQUI, IFLOT, QMEL, AUFK, MPLA/MPOS (SE11)
