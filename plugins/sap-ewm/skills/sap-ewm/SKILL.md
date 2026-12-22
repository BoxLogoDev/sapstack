---
name: sap-ewm
description: >
  This skill handles SAP EWM (Extended Warehouse Management — S/4HANA modern replacement) including 
  Warehouse Process Types, Warehouse Order (/SCWM/MON), Inbound/Outbound Processing, Wave Management 
  (/SCWM/WAVE), Packing (/SCWM/PACK), RF Framework (/SCWM/RFUI), Physical Inventory (/SCWM/PI_PROCESS), 
  Resource Management, Yard Management, Labor Management, and EWM-TM Integration. Covers Embedded EWM 
  (S/4HANA on-premise/RISE) and Decentralized EWM.
  Use when user mentions EWM, 확장창고관리, extended warehouse, warehouse order, 창고오더, 
  wave, 파도, packing, 패킹, RF, 핸드헬드, putaway strategy, 적치전략, yard management, 야드관리, 
  embedded EWM, decentralized EWM, /SCWM, 웹 기반 작업자, 리소스 관리, 라벨 프린팅.
allowed-tools: Read, Grep
---

## 1. Environment Intake (Critical)

**Platform**: This skill targets EWM on S/4HANA. The older SAP EWM 9.x runs on NetWeaver/SCM and can still be found connected to ECC.
- **Embedded EWM**: Integrated in same S/4HANA instance (since 1610)
- **Decentralized EWM**: Separate EWM system connected to one or more ERP systems (S/4HANA-based from 1809 FPS)

**Questions to ask user**:
1. Embedded or Decentralized EWM?
2. S/4HANA release (e.g. 1909, 2020, 2021, 2022, 2023) or EWM 9.x?
3. Warehouse network complexity? (single, multi-plant, 3PL outsourced?)
4. RF capability? (web-based, native app, mobile device?)
5. Current pain point: inbound process, picking speed, wave management, resource allocation, yard?

---

## 2. EWM Architecture (Embedded vs Decentralized)

### Embedded EWM (typical)

Single S/4HANA instance runs both FI/MM/SD **and** warehouse operations.

| Component | Table Prefix | Purpose |
|-----------|--------|---------|
| **Warehouse Master** | /SCWM/T300, /SCWM/LAGP | Warehouse numbers, storage bins |
| **Inbound Delivery** | /SCDL/DB_PROCH_I | ASN → goods receipt → putaway |
| **Outbound Delivery Order** | /SCDL/DB_PROCH_O | Sales delivery → picking → packing → ship |
| **Warehouse Task / Order** | /SCWM/ORDIM_O, /SCWM/ORDIM_C, /SCWM/WHO | Movement instructions (open tasks, confirmed tasks, orders) |
| **Quant** | /SCWM/QUAN | Stock holder (replaces LQUA from WM) |
| **Resource** | /SCWM/RSRC | Users and equipment that execute warehouse orders |

**Data flow**:
```
MM/SD delivery (LIKP/LIPS) → EWM delivery → Warehouse Task, bundled into Warehouse Order
  ↓
RF/desktop worker executes → Confirmation
  ↓
Post goods receipt/issue in EWM → delivery and material document updated in MM/SD
```

### Decentralized EWM (complex networks)

Separate EWM system (own database; S/4HANA-based or EWM 9.x) manages warehouse. Multiple plants connect.

**Use when**: 
- 3PL outsourced warehouse (external operator)
- Multi-region distribution (each region own WH system)
- Existing legacy warehouse system to preserve

**Challenge**: Master data goes through ALE/IDoc or DRF, deliveries and stock changes through queued RFC — both need monitoring (SMQ1/SMQ2, WE02)

---

## 3. Warehouse Structure & Master Data

### Warehouse Configuration (SPRO → SCM Extended Warehouse Management → Extended Warehouse Management)

