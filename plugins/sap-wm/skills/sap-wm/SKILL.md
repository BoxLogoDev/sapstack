---
name: sap-wm
description: >
  This skill handles SAP WM (Warehouse Management — ECC legacy module) including Warehouse Structure 
  (Storage Type/Section/Bin, LS01N/LS02N/LS03N), Transfer Order (LT01/LT03/LT04/LT12), 
  Transfer Requirement (LB01/LB10), Picking/Putaway Strategies, WM-MM/SD Integration, Physical Inventory 
  (LI01N/LI11N/LI20/LI21), and Decentralized WM. Also covers ECC WM → S/4HANA migration (WM deprecated in S/4HANA; use EWM instead).
  Use when user mentions WM, 창고관리, warehouse, storage bin, 저장위치, transfer order, 이관오더, 
  putaway, 입고적치, picking, 피킹, storage type, 저장유형, quant, decentralized WM, LS01N, LS03N, LT01, LB01, LI01N.
allowed-tools: Read, Grep
---

## 1. Environment Intake (Critical)

**ECC vs S/4HANA Alert**: classic WM (LE-WM) is **not the target architecture in S/4HANA**; it was delivered only under the compatibility scope (see section 10 for the dates). 
- **S/4HANA**: Use EWM (embedded or decentralized, `sap-ewm` skill) or Stock Room Management
- **ECC 6.0**: WM follows ECC maintenance — EhP 6-8: mainstream until end of 2027, optional extended maintenance until end of 2030; EhP 0-5: mainstream ended in 2025
- **Dual-run transition**: ECC WM → S/4HANA EWM requires process redesign (not 1:1 mapping)

**Questions to ask user**:
1. ECC 6.0 (which EhP?) or S/4HANA already?
2. Warehouse network: single, multi, or 3PL outsourced?
3. RF terminal / barcode capability active?
4. Current issue: process bottleneck, data accuracy, integration, or migration planning?

---

## 2. Warehouse Structure (LS01N / LS03N / LAGP)

### Hierarchy & Tables

| Level | Maintained in | Definition | Table |
|-------|--------|------------|-------|
| **Warehouse Number** | SPRO → Enterprise Structure → Definition → Logistics Execution | Top container; assigned to plant + storage location (table T320) | T300 |
| **Storage Type** | SPRO → Logistics Execution → Warehouse Management → Master Data | Physical zone (rack, yard, high-bay, flow) | T301 |
| **Storage Section** | SPRO → Logistics Execution → Warehouse Management → Master Data | Sub-zone (aisle, row) | T302 |
| **Storage Bin** | LS01N create, LS02N change, LS03N display, LS10 generate in mass | Individual slot | LAGP |
| **Quant** | LS24 by material, LS25 by bin (display) | Stock of one material/batch in a bin | LQUA |

### Storage Bin (LAGP) Key Fields
- **LGNUM**: Warehouse number (3 chars, e.g., "001")
- **LGTYP**: Storage type (3 chars)
- **LGBER**: Storage section
- **LGPLA**: Storage bin (up to 10 chars, structure defined in Customizing)

### Issue: "Cannot create storage bins"

**Root Cause**: Storage type or section missing in Customizing, or bin name does not fit
**Check**: SE16N → T301/T302 (type and section exist?); SE16N → LAGP (bin already exists?)
**Fix**: SPRO → define storage section → LS01N (single bin) or LS10 (generate from the bin structure)

---

## 3. Transfer Order (LT01 / LT03 / LT04 / LT06)

### Key T-codes

| T-code | Function | Use |
|--------|----------|-------|
| **LT01** | Create TO manually (no reference) | Bin-to-bin transfer |
| **LT03** | Create TO for delivery | Picking |
| **LT04** | Create TO from TR | Putaway, production staging |
| **LT06** | Create TO for material document | Putaway after GR |
| **LT0E** | Create removal TO for 2-step picking | Collective picking |
| **LT12** | Confirm TO (LT11: single item) | Updates LQUA stock |
| **LT15** | Cancel TO | Unconfirmed TO |
| **LT21** | Display TO (LT22 by storage type, LT23 by number) | Monitoring |
| **LM00** | Log on to RF | Handheld execution |

