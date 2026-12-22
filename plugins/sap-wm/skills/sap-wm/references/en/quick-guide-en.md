<!-- Claude-authored draft (community review welcome) -->

# sap-wm Quick Guide (English)

## 🔑 Environment Intake

Before SAP WM (Warehouse Management) work, confirm:

### 1. SAP release & support
- **ECC 6.0**: WM fully supported
- **S/4HANA**: WM is **deprecated** — forced transition to EWM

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
- Barcode label auto-print at GR → attach to bin
- RF terminal: warehouse team real-time pick/GI scan
- Network reliability: weak-WiFi zones may need offline mode

### Returns handling
- Process: customer return → GR → quality inspection → re-issue or scrap
- Separate return-zone bins, tracked in LX02
- High e-commerce return rate → efficient WM handling essential

## ⚠️ WM vs EWM & Transition

| Item | WM (ECC) | EWM (S/4HANA) |
|------|---------|--------------|
| Support | ✓ (ECC end-of-life ~2027) | ✓ (recommended) |
| Scalability | medium | high (multi-warehouse) |
| Barcode/RF | basic | advanced (DAS, mobile) |
| Mobile app | limited | full |
| Integration | MM/SD | MM/SD/TM full |

Transition: ECC+WM → S/4HANA+EWM recommended (6-12 month project, team retraining).

## Common Issues

| Symptom | Cause | Diagnose | Fix |
|---------|------|----------|-----|
| GR delay | bin error/allocation | LB10 (open TRs) | check bin stock/blocks, correct putaway strategy in Customizing |
| Missing GI | goods issue not posted | VL06G | confirm open picking TOs, then post collectively |
| Barcode error | RF battery/network | terminal log | check WiFi, charge |
| Stock mismatch | unconfirmed TOs | LX23 (IM vs WM), LX02 vs physical | confirm TOs, cycle count (LX26) |

## 📊 KPI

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
Option 1: keep ECC (until ~2027 EOL) — risk: no new tech
Option 2: S/4HANA + EWM (recommended) — 6-12 month project
```

## Related
- `../../SKILL.md` — full WM guide
- `docs/enterprise/wm-ewm-migration.md` — S/4HANA transition
- `references/img/wm-configuration.md` — IMG setup