| Entity | Maintained in | Definition | Table |
|--------|--------|------------|-------|
| **Warehouse Number** | SPRO → Master Data | Top container | /SCWM/T300 |
| **Storage Type** | SPRO → Master Data | Physical or logical zone (rack, floor, GR zone, work center) | /SCWM/T301 |
| **Storage Section** | SPRO → Master Data | Sub-area of a storage type | /SCWM/T302 |
| **Storage Bin** | /SCWM/LS01 (create), /SCWM/LS03 (display) | Individual location | /SCWM/LAGP |
| **Warehouse Process Type** | SPRO → Cross-Process Settings → Warehouse Task | Controls a movement (putaway, picking, count) | /SCWM/T333 |
| **Resource** | /SCWM/RSRC | User or equipment | /SCWM/RSRC |

### Key Difference from WM

| Aspect | ECC WM | S/4HANA EWM |
|--------|--------|-----------|
| **Bin address** | Up to 10 chars, unique per storage type | Up to 18 chars, unique per warehouse number |
| **Stock attributes** | Batch, stock category, special stock, shelf-life date | Additionally owner, party entitled to dispose, stock type; stock also on resources and in HUs |
| **Resource mgmt** | Separate component (LE-TRM) | Built-in (users, equipment, queues) |
| **Yard mgmt** | Separate component | Built-in (checkpoint, doors, yard bins) |
| **Wave picking** | Waves of deliveries (LE) | Waves of delivery items with templates |
| **RF** | LM00 | RF framework (/SCWM/RFUI) |
| **Integration** | TR/TO, linked to material document or delivery | Delivery-based (warehouse request) |

---

## 4. Inbound Processing (Goods Receipt → Putaway)

### Complete Flow

```
1. Purchase Order (ME21N) confirmed
2. ASN (Advanced Ship Notice) sent by vendor
   - Optional but recommended (goods receipt can be prepared before arrival)
3. Create Inbound Delivery in ERP (VL31N, or from the ASN) → distributed to EWM
4. Goods arrive → check the inbound delivery in EWM (/SCWM/PRDI)
   - Optional: truck check-in at the checkpoint (/SCWM/CICO)
5. RF worker scans items, verifies quantity/quality
   - If quality inspection is active: inspection document (/SCWM/QIDPR), result and count (/SCWM/QINSP)
6. Post goods receipt (/SCWM/GR or /SCWM/PRDI) → stock in the GR zone
7. Putaway warehouse tasks created (automatic or /SCWM/TODLV_I)
8. RF worker confirms putaway (/SCWM/RFUI, desktop: /SCWM/TO_CONF)
9. Stock available for picking
```

### Key Transactions

| T-code | Function | Audience |
|--------|----------|----------|
| **/SCWM/IDN** | Inbound delivery notification | Planner (exception) |
| **/SCWM/PRDI** | Maintain inbound delivery | Planner (daily monitoring) |
| **/SCWM/GR** | Physical goods receipt | Receiving |
| **/SCWM/TODLV_I** | Create putaway tasks for inbound delivery | Receiving |
| **/SCWM/MON** | Warehouse Management Monitor (all documents) | Supervisor |
| **/SCWM/QINSP** | Quality inspection and count | QC (if inspection needed) |

### Tables

**Inbound Delivery** (/SCDL/DB_PROCH_I header):
- **DOCNO**: Inbound delivery number
- Progress (goods receipt, putaway, completion) is kept as status types on the delivery → read it in /SCWM/PRDI

**Warehouse Task** (/SCWM/ORDIM_*):
- /SCWM/ORDIM_O (open tasks), /SCWM/ORDIM_C (confirmed tasks)
- Movement purpose comes from the warehouse process type (putaway, stock removal, internal, count)

### Putaway Strategy

Unlike WM (strategy per storage type), EWM combines **storage type search** with a **putaway rule** per storage type (BAdIs available for custom logic).

