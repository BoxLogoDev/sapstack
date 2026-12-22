---
name: sap-pp
description: >
  This skill handles SAP PP (Production Planning) including MRP, production orders,
  process orders, shop floor control, capacity planning, BOM management, routing,
  and PP-PI for process industries. Use when user mentions PP, MRP, MD01, MD04,
  production order, CO01, CO11N, MFBF, BOM, routing, work center, capacity,
  planned order, operation, confirmation, goods issue, backflush, MRP Live,
  MPS, demand management, scheduling, process order, PP-PI, KANBAN.
allowed-tools: Read, Grep
---

## 1. MRP (Material Requirements Planning)

### Planning Run

- **MD01** (ECC / S/4HANA): classic MRP run → plant-level or single material
- **MD01N** (S/4HANA): MRP Live → HANA-optimized, faster, recommended
- **MD02**: single-item, multi-level MRP (for testing / selective re-planning)
- **MD03**: single-item, single-level

### MRP Types (Material Master MRP 1 view)

| Type | Description |
|------|-------------|
| PD | MRP — deterministic, requirements-driven (standard) |
| VB | Manual reorder point |
| VM | Automatic reorder point |
| ND | No MRP |
| VV | Forecast-based planning |

Make-to-order is not an MRP type: it is controlled by the strategy group (e.g. strategy 20) and the individual/collective indicator.

### Lot Sizing Procedures

| Key | Description |
|-----|-------------|
| EX | Lot-for-lot (exact demand quantity) |
| FX | Fixed lot size |
| WB | Weekly lot size |
| MB | Monthly lot size |
| HB | Replenishment up to maximum stock level |

### Exception Messages (MD04)

| Exception | Meaning | Action |
|-----------|---------|--------|
| 10 | Reschedule in | Move the receipt earlier |
| 15 | Reschedule out | Move the receipt later |
| 20 | Cancel process | Receipt no longer needed: cancel or reuse |
| 25 | Excess stock | Reduce receipts, review planning parameters |
| 30 | Plan process according to schedule | Correct the dates of the receipt (schedule it) |

---

## 2. Production Order

### Lifecycle

```
CO01 (Create) → Release (CO02 / COHV mass processing) → Goods Issue (MIGO 261)
→ Confirmation (CO11N) → Final Confirmation → TECO (technically complete)
→ Settlement (KO88 / CO88) → CLSD (closed)
```

### Key T-codes

| T-code | Description |
|--------|-------------|
| CO01 | Create production order |
| CO02 | Change production order |
| CO03 | Display production order |
| CO11N | Production order confirmation |
| CO13 | Cancel confirmation |
| CO24 | Missing parts list (component shortage) |
| COOIS | Production order information system |
| MIGO | Goods issue (261) / GR (101) for order |

### Goods Issue

- Manual: MIGO → movement type 261 → production order number
- Backflush: indicator in material master (MRP 2), work center or routing → components posted automatically at confirmation (CO11N); errors go to COGI
- Partial GI: allowed — tracks remaining requirements in MD04

### Settlement

- KO88: individual order → settlement receiver is normally the material (make-to-stock) or the sales order item (make-to-order)
- CO88: collective settlement of production / process orders (KO8G is for internal and maintenance orders)
- Do a test run first → check receivers and amounts before actual posting
- Variance categories: input price / resource-usage / input quantity / remaining input; output price / lot size / remaining variance

---

## 3. Process Orders (PP-PI)

Used in: chemical, pharmaceutical, food & beverage industries

| T-code | Description |
|--------|-------------|
| COR1 | Create process order |
| COR2 | Change process order |
| COR6N | Process order confirmation |
| CORK | Process order confirmation (order level) |
| CORZ | Process order time event confirmation |
| CO60 | PI sheet (process instruction) processing |

Process instructions (PI sheets): define what operators enter during production
Master recipe (C201): replaces routing for process industries

---

## 4. BOM Management

### Key T-codes

| T-code | Description |
|--------|-------------|
| CS01 | Create BOM |
| CS02 | Change BOM |
| CS03 | Display BOM |
| CS11 | BOM explosion (multi-level, level by level) |
| CS14 | BOM comparison |
| CS15 | Where-used list |

### BOM Usages

| Usage | Description |
|-------|-------------|
| 1 | Production |
| 2 | Engineering / design |
| 3 | Universal |
| 4 | Plant maintenance |
| 5 | Sales |
| 6 | Costing |

- Alternative BOMs: same material, multiple production methods (alt. 1, 2, 3...)
- Selection method: MRP 4 view → selection method (S/4HANA: always by production version)

---

## 5. Routing and Work Centers

**Work Center (CR01 / CR02)**
- Define: capacity category, available capacity, costing formulas, scheduling formulas
- Capacity: CR12 (change; CR11 creates a pooled capacity) → available capacity per shift (machine / labor)

**Routing (CA01 / CA03)**
- Operations: sequence → work center → standard values (setup / machine / labor time)
- Control key: determines: confirmation required / goods movement / costing / scheduling

**Reference Operation Sets (CA11)**
- Reusable operation templates → assign to multiple routings

---

## 6. Capacity Planning

| T-code | Description |
|--------|-------------|
| CM01 | Capacity load overview (work center) |
| CM21 | Capacity leveling (interactive) |
| CM50 | Capacity leveling, work center list |
| CM99 | Generate basic capacity load |

- MRP (MD01 / MD01N) plans against infinite capacity → capacity leveling is done separately
- Finite scheduling: done in capacity leveling or PP/DS, not in the MRP run
- Bottleneck analysis: CM01 / CM05 (overload) → identify overloaded work centers

---

## 7. Demand Management

- MD61: planned independent requirements (make-to-stock strategy)
- MD62: change planned independent requirements
- Strategy group (MRP 3 view): determines how sales orders consume PIRs
  - Strategy 10: net requirements planning, make-to-stock (sales orders do not affect planning)
  - Strategy 20: make-to-order (each order = separate production)
  - Strategy 40: planning with final assembly

---

## 8. S/4HANA PP Changes

| Feature | ECC | S/4HANA |
|---------|-----|---------|
| MRP run | MD01 | MD01N (MRP Live) recommended |
| MRP performance | Slower (sequential) | Parallel HANA-based |
| Exception handling | MD04, MD05/MD06 list | Fiori MRP apps (e.g. Monitor Material Coverage); MRP Live writes no MRP list |
| Scheduling board | CM21 | Production Scheduling Board (Fiori) |
| Shop floor | COOIS | COOIS, plus Fiori apps for managing production orders and operations |
| eWM integration | WM or decentralized EWM | Embedded EWM (same system) or decentralized EWM |
| pMRP | Not available | Predictive Material and Resource Planning: mid/long-term simulation of demand and capacity |