### Process Flow
```
GR (MIGO 101) → TR created → TO created (LT04, or from the LB10 list)
  ↓
Execute on RF (LM00) or paper (LT31 prints the TO) → Confirm (LT12)
  ↓
Stock (LQUA) in the destination bin, available for picking
```

### Tables (LTAK / LTAP)

**LTAK** (header):
- LGNUM, TANUM (TO number)
- BWLVS (WM movement type), TRART (E=putaway, A=removal)
- KQUIT (TO confirmed)

**LTAP** (items):
- VLTYP/VLPLA (source type/bin), NLTYP/NLPLA (destination type/bin)
- MATNR (material), VSOLM (target qty), VISTM (actual qty)
- PQUIT (item confirmed)

### Issue: "Transfer Order stuck in Pick phase"

**Root Cause**: TO only partly confirmed (e.g., RF session interrupted)
**Check**: LT21 or SE16N → LTAP: PQUIT empty? VISTM vs VSOLM
**Fix**: LT12 (confirm the remaining items, enter differences) OR LT15 (cancel unconfirmed items) and recreate

---

## 4. Transfer Requirement (LB01 / LB10)

### Auto-Creation Triggers

| Source | T-code | Type |
|--------|--------|------|
| GR | MIGO 101 | Putaway TR |
| Production | LP10 / LP11 / LP12 | Material staging TR |
| Manual | LB01 | Any |

Outbound deliveries do not use a TR: the picking TO is created directly from the delivery (LT03). Inventory differences are cleared with LI20/LI21, also without a TR.

### Key Transactions

| T-code | Function | Audience |
|--------|----------|----------|
| **LB01** | Create TR manually | Planner |
| **LB03** | Display TR | Coordinator |
| **LB10** | List TRs by storage type, create TOs from the list | Daily monitoring |
| **LB11** | List TRs by material | Search |

### Automatic TO Creation

**Purpose**: Convert open TRs → TOs using the putaway strategy
**Execution**: Customizing for automatic transfer orders (OMKX) plus report RLAUTA10 as a background job (SM36) — if it fails, goods stay in the GR area
**Monitor**: SM37 (job log), LB10 (TRs still open)

**Table LTBK** (TR header):
- LGNUM, TBNUM (TR number)
- TRART (E=putaway, A=removal), STATU (processing status)

---

## 5. Putaway & Picking Strategies

### Putaway Strategy (SPRO → Logistics Execution → Warehouse Management → Strategies)

Determines **destination bin** for incoming stock. Set per storage type.

| Strategy | Name | Best For | Logic |
|----------|------|----------|-------|
| **F** | Fixed Bin | Shelving, fast picking | Bin from the material master |
| **I** | Addition to Existing Stock | Normal WM | Same bin while capacity remains |
| **L** | Next Empty Bin | High-rack | First empty bin |
| **C** | Open Storage | Floor areas | One bin per section |
| **B** | Bulk Storage | Palletized high volume | Row and stack height |
| **P** | Storage Unit Type | Pallet types | Bin section by pallet type |

A planner can always override the proposed bin when creating the TO.

### Issue: "Putaway directs to wrong bin"

**Root Cause**: Storage type search or strategy misconfigured, or bin full/blocked
**Check**: SPRO → storage type search and putaway strategy of the storage type; LX03 (bin status), LS03N (capacity, blocks)
**Fix**: Correct capacity or block (LS02N) OR change strategy (SPRO) OR manual override (LT01/LT04)

### Picking Strategy (stock removal, same SPRO node)

| Strategy | Name | Use Case |
|----------|------|----------|
| **P** | Fixed Bin | Shelving |
| **F** | FIFO | Per storage type |
| **\*\*\*** | Stringent FIFO | FIFO across storage types |
| **L** | LIFO | Block stacks |
| **H** | Shelf Life Expiration | Food, pharma |
| **M** | Large/Small Quantity | Bulk and piece picking |

### Issue: "Picking TO shows 'No stock available' despite inventory"