**Standard putaway logic**:
1. **Fixed bin**: Fast pick areas (bin assigned in the EWM warehouse product data, not in the ERP material master)
2. **Slotting**: /SCWM/SLOT determines putaway control data (storage type search, section, bin type) from product data (demand, size)
3. **Addition to existing stock**: Add to a bin that already holds the product if capacity allows
4. **Empty bin**: Next empty bin in the sort sequence
5. **Bulk / pallet / general storage, near fixed picking bin**: per storage type

FIFO, LIFO and shelf-life sequence belong to the **stock removal rule** (Goods Issue Process → Strategies), not to putaway.

**Configuration**: SPRO → SCM Extended Warehouse Management → Extended Warehouse Management → Goods Receipt Process → Strategies

### Issue: "Goods received but not moving to putaway"

**Root Cause**: Putaway warehouse tasks not created, or stock still in quality inspection
**Check**: 
- /SCWM/PRDI → goods receipt status and putaway status of the delivery
- /SCWM/MON → open warehouse tasks for the inbound delivery?
- /SCWM/QINSP → inspection still open? If yes, QC must decide

**Fix**:
1. /SCWM/TODLV_I → create putaway tasks manually (the log shows why a bin was not found)
2. /SCWM/QINSP → enter the inspection result if ready
3. /SCWM/MON → monitor RF execution (worker must scan & confirm)

---

## 5. Outbound Processing (Picking → Packing → Shipping)

### Complete Flow

```
1. Sales Order (VA01) created
2. Outbound Delivery (VL01N) created → outbound delivery order in EWM (/SCWM/PRDO)
3. Picking wave created and released (/SCWM/WAVE) → warehouse tasks and orders created
   - Without a wave: /SCWM/TODLV_O
   - Consolidation: group multiple orders for multi-pick (efficiency)
4. RF worker picks items per warehouse order (pick + confirm)
   - Staging area: items held until all picks complete
5. Packing at the work center (/SCWM/PACK)
   - Box/pallet assignment
   - Weight/dimension verification
   - Handling Unit (HU) creation
6. Shipping label printed (barcode, address)
7. Post Goods Issue (/SCWM/PRDO) → ERP delivery and inventory updated
8. Billing document created in ERP (VF01)
```

### Wave Management (/SCWM/WAVE)

**Purpose**: Group multiple outbound orders into a single picking wave.

**Common grouping approaches**:
- **Consolidation wave**: Multiple customers, same delivery date → Multi-pick efficiency
- **Zone-based wave**: All items in zone 1, then zone 2 (minimize RF movement)
- **Batch wave**: Time-based (e.g., all orders between 08:00–10:00)
- **Route-based wave**: Group by customer route (if using TM — Transportation Mgmt)

**Configuration**: Wave templates (cutoff and release times, release method) are maintained as EWM master data; wave types and capacity profiles in SPRO → Goods Issue Process → Wave Management

### Packing (/SCWM/PACK)

**Handling Unit (HU)** = container (box, pallet, carton)

| Task | T-code | Function |
|------|--------|----------|
| **Create HU, pack items** | /SCWM/PACK | Work center: choose packaging material, pack or repack items |
| **Print HU label** | /SCWM/PRHU6 | Condition records that trigger HU label printing |
| **Verify HU** | /SCWM/PACK | Weight check at the work center (label vs actual) |
| **Move / stage HU** | /SCWM/ADHU | Create warehouse task to move the HU to the staging area |

**HU structure**:
```
Outbound Order (SO line items)
  ↓
Warehouse Order (pick tasks)
  ↓
Handling Unit (container)
  ├─ Item 1 (qty X)
  ├─ Item 2 (qty Y)
  └─ Item 3 (qty Z)
```

**Label printing**: Integrated with label printer (ZPL format typical)

### Issue: "Picking complete but delivery not ready to ship"

