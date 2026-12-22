---
name: sap-fi
description: >
  This skill handles all SAP FI (Financial Accounting) tasks including document
  posting errors, account determination, period and year-end closing, vendor and
  customer master data, reconciliation accounts, tax configuration, withholding tax,
  special G/L transactions (down payments, guarantees), GR/IR management, foreign
  currency valuation, and asset accounting. Use this skill whenever the user mentions
  FI, GL, AP, AR, AA, FB01, F-02, FB60, MIRO, F110, period close, year-end, tax code,
  special G/L, down payment, GR/IR, asset, depreciation, AFAB, clearing, or posting error.
allowed-tools: Read, Grep
---

## 1. Environment Intake Checklist

When any FI issue is reported, collect before answering:

- SAP Release (ECC 6.0 EhPx / S/4HANA 19xx/20xx/21xx/22xx/23xx)
- Deployment model (on-premise / RISE / Cloud PE)
- Fiscal year variant (calendar / non-calendar — which month start?)
- Error message number and T-code where it occurred
- Company code (user provides — never assume)

---

## 2. AP — Accounts Payable

Top issues with T-code + table-level diagnosis:

**Vendor invoice posting errors (FB60 / MIRO)**
- Tax code not assigned: check FTXP → tax procedure → company code assignment
- Tolerance exceeded: OMR6 → tolerance key per company code (amount / percentage)
- GR-based IV mismatch: PO item → invoice tab → GR-based IV flag vs. goods receipt qty

**Payment run (F110)**
- No items selected: check open item due date, payment method on vendor master (LFB1-ZWELS), house bank assigned
- House bank not determined: FBZP → bank determination → ranking order → house bank / account ID
- DME file not generated: DMEE → payment medium tree format assigned to payment method

**Withholding tax missing**
- Withholding tax type not assigned to company code
- SPRO → FI → Withholding Tax → Extended Withholding Tax → Company Code → Assign Withholding Tax Types
- Vendor master: withholding tax type / code maintained (XK03 → withholding tax data, table LFBW)

**Vendor master dual control**
- FK08 (single vendor) / FK09 (list) → confirm pending changes to sensitive fields
- Check: LFA1/LFB1 tables → field change log

**Reconciliation account cannot be posted directly**
- Root cause: LFB1-AKONT is a recon account (FS00 → recon account type = K)
- Fix: post to the vendor, not to the G/L account: FB60, or FB01 / F-43 with the vendor number and a vendor posting key (e.g. 31). The reconciliation account is then updated automatically

---

## 3. AR — Accounts Receivable

**Customer invoice**
- FB70 (FI direct) / VF01 (SD billing — preferred for SD-integrated flows)
- Dispute management: UDM_DISPUTE (S/4HANA FSCM)

**Dunning (F150)**
- Dunning procedure: FBMP → dunning levels, minimum amounts, interest
- Dunning area: company code → dunning area assignment
- Block from dunning: FD02 → correspondence tab → dunning block

**Credit management**
- ECC: FD32 → credit limit per credit control area
- S/4HANA FSCM: UKM_BP → credit segment → limit / rule-based check
- Blocked documents: VKM1 (list of blocked SD documents) → release in VKM3 (sales orders) / VKM5 (deliveries)

**Down payment process (AR)**
- Request: F-37 (Special G/L indicator F)
- Down payment: F-29 (post to Special G/L)
- Clear against invoice: F-39

---

## 4. GL — General Ledger

**Field status conflict (document entry)**
- Check two sources: field status group of the G/L account (assigned in FS00, defined in OBC4) + posting key (OB41)
- Rule: required + optional = required; suppressed + optional = suppressed; required + suppressed = error — align one of the two
- The G/L account group (OBD4) is not part of this: it controls the fields of the G/L master record in FS00

**Posting period control**
- OB52 → period variant → open/close periods per account type (A/D/K/M/S)
- Special periods 13–16: year-end audit / tax adjustment periods
- Assign variant to company code: OBY6

**Balance carryforward**
- ECC: F.16 (carry forward P&L to retained earnings account)
- S/4HANA: FAGLGVTR (Universal Journal carryforward)
- Can run at the start of the new year; it does not have to wait for the last closing entry. With New G/L and S/4HANA, later postings to the old year update the carried-forward balances, and the run can be repeated

**Foreign currency valuation**
- ECC: F.05 → per valuation method, G/L account selection
- S/4HANA: FAGL_FC_VAL → ledger-based, parallel currency support
- Valuation method config: OB59 → exchange rate type, valuation procedure; gain/loss accounts: OBA1

**Intercompany clearing**
- OBYA → due-to / due-from clearing accounts per company code pair
- Cross-company document: one header, postings in two company codes automatically

---

## 5. Special G/L Transactions (Universal)

| Type | Description | Vendor T-codes | Customer T-codes |
|------|-------------|----------------|------------------|
| F    | Down Payment Request (noted item) | F-47 | F-37 |
| A    | Down Payment (other indicators possible, e.g. for fixed assets) | F-48 | F-29 |
| —    | Down Payment Clearing | F-54 | F-39 |
| G    | Guarantee (statistical) | F-55 | F-38 |
| W    | Bills of Exchange | F-40 | F-36 |