**Root Cause**: Stock in a storage type outside the search, blocked, or in another stock category
**Check**: LS24 (which bins, stock category, blocks), LT24 (open TOs for the material)
**Fix**: Move stock via TO (LT01) OR enter the source bin manually OR remove the block (LS06 bin, LS07 quant)

---

## 6. WM-MM Integration (Goods Receipt → Warehouse)

### Complete Flow

```
PO (ME21N) → GR (MIGO 101, MVT 101) → Material doc (MKPF/MSEG)
  ↓
If WM active: quant in GR area + TR created (LTBK, putaway)
  ↓
TO created (LT04, LB10 or automatic): putaway strategy proposes the bin (LTAK/LTAP)
  ↓
RF (LM00) or paper → TO confirmed (LT12)
  ↓
Stock (LQUA) in the storage bin, available for sales/picking
```

### Config: Activate WM

- **Assignment**: SPRO → Enterprise Structure → Assignment → Logistics Execution → warehouse number to plant/storage location
- **OMLR**: Interface to Inventory Management — links the IM movement type to a WM movement type and controls TR creation
- **OMLJ**: WM movement types
- **OMKX**: Automatic transfer orders

### Issue: "GR posted but TR never created"

**Root Cause**: Storage location not assigned to a warehouse number, or no TR requested for the movement type
**Check**: SE16N → T320 (assignment), OMLR (movement type link), LB11 (TR for the material)
**Fix**: Correct the Customizing. For the document already posted: create the TR (LB01) or the TO (LT06) manually; if the location was not WM-managed at posting time, cancel and repeat the GR

---

## 7. WM-SD Integration (Delivery → Picking)

### Complete Flow

```
Sales Order (VA01) → Delivery (VL01N)
  ↓
Picking TO for the delivery (LT03, or VL06P for many deliveries)
  ↓
RF or paper picking → TO confirmed (LT12) → staging area
  ↓
Post goods issue (VL02N) → billing (VF01)
```

### Config: Enable Picking in Warehouse

- **OVLP**: Item category relevant for picking
- **OVL3**: Picking location determination
- **T320**: The picking storage location must be assigned to a warehouse number

### Issue: "Delivery created, picking TO cannot be created"

**Root Cause**: Item not relevant for picking, or picking storage location missing or not WM-managed
**Check**: VL02N (Picking tab: storage location, WM status), OVLP, OVL3, SE16N → T320
**Fix**: Correct Customizing or the storage location in the delivery → LT03

---

## 8. Physical Inventory in WM (LI01N / LI11N / LI20 / LI21)

### Types

| Type | T-code | Scope | Frequency |
|------|--------|-------|-----------|
| **Annual** | LX15 | All bins of a storage type | Annual |
| **Continuous** | LX16 | Selected bins | Spread over the year |
| **Cycle** | LX26 | Materials by ABC cycle counting indicator | Monthly/continuous |
| **Single** | LI01N | Individual bins | As needed |

### Flow

```
LX15 / LX16 / LX26 / LI01N (create doc) → LI04 (print sheet) → Count physical stock
  ↓
LI11N (enter count) → LX17 (list differences) → LI14 (recount if needed)
  ↓
LI20 (clear differences in WM) → LQUA adjusted
  ↓
LI21 (clear differences in IM) → MM doc created (711/712 MVT)
```

### WM PI vs MM PI

| Aspect | WM (LI01N) | MM (MI01) |
|--------|-----------|---------|
| **Scope** | Warehouse bins (LQUA detail) | Storage locations (MARD) |
| **Granularity** | By bin | By location |
| **Batch/Serial** | Batch per quant | Batch-level |

### Issue: "Count sheet shows zero system qty but WM has stock"

**Root Cause**: WM (LQUA) ≠ IM (MARD) — open TOs or uncleared differences in interim storage types
**Check**: LX23 (stock comparison IM/WM), LT22 (unconfirmed TOs), LS25 (interim bins)
**Fix**: Confirm or cancel open TOs (LT12/LT15), then clear remaining differences (LI21)

---

## 9. Decentralized WM

The warehouse runs in its own ERP instance, separate from the central ERP. Deliveries are sent to the warehouse system and confirmed back through IDocs (ALE). Bins, strategies and RF work as in central WM.