**Root Cause**: Packing not completed, or HU weight verification failed
**Check**: 
- /SCWM/PACK → all items packed into HU? Weight plausible?
- /SCWM/PRDO → status of the delivery: picking, packing, goods issue
- /SCWM/MON → open warehouse tasks left for the delivery?

**Fix**:
1. /SCWM/PACK → pack remaining items, correct weights
2. /SCWM/ADHU → move HU to shipping staging
3. /SCWM/PRDO → post goods issue (ERP updated, available for billing)

---

## 6. RF Framework (/SCWM/RFUI)

EWM uses a configurable **RF framework**. Screens run on browser devices through ITSmobile, on character-based devices through SAPConsole, or in SAP GUI.

### Key Differences

| Feature | EWM RF | WM RF (LM00) |
|---------|--------|------------|
| **Screens** | Logical transactions and steps, changeable in Customizing | Fixed dynpros, changed through user exits/variants |
| **Menus** | RF Menu Manager, per profile | Menu per user (LRFMD) |
| **Work assignment** | Queues and resource groups | Queues |
| **Devices** | ITSmobile, SAPConsole, SAP GUI | ITSmobile, SAPConsole, SAP GUI |
| **Offline mode** | Not in the standard RF transactions | Not in the standard RF transactions |

### RF Transaction Types

| T-code / Menu | Function | Worker Input |
|---|---|---|
| **/SCWM/RFUI** | RF logon (entry point) | Warehouse, resource, presentation device |
| **Putaway RF** | Receive bin location, scan, confirm | Scan item barcode → bin location |
| **Picking RF** | Pick items per order, scan confirms | Scan item → qty → confirm |
| **Packing RF** | Scan items into HU, verify weight | Scan item → HU ID → confirm |
| **Counting RF** | Physical inventory entry | Scan location → bin → qty |
| **Cycle count** | Continuous mini-inventories | Workers scan, system compares |

### Configuration

**RF Customizing** (SPRO → Extended Warehouse Management → Mobile Data Entry; resources in /SCWM/RSRC):
- **Verification control**: Which fields (bin, product, HU, quantity) must be scanned
- **RF menu and personalization profile**: Which RF transactions available per worker role
- **Queues and resource groups**: Automatic (system-guided) vs manual selection

### Issue: "RF worker can't see assigned task"

**Root Cause**: Task not assigned to worker's queue, or authorization blocked
**Check**:
- /SCWM/MON → filter by worker → any tasks pending?
- /SCWM/RSRC → resource type, resource group and assigned queue correct?
- /SCWM/RFUI → worker logged in? Correct warehouse assignment?

**Fix**:
1. /SCWM/MON → manually assign task to worker (if system assignment failed)
2. /SCWM/RSRC → correct resource group or queue; missing RF menu entries → RF menu Customizing or role (PFCG)
3. /SCWM/RFUI → worker re-login (clears cache)

---

## 7. Physical Inventory in EWM (/SCWM/PI_CREATE, /SCWM/PI_PROCESS)

EWM inventory leverages quant-level detail (batch, serial, shelf-life).

### Cycle Counting (Standard)

```
1. /SCWM/PI_CREATE → Define scope (bins or products), create PI documents
2. /SCWM/PI_PROCESS → Activate documents, print count sheets
3. Count quantities → RF (/SCWM/RFUI) or /SCWM/PI_COUNT
4. /SCWM/PI_PROCESS → Post the counted documents (EWM stock updated)
5. /SCWM/DIFF_ANALYZER → Check differences, post them to ERP (generates MM doc)
```

### Continuous Inventory

Counting is spread over the year. Counts can also be triggered during daily work, e.g., a low-stock or zero-stock check when a picker empties a bin.

**Activation**: SPRO → Extended Warehouse Management → Internal Warehouse Processes → Physical Inventory (procedures per warehouse number)

### Key Difference: EWM PI vs WM PI

