---
name: sap-tr
description: >
  This skill handles SAP Treasury and Cash Management including liquidity
  forecasting, cash position reporting, bank statement processing, payment runs,
  house bank configuration, and treasury instruments. Use when user mentions
  TR, treasury, FF7A, FF7B, liquidity, cash position, FDSB, FDSR, FLQITEM, bank statement,
  MT940, FEBP, F110, house bank, FI12, payment method, DME, FLQC10, BCM,
  bank account management, One Exposure, cash forecast, planning level,
  check management, FCHI, bank communication.
allowed-tools: Read, Grep
---

## 1. Environment Detection

Ask before answering:

```
□ Classic Cash Management (ECC) or
  S/4HANA Cash Management (One Exposure from Operations)?
□ In S/4HANA: Basic Cash Management or the full (separately licensed) scope?
□ Bank Communication Management (BCM) active?
□ Transaction Manager (TRM) activated? (money market / FX / derivatives)
□ Which SAP release? (impacts available tools significantly)
□ Bank statement format: MT940 / BAI2 / CAMT.053 / proprietary?
```

---

## 2. Liquidity Forecast Troubleshooting

### FF7A / FF7B Missing Items

**Step 1 — Check planning level assignment**
- Planning levels are defined in table T036
- Bank and bank clearing G/L accounts: planning level in the account master (SKB1-FDLEV, FS00) → cash position (FF7A)
- Customers / vendors: planning group in the master record (KNB1-FDGRV / LFB1-FDGRV, table T035) → liquidity forecast (FF7B)

**Step 2 — Check the data behind the report**
- Document line: BSEG-FDLEV (level), BSEG-FDGRP (group), BSEG-FDTAG (planning date) must be filled
- Totals: SE16N → FDSB (G/L accounts) / FDSR (planning groups); memo records: FDES
- If totals exist but are not shown → grouping / display filter issue. If they are missing → master data was maintained after posting, or cash management is not active for the company code

**Step 3 — Rebuild the data**
- FDFD (Cash Management Implementation Tool) → rebuild the cash management data after a planning level or planning group change
- Test in a non-production system first and avoid running it while postings are in progress

**Do not mix up with Liquidity Planner**: FLQITEM, FLQC1 (liquidity items) and FLQC10 (regenerate flow data) belong to Liquidity Planner (actual cash flow by liquidity item). They do not feed FF7A / FF7B.

### Planning Level Strategy

| Level Type | Description | Source |
|-----------|-------------|--------|
| Bank accounts | Balances and bank clearing postings | FI postings, bank statement |
| Memo records | Manually entered forecast | FF63 (memo records) |
| Forecast | Open items / expected payments | AP/AR open items |
| Plan | Long-range planning | Manual or interface |

---

## 3. Bank Statement Processing

### MT940 Import Flow

```
Bank file received → FF.5 (import) → Parsing → Interpretation algorithm → Posting rule → FI posting → FEBAN (rest)
```

**FF.5** (or **FF_5**): Import electronic bank statement, optionally posting immediately
**FEBP**: Post an already imported statement → creates FI documents
**FEBAN**: Post-process items that were not posted automatically

### Common Bank Statement Errors

| Error | Root Cause | Fix |
|-------|-----------|-----|
| "No account found" | G/L account not mapped to bank account | FI12 → house bank → G/L account |
| "Posting rule not found" | Transaction type not mapped | OT83 → transaction types → posting rules |
| "Amount mismatch" | Tolerance exceeded for automatic clearing | OBA0 (G/L) / OBA3 (customer) → tolerance groups |
| "Note to payee not found" | Reference format doesn't match search string | OTPM → search string definition |

### House Bank Setup (FI12)

```
FI12 → Company Code → House Banks → House Bank ID
  → Bank Accounts → Account ID → G/L Account → Currency
```

Manual bank statement: **FF67** → enter manually without file

---

## 4. Payment Run (F110)

### Pre-Flight Checklist