**When to use**: Warehouse must keep running independently of the central ERP (24h operation, high volume)
**When NOT to use**: Small sites without bin management → Lean WM (picking lists only, no quants)

**Config**: OMMP (Decentralized Warehouse Management), ALE distribution model

---

## 10. ECC WM → S/4HANA Migration

### Why WM Deprecated

**Classic WM is not the target architecture in S/4HANA**. The right to use it under the compatibility scope is limited:
- **S/4HANA on-premise**: the original end date was 2025-12-31; SAP announced a final transition period until the end of May 2026
- **S/4HANA under a cloud subscription contract (e.g. RISE)**: until the end of 2030
- Confirm the contract situation with SAP and check the current version of Notes 2269324 and 2577428

Alternatives:
- **EWM** (embedded in S/4HANA, or decentralized)
- **Stock Room Management** (simplified, basic movements)

SAP Notes: 2270211 (S4TWL - Warehouse Management (WM)), 2577428 (Road map for LE-WM in SAP S/4HANA), 2269324 (Compatibility Scope Matrix for SAP S/4HANA)

### Migration Options

| Option | Effort | Best For |
|--------|--------|----------|
| ECC WM → EWM | HIGH | Large, complex warehouses |
| ECC WM → Stock Room Mgmt | MEDIUM | Small, simple operations |
| Keep ECC dual-run | MEDIUM | Transition period |

### Key Differences (WM → EWM)

| ECC WM | S/4HANA EWM |
|--------|----------|
| Storage Type (T301) | Storage Type (own Customizing) |
| WM Movement Type | Warehouse Process Type |
| Transfer Order (LTAK) | Warehouse Task, bundled into Warehouse Orders |
| Putaway Strategy (F/I/L/C/B/P) | Putaway Rule (different config) |
| RF (LM00) | RF framework (/SCWM/RFUI) |
| Task & Resource Mgmt (LE-TRM), Yard Mgmt: separate components | Resource Mgmt, Yard Mgmt integrated; Labor Mgmt added |

**Recommendation**: Use EWM for S/4HANA (see `sap-ewm` skill). WM 1:1 not possible.

---

## 11. Korean Logistics (한국 현장)

### Typical Setup: Manufacturing / 3PL

**Warehouse tiers**:
- **생산창고** (production WH) ← factory GR
- **물류센터** (logistics center) ← distribution hub
- **반납창고** (return WH) ← defects

**필수 기능**:
- **바코드/RF 터미널**
- **팔레트 관리**: 식료품, 전자부품 (high-volume)
- **냉장/냉동**: Separate ST with capacity limits
- **선입선출 (FIFO) 강제**: 식품/의약품 — picking strategy FIFO (F) or shelf life (H) MUST be used

### Example: Korean Food Distribution WH

```
Warehouse "100" (plant 1000, sample values):
  ST 001 (rack, ambient) → Sec A1-A5 (fast-movers), Sec A6-A10 (slow)
  ST 002 (cold, 2-8°C) → Sec C1-C3 (yogurt, milk); frozen goods need their own storage type
  ST 003 (returns) → Sec R1 (defects, quarantine)

Putaway: I (addition), else L (next empty bin)
Picking: H (shelf life) or F (FIFO)
RF Terminal: handheld logged on through LM00
Inventory: Monthly cycle count (LX26)
```

---

## 12. Key References

**Primary Tables**:
- T300 / T301 / T302: Warehouse number / storage type / storage section
- T320: Assignment of plant + storage location to warehouse number
- LAGP: Storage bin
- LQUA: Quant
- LTBK / LTBP: Transfer requirement (header / items)
- LTAK: Transfer order (header)
- LTAP: Transfer order (items)

**Configuration T-codes**:
- LS01N / LS10: Storage bins (single / generate)
- OMM7: Storage types
- OMLY: Storage type search
- OMLR: Interface to Inventory Management
- OMLJ: WM movement types
- OMKX: Automatic transfer orders
- OMLK: Defaults for inventory

**Standard Response Format**: Issue → Root Cause → Check (T-code + table) → Fix → Prevention → SAP Note

---

**ECC Status**: follows ECC 6.0 maintenance (section 1) | **S/4HANA**: Use EWM skill