| Aspect | EWM | WM |
|--------|-----|-----|
| **Scope** | Bin-specific or product-specific documents | Bin-specific (quants) |
| **Handling units** | Counted with their contents, nested HUs possible | Storage units |
| **Posting** | Post in EWM, then to ERP with the Difference Analyzer | LI20 (WM), then LI21 (IM) |

### Issue: "PI shows significant variance, batch split across bins"

**Root Cause**: Multiple putaway rules scattered same batch (inefficient consolidation)
**Check**:
- /SCWM/MON → physical stock by product and batch → count bins
- /SCWM/DIFF_ANALYZER → check differences by product/batch

**Fix**:
1. Consolidate the batch into one bin with a manual internal warehouse task
2. Update putaway rule to consolidate same batch
3. Re-run cycle count

---

## 8. Resource Management (Workers, Equipment, Labor)

EWM includes resource management and **Labor Management** (workload, engineered labor standards). In WM, resource management was the separate LE-TRM component.

### Resource Types

| Resource | T-code | Purpose |
|----------|--------|---------|
| **Worker** | /SCWM/RSRC | User logged on as a resource |
| **Equipment** | /SCWM/RSRC | Forklift, pallet jack (resource type: speed, HU types) |
| **Resource group / queue** | SPRO | Worker specialization (only pick from Zone A) |
| **Door** | EWM master data | Dock assignment (inbound/outbound) |

### Labor Management

Track actual vs planned labor hours.

**Use cases**:
- Forecast labor need (peak season vs normal)
- Monitor productivity (items per worker per hour)
- Adjust task assignment (prioritize fast-movers to experienced workers)

### Yard Management

**Vehicles in queue** for loading/unloading.

| Event | T-code | Action |
|-------|--------|--------|
| Vehicle arrives | /SCWM/CICO | Checkpoint check-in |
| Move to door / parking space | /SCWM/YMOVE | Create warehouse task in the yard |
| Loading / unloading | /SCWM/TU | Process the transportation unit (HU assignment, goods issue) |
| Vehicle departs | /SCWM/CICO | Checkpoint check-out |

---

## 9. EWM-TM Integration (Warehouse → Transportation)

**TM** (Transportation Management) optimizes shipping routes & consolidates shipments.

### Data Flow

```
Warehouse (EWM)
  ↓
Create Shipment (Handling Units ready)
  ↓
TM: Carrier assignment, route optimization
  ↓
Dock schedule assignment
  ↓
Freight booking, label printing
  ↓
Handoff to carrier (EDI or carrier interface)
```

### Key T-codes (EWM side)

| T-code | Function |
|--------|----------|
| **/SCWM/TU** | Transportation unit (loading, goods issue for the truck) |
| **/SCWM/PRDO** | Outbound delivery order (assigned to the TU) |
| **/SCWM/CICO** | Arrival at / departure from checkpoint |

Freight orders are planned and tracked on the TM side (Freight Order Management).

---

## 10. Embedded EWM vs Decentralized EWM vs WM

### Deployment Comparison

| Aspect | Embedded EWM | Decentralized EWM | ECC WM |
|--------|---|---|---|
| **Platform** | S/4HANA (same instance) | Separate system (S/4HANA-based, or EWM 9.x) | ECC 6.0 (S/4HANA only under the compatibility scope) |
| **Scope** | One or more warehouses | One or more warehouses, one or more ERP systems | One or more warehouses |
| **Integration** | Same system, no master data replication | qRFC for deliveries, ALE/DRF for master data | TR/TO in the same system |
| **Complexity** | HIGH (learning curve) | VERY HIGH (sync complexity) | MEDIUM |
| **Maintenance** | With S/4HANA | With its own system release | With ECC 6.0: EhP 6-8 until end of 2027, optional extended until end of 2030 |
| **RF** | /SCWM/RFUI | /SCWM/RFUI | LM00 |
| **Resource mgmt** | Built-in | Built-in | LE-TRM (separate) |
| **Best for** | Manufacturing, distribution | 3PL, multi-region networks | Legacy (sunset) |