```
□ Open items exist with correct due dates
□ Vendor master has payment method assigned (LFB1-ZWELS)
□ Payment method assigned to company code (FBZP → Payment Methods in Company Code)
□ House bank ranking maintained (FBZP → Bank Determination → Ranking Order)
□ Sufficient balance in bank GL account
□ No posting period lock for payment date
```

### Execution Flow

1. **F110** → Parameters → enter company codes, payment methods, next payment date
2. Proposal run (simulate): F110 → Proposal → Start immediately → Review log
3. Review exceptions: F110 → Proposal → Display proposal → check blocked items
4. Payment run (actual): F110 → Payment run → Start immediately
5. DME / print: F110 → Printout/data medium → generate files

### Payment Run Errors

| Error | Cause | Fix |
|-------|-------|-----|
| "No items selected" | Due date filter, payment method mismatch | Check open items in FBL1N, verify vendor master |
| "House bank not found" | Bank determination ranking incomplete | FBZP → bank determination → add ranking |
| "Payment method not allowed" | PM not assigned to vendor country | FBZP → payment methods in country |
| "Blocking reason" | Item manually or automatically blocked | FBL1N → remove block / release in MRBR |

### Blocking / Unblocking

- FK05: block / unblock vendor for payment (company code level)
- FBL1N → change → payment block field on line item level
- MRBR: release automatically blocked MM invoices

---

## 5. House Bank Configuration

### Structure

```
FI12:
  Company Code
  └── House Bank (Bank Key + Bank Name)
      └── Account ID (internal ID)
          ├── Bank Account Number
          ├── Currency
          └── G/L Account (clearing account)
```

### Check Management

| T-code | Purpose |
|--------|---------|
| FCHI | Check lots (number ranges) |
| FCHV | Maintain void reason codes |
| FCH3 | Void unused checks |
| FCH9 | Void issued check |
| FCH5 | Create check information (manual assignment) |
| FCH6 | Change additional check information / encashment date |
| FCH7 | Reprint check |
| FCHN | Check register report |
| FCH1 | Check information display |

---

## 6. Treasury Instruments (TRM — if activated)

**Money Market**
- FTR_CREATE → transaction type MM (money market) → create deal
- FTR_EDIT → display / change / settle the transaction (TM01 creates a fixed-term deposit)

**FX (Foreign Exchange)**
- FTR_CREATE → transaction type FX → create FX deal
- FTR_00 → collective processing / overview of deals

**Exposure Management**
- TEM20 → exposure analysis (raw exposures: TEM10)
- Hedging relationship: THMEX → Hedge Management, assign hedge instrument to exposure

**Mark-to-Market Valuation**
- TPM1 → periodic valuation of financial instruments (TPM10 fixes / posts / reverses transactions)
- Integrates to FI via posting specifications

---

## 7. S/4HANA Cash Management Differences

| Feature | ECC / Classic | S/4HANA Advanced |
|---------|--------------|-----------------|
| Cash data tables | FDSB / FDSR (+ FDES memo records) | One Exposure from Operations |
| Bank account mgmt | FI12 (T-code) | BAM Fiori apps for bank account master data; house bank and house bank account also in FI12 |
| Bank statement | FF.5 / FEBP / FEBAN | Same T-codes + Fiori apps |
| Cash position report | FF7A | Fiori: Cash Position app |
| Liquidity forecast | FF7B | Fiori: liquidity forecast / cash flow analysis apps |
| Bank communication | EDI/file | SAP Multi-Bank Connectivity (MBC) |
| Check management | FCHI/FCH5 | Same T-codes (limited change) |

**One Exposure from Operations**: unified data layer for all cash-relevant transactions
- Feeds from: FI open items, payment runs, bank statements, TRM deals, MM orders
- The classic totals tables FDSB / FDSR are not the source of the S/4HANA cash apps

---

## 8. References

- `references/liquidity-guide.md` — planning level setup guide, FF7A / FF7B troubleshooting
