<!-- Claude-authored draft (community review welcome) -->

# sap-ewm Quick Guide (English)

## 🔑 Environment Intake

Before SAP EWM (Extended Warehouse Management) work, confirm:

### 1. SAP platform & deployment
- **S/4HANA On-Premise**: embedded EWM since 1610, S/4HANA-based decentralized EWM from 1809 FPS
- **RISE (Private Cloud)**: EWM available, upgrades are scheduled by the customer
- **Cloud Public Edition**: different warehouse management scope (check the scope items)

### 2. EWM deployment architecture
- **Embedded**: same instance as S/4HANA 
- **Decentralized**: independent instance + RFC/ALE (independent operation or high volume)

### 3. DC scale & complexity
- Daily volume (inbound/outbound lines)
- Multi storage strategy (FIFO/LIFO), cross-dock, returns center
- MM/SD/TM integration depth

### 4. Locale requirements
- **E-commerce**: same/next-day delivery → automated picking/sorting
- **Regulation**: shipping-address protection, e-proof-of-delivery (carrier integration)
- **Operations**: night/24h operation → system stability critical

## 📚 Key T-codes & Roles

### Monitoring
| T-code | Function |
|--------|------|
| **/SCWM/MON** | Integrated monitoring dashboard |
| **/SCWM/LS03** | Display storage bin |

### Inbound
| T-code | Function |
|--------|------|
| **/SCWM/PRDI** | Maintain inbound delivery, post goods receipt |
| **/SCWM/TODLV_I** | Create putaway warehouse tasks |
| **/SCWM/TO_CONF** | Confirm warehouse task (desktop) |

Flow: MM PO → inbound delivery → EWM (/SCWM/PRDI) → scan + QC → /SCWM/TODLV_I auto-bin → RF confirm.

### Outbound
| T-code | Function |
|--------|------|
| **/SCWM/WAVE** | Wave planning & execution |
| **/SCWM/TODLV_O** | Create picking warehouse tasks (without wave) |
| **/SCWM/PACK** | Packing & label |
| **/SCWM/PRDO** | Outbound delivery order, post goods issue |

Flow: SD SO → outbound delivery → EWM → /SCWM/WAVE grouping → /SCWM/RFUI (barcode) → /SCWM/PACK packing → /SCWM/PRDO goods issue → carrier proof-of-delivery.

### RF / Mobile
| T-code | Function |
|--------|------|
| **/SCWM/RFUI** | RF terminal basic |
| **/SCWM/RSRC** | Maintain resources (users, forklifts) for RF |

### Settlement / Interface
| T-code | Function |
|--------|------|
| **/SCWM/PI_CREATE, /SCWM/PI_PROCESS** | Physical inventory (create / process) |
| **/SCWM/TU** | Transportation unit (loading, TM link) |
| **VLPOD** | Proof of delivery (ERP delivery) |

## 🌍 Locale Considerations

### Online fulfillment-center daily ops (sample figures)
- Morning (06-12): inbound focus — /SCWM/PRDI + /SCWM/TODLV_I (target: receipt→bin < 2h)
- Midday (12-17): picking focus — /SCWM/WAVE split into 3-4 waves, parallel /SCWM/RFUI + /SCWM/PACK (300-500 lines/h)
- Evening (17-22): carrier pickup — /SCWM/PRDO + VLPOD (proof-of-delivery API → customer tracking)

### Automation integration
- Sorter, conveyor, AS/RS: Material Flow System (PLC connection) or a WCS interface

### Returns center
- /SCWM/PRDI (separate return-zone bin) → QC → re-issue or scrap
- High e-commerce return rate → dedicated tracking essential

### Address privacy
- Protect the shipping address; give picking roles no access to it
- Purge addresses after retention period

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| Pros | simple, no master data replication | high throughput, independent, scalable |
| Cons | shares resources and downtime with ERP | complex config, interface monitoring |
| Recommend | warehouse can run with the ERP | 24h operation, several ERPs, high volume (decide by sizing) |

Reference arch: S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data) → EWM (Decentralized) → API/EDI → TM → Sorter/RF/carrier.

## Common Issues

| Symptom | Cause | Diagnose | Fix |
|---------|------|----------|-----|
| Picking delay (wave backlog) | bin shortage / item placement | /SCWM/MON | check replenishment (/SCWM/REPL) and storage type search |
| Proof-of-delivery not linked | goods issue not posted / carrier API | /SCWM/PRDO, VLPOD | check carrier API |
| RF error (goods not found) | scan data mismatch | RF log | recheck barcode |
| Stock mismatch | unconfirmed GR/GI | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | post open GR/GI, cycle count |
| Performance degradation | volume > capacity | /SCWM/MON, ST03N | adjust wave size / scale |

## 📊 KPI (targets are examples)

- Inbound throughput (100-200/h)
- Picking accuracy (/SCWM/MON error < 0.5%)
- Delivery time (order created → waybill printed < 30 min)
- Stock accuracy (> 99.5%)
- System availability (99.9% SLA)

## Process Flows (detail)

Inbound:
```
MM PO → inbound delivery → distributed to EWM
/SCWM/PRDI: check inbound delivery, post goods receipt
scan + QC → return instruction if abnormal
/SCWM/TODLV_I: auto bin allocation → RF confirm
```

Outbound:
```
SD SO → outbound delivery → distributed to EWM
/SCWM/WAVE: group orders into 3-4 waves
/SCWM/RFUI: pick (barcode) → RF scan confirm
/SCWM/PACK packing → /SCWM/PRDO goods issue → carrier PoD
```

RF work:
```
1. Login → select work type (inbound / picking / packing)
2. Scan product barcode or enter location
3. System compares expected qty → confirm or warn
4. Confirm: RF button → instant server update
```

Daily ops:
```
06-12 Inbound: /SCWM/PRDI + /SCWM/TODLV_I
12-17 Picking: /SCWM/WAVE + /SCWM/RFUI + /SCWM/PACK
17-22 Shipping: /SCWM/PRDO + VLPOD carrier pickup
```

Reference architecture:
```
S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data)
  → EWM (Decentralized) → API/EDI
  → TM → Sorter / RF / carrier system
```

Returns:
```
Customer return → /SCWM/PRDI (return-zone bin)
QC → good: re-issue / defect: scrap or return
Track in /SCWM/MON; purge address after retention
```

## Related
- `../../SKILL.md` — full EWM guide
- `../img/overview.md` — IMG setup
- `../best-practices/operational.md` — operations guide