---

## 11. ECC WM → S/4HANA EWM Migration

### Pre-Migration Checklist (12 months before cutover)

- [ ] Document warehouse structure (zones, bins, resources, capacity)
- [ ] Audit WM customizations (ABAP exits, reports) → map to EWM equivalents
- [ ] Plan RF terminal strategy (ITSmobile or SAPConsole, device selection)
- [ ] Prepare data migration (quants, batch/serial records)
- [ ] Design putaway/picking rules in EWM (NOT 1:1 from WM)
- [ ] Identify process changes (wave templates, warehouse order creation, yard management)
- [ ] Budget for retraining (WM staff → EWM operators)

### Key Warnings

**Process redesign required**:
- WM: TR → TO → manual override common
- EWM: Warehouse Orders auto-created, wave consolidation expected

**RF retraining**:
- WM: LM00 menus and screens
- EWM: /SCWM/RFUI menus, screens and exception codes are different, even on the same devices

**Custom code**:
- WM programs using LQUA, LTAK, LTAP must rewrite for /SCWM/* tables
- Custom code calling WM function modules (e.g., L_TO_CREATE_SINGLE, L_TO_CONFIRM) has no 1:1 EWM equivalent

**Fallback plan**:
- Parallel run 1-2 months only with separate warehouses (one warehouse cannot be managed in WM and EWM at the same time)
- Cutover date: freeze WM, go-live EWM
- Rollback: define the point of no return; after goods movements in EWM a simple switch back is not possible

---

## 12. Korean Logistics Context (한국 현장)

### Typical EWM Setup: Korean E-commerce / 3PL

**Warehouse automation**:
1. **Automated Sortation System (Sorter)**: Integrates with EWM picking
2. **Conveyor belt**: Item movement between zones (putaway, pick, pack)
3. **Barcode/RFID**: Universal (all items labeled before warehouse entry)
4. **RF+Web hybrid**: Handheld RF + work center screens

### Example: Korean Fulfillment Center

```
Warehouse "WH01" (Fulfillment Center, sample values):

Inbound Zone (receipt):
  ├─ Gate 1, 2, 3 (truck dock)
  ├─ QC area (damage inspection)
  └─ Sort carousel → zones A, B, C

Storage Zones:
  ├─ Zone A (fast movers, high-velocity items)
  ├─ Zone B (medium velocity)
  └─ Zone C (slow movers, bulky items)

Picking Zone:
  ├─ Wave 1 (08:00–11:00) → multi-pick consolidation
  ├─ Wave 2 (11:00–14:00) → same
  └─ Wave 3 (14:00–17:00) → same

Packing Zone:
  ├─ Manual packing (small items)
  ├─ Automated wrapper (large items)
  └─ Label printer → Shipping dock

Resource:
  ├─ 100 RF workers (morning shift)
  ├─ 10 Sorter operators
  └─ 5 QC inspectors

Integration:
  ├─ Inbound: Vendor ASN → EWM → Sorter
  ├─ Outbound: Sales Order → EWM Wave → Sorter → Packing → TM
  └─ Reporting: Real-time KPI (items/hour, accuracy%, variance%)
```

**한국 현장 고려사항**:
- **개인정보보호 (개인정보보호법)**: 배송지는 개인정보 → 접근 권한 최소화, 전송 구간 보호, 보유 기간 후 파기 (암호화 대상 항목은 현행 고시로 확인)
- **택배 추적**: TM 연동으로 고객에게 실시간 배송 상태 제공
- **아이템 추적성 (Traceability)**: 배송 시 각 item barcode 스캔 권장 (분실 방지)
- **반품/교환**: 별도 반품센터 with separate EWM warehouse (same instance, different warehouse)

---

## 13. Standard Response Format

For EWM questions, use **Quick Advisory** mode:

**Format**: Issue → Root Cause → Check (/SCWM T-code + table) → Fix → Prevention → Related

**Example**:

> **Issue**: "No putaway task shown on the RF device"
>
> **Root Cause**: Goods receipt not posted, putaway tasks not created, OR stock still in quality inspection
>
> **Check**:
> - /SCWM/MON → filter warehouse + status = putaway pending
> - /SCWM/PRDI → goods receipt and putaway status of the delivery
> - /SCWM/QINSP → inspection still open?
>
> **Fix**:
> 1. /SCWM/QINSP → QC enters the inspection result
> 2. /SCWM/TODLV_I → create putaway tasks manually (if auto-creation disabled)
> 3. /SCWM/MON → monitor RF execution (worker must scan & confirm)
>
> **Prevention**: Enable automatic warehouse task creation at goods receipt for the relevant warehouse process type
>
> **Related**: See section 4 (Inbound Processing) for full workflow.

---

## 14. Key References

**Primary Tables**:
- /SCWM/T300: Warehouse number
- /SCWM/T301: Storage type
- /SCWM/T333: Warehouse process type
- /SCWM/LAGP: Storage bin
- /SCWM/QUAN: Quant (batch, stock type, shelf-life)
- /SCWM/ORDIM_O, /SCWM/ORDIM_C: Open / confirmed warehouse tasks
- /SCWM/WHO: Warehouse order header
- /SCDL/DB_PROCH_I, /SCDL/DB_PROCH_O: Inbound / outbound delivery header

**Key T-codes** (Monitoring / Execution):
- /SCWM/MON: Warehouse Management Monitor (central dashboard)
- /SCWM/PRDI, /SCWM/PRDO: Inbound delivery / outbound delivery order
- /SCWM/WAVE: Wave management (picking)
- /SCWM/RFUI: RF terminal (worker entry point)
- /SCWM/PACK: Packing execution
- /SCWM/PI_CREATE, /SCWM/PI_PROCESS: Physical inventory
- /SCWM/CICO, /SCWM/YMOVE, /SCWM/TU: Yard management
- /SCWM/ERP_STOCKCHECK: Stock comparison with ERP

**Configuration Paths** (below SPRO → SCM Extended Warehouse Management → Extended Warehouse Management):
- Master Data → Define Storage Type
- Goods Receipt Process → Strategies (storage type search, putaway rules)
- Goods Issue Process → Strategies / Wave Management
- Cross-Process Settings → Warehouse Task → Define Warehouse Process Type
- Mobile Data Entry → Radio Frequency (RF) Framework, RF Menu Manager, Verification Control

**SAP Resources**:
- SAP Help Portal: help.sap.com (EWM 2020+)
- Note 2270211: S4TWL - Warehouse Management (WM)
- Note 2577428: Road map for LE-WM in SAP S/4HANA
- EWM release information: search SAP for Me with component SCM-EWM and your release

---

## 15. Troubleshooting Quick Links

| Issue | T-code | Likely Cause | Fix |
|-------|--------|---|---|
| Task not visible in RF | /SCWM/MON | Task not assigned to resource | Manually assign in /SCWM/MON |
| Picking qty mismatch | /SCWM/MON | Batch split, insufficient qty | Consolidate stock via transfer |
| HU weight rejected | /SCWM/PACK | Weight variance above the configured tolerance | Override if acceptable, or recount |
| Inbound stuck in QC | /SCWM/QINSP | Inspection not completed | QC enters result |
| Wave not triggering | /SCWM/WAVE | No wave template found, or automatic release off | Check wave template and assignment, release manually |
| RF disconnects, task lost | /SCWM/MON | Session lost, order still assigned to the resource | Log on again (/SCWM/RFUI) and recover, or unassign the order in the monitor |

---

**Platform**: S/4HANA (embedded or decentralized) | **ECC WM**: See sap-wm skill

