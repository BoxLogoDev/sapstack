<!-- Claude-authored draft (community review welcome) -->

# sap-wm Quick Guide (English)

## 🔑 Environment Intake

Before SAP WM (Warehouse Management) work, confirm:

### 1. SAP release & support
- **ECC 6.0**: WM supported (EhP 6-8: mainstream maintenance until end of 2027, optional extended until end of 2030)
- **S/4HANA**: WM (LE-WM) is not the target architecture and came only under the compatibility scope. Usage rights: on-premise until end of May 2026, cloud subscription contracts (e.g. RISE) until end of 2030. Alternatives: EWM or Stock Room Management

### 2. WM configuration mode
- **Standard WM**: stock managed per storage bin (quants), putaway/picking strategies
- **Lean WM**: no bin-level stock; transfer orders only as pick lists

### 3. Barcode/RF setup
- RF terminal usage
- Barcode printer & label policy
- Mobile network dependency

### 4. Logistics environment
- **E-commerce delivery**: B2C high daily volume
- **B2B distribution**: bulk GR/GI
- **Returns center**: returns + quality inspection

## 📚 Key T-codes & Roles

### Inbound
| T-code | Function |
|--------|------|
| **MIGO** | Goods receipt posting (creates the transfer requirement, TR) |
| **LT04** | Create putaway transfer order (TO) from TR |
| **LT12** | Confirm TO |
| **LT15** | Cancel TO |

Flow: MIGO with PO reference → TR → LT04 with bin suggestion → LT12 or RF confirm (bin stock updated).

### Storage
| T-code | Function |
|--------|------|
| **LX02** | Stock list |
| **LS24 / LS25** | Quants per material / per storage bin |

LX02: current stock per bin, incl. stock category (QI, blocked). Slow movers: LX14 (movement frequency).

### Outbound
| T-code | Function |
|--------|------|
| **LT03** | Create picking TO for delivery |
| **VL02N** | Post goods issue |
| **VL06G** | Deliveries due for goods issue |

Flow: delivery → LT03 picking TO (print with LT31) → pick + confirm TO (LT12 or RF) → VL02N goods issue → IM and FI stock decrement.

## 🌍 Locale Considerations

### Online DC daily operations
- Daily volume: large fulfillment centers
- Morning GR (MIGO) + picking prep (LT03) → afternoon picking + GI (VL02N) → evening carrier pickup + close

### Barcode/RF operations
- Barcode label print at GR (output must be configured) → attach to the goods; bin labels are printed separately
- RF terminal: warehouse team real-time pick/GI scan
- Network reliability: standard RF transactions work online only, so cover weak-WiFi zones

### Returns handling
- Process: customer return → GR → quality inspection → re-issue or scrap
- Separate return-zone bins, tracked in LX02
- High e-commerce return rate → efficient WM handling essential

## ⚠️ WM vs EWM & Transition

| Item | WM (ECC) | EWM (S/4HANA) |
|------|---------|--------------|
| Support | with ECC 6.0 (EhP 6-8: end of 2027, extended end of 2030) | ✓ (recommended) |
| Scalability | medium | high (high-volume, automated) |
| Barcode/RF | basic | configurable RF framework |
| Fiori apps | none | available |
| Integration | MM/SD/PP | delivery-based (MM/SD/PP/QM, TM) |

Transition: ECC+WM → S/4HANA+EWM recommended (process redesign, team retraining).

## Common Issues

| Symptom | Cause | Diagnose | Fix |
|---------|------|----------|-----|
| GR delay | bin error/allocation | LB10 (open TRs) | check bin stock/blocks, correct putaway strategy in Customizing |
| Missing GI | goods issue not posted | VL06G | confirm open picking TOs, then post collectively |
| Barcode error | RF battery/network | terminal log | check WiFi, charge |
| Stock mismatch | unconfirmed TOs | LX23 (IM vs WM), LX02 vs physical | confirm TOs, cycle count (LX26) |

## 📊 KPI (targets are examples)

- GR throughput (MIGO daily count)
- GI accuracy (VL02N error rate, target < 1%)
- Stock accuracy (LX02 vs physical, target < 0.5%)

## Process Flows (detail)

Inbound (MIGO → LT04 → LT12):
```
1. MIGO: enter GR (PO reference)
2. Input/scan GR qty → TR created
3. LT04: bin auto-suggest or manual
4. LT12: confirm TO → bin stock updated
```

Outbound (LT03 → LT12 → VL02N):
```
1. Delivery created from SO
2. LT03: picking TO (print or RF)
3. Warehouse: pick + scan → confirm TO (LT12 or RF)
4. VL02N: goods issue → IM and FI stock decrement
```

Daily ops:
```
Morning: GR (MIGO) + picking prep (LT03)
Afternoon: pick execution + GI (VL02N)
Evening: carrier pickup + close
```

S/4HANA transition:
```
Now: ECC 6.0 + WM
Option 1: keep ECC (EhP 6-8: mainstream until end of 2027, extended until end of 2030)
Option 2: S/4HANA + EWM (recommended) — duration depends on the warehouse
```

## Related
- `../../SKILL.md` — full WM guide
- `../../SKILL.md` section 10 — S/4HANA transition
- `../img/overview.md` — IMG setup