Configuration check path:
- OBYR (vendor) / OBXR (customer) → alternative reconciliation accounts for down payments
- OBXT (vendor) / OBXY (customer) → alternative reconciliation accounts for other special G/L transactions
- T074U → Special G/L indicator properties (noted item / statistical / free offsetting); T074 → the accounts

---

## 6. Asset Accounting — FI-AA

**Asset master creation**
- AS01 (new asset) / AS91 (legacy data transfer with historical values)
- Asset class drives: depreciation key, useful life, G/L accounts (AO90)

**Asset postings**
- Acquisition: F-90 (external purchase) / MIGO 101+PO (goods receipt → capitalization)
- Transfer between assets: ABUMN (within same company code)
- Partial/full retirement: ABAVN (without revenue) / ABAON (with revenue)

**Depreciation run (AFAB)**
- ALWAYS run test mode first → review AFBP (depreciation posting log) for errors
- Run ended with errors: ECC → correct the cause, then AFAB with reason "Restart"; "Repeat" is for a period already posted whose values changed. S/4HANA has no reason for posting run: correct and execute AFAB again
- Depreciation key config: AFAMA → period control method → base value

**Year-end asset procedures**
- AJRW (ECC): fiscal year change → opens the new asset year. Not needed in S/4HANA: the balance carryforward (FAGLGVTR) opens it
- AJAB (ECC): year-end closing → prevents further postings to the closed year. S/4HANA 1909 and later: FAA_CMP

**S/4HANA difference**
- New Asset Accounting only (classic AA not supported)
- Parallel valuation: ledger approach (SAP recommendation for new implementations) or accounts approach — not a mix of both
- APC values stored in ACDOCA (Universal Journal) — not separate AA tables

---

## 7. GR/IR Account Management

Universal clearing process:

1. **MB5S** → analyze GR/IR balances → identify aged / mismatched items
2. **MR11** → automatic GR/IR clearing proposal (always simulate first — "test run")
3. Manual reversal: if a GR was posted in error and no invoice will come → cancel the GR (MIGO, movement type 102)
4. Month-end: if GR posted but no invoice yet → the liability is already in GR/IR, so do not accrue it again. Regroup the balance for the balance sheet with F.19

**S/4HANA**: Fiori apps Reconcile GR/IR Accounts (F3302) and Monitor GR/IR Account Reconciliation (F3303) support this work; MB5S stays available on-premise

---

## 8. Universal Month-End / Year-End Closing Sequence

| Step | Activity | T-code | ECC | S/4HANA |
|------|----------|--------|-----|---------|
| 1 | Close MM period | MMPV | ✓ | ✓ |
| 2 | AP aging review | S_ALR_87012078 | ✓ | ✓ |
| 3 | AR aging review | S_ALR_87012168 | ✓ | ✓ |
| 4 | GR/IR analysis | MB5S / MR11 | ✓ | ✓ (+ Fiori F3302) |
| 5 | Open item clearing (simulate) | F.13 | ✓ | ✓ |
| 6 | Open item clearing (actual) | F.13 | ✓ | ✓ |
| 7 | FC valuation | F.05 / FAGL_FC_VAL | F.05 | FAGL_FC_VAL |
| 8 | Intercompany recon | FBICR1 / FBICR3 | ✓ | ✓ |
| 9 | Accruals (reverse next period) | FBS1 → F.81 | ✓ | ✓ |
| 10 | Asset depreciation (test first) | AFAB | ✓ | ✓ |
| 11 | CO allocations | KSU5 / KSV5 | ✓ | ✓ |
| 12 | Financial statements | F.01 / S_ALR_87012284 | ✓ | ✓ |
| 13 | Balance carryforward (year-end) | F.16 / FAGLGVTR | F.16 | FAGLGVTR |

---

## 9. ECC vs S/4HANA Key Differences

| Topic | ECC | S/4HANA |
|-------|-----|---------|
| GL line item tables | BSEG + index tables (BSIS/BSAS, BSID/BSAD, BSIK/BSAK) | ACDOCA (Universal Journal); BKPF/BSEG are still written, the index tables are compatibility views |
| Asset Accounting | Classic AA or New AA | New Asset Accounting only |
| Credit management | FD32 | FSCM / UKM_BP |
| Dunning | F150 | F150 (same) |
| FC Valuation | F.05 | FAGL_FC_VAL |
| Balance carryforward | F.16 | FAGLGVTR |
| Material Ledger | Optional | Mandatory |
| Profit Center | EC-PCA or New G/L scenario | Part of the Universal Journal (ACDOCA) |
| GR/IR monitoring | MB5S | MB5S + Fiori F3302 / F3303 |

---

## 10. References

- `references/tcode-reference.md` — complete FI T-code list by area (AP / AR / GL / AA / Config / Reports)
- `references/closing-checklist.md` — printable month-end closing checklist with day-by-day breakdown
