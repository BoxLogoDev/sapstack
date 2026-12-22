# Liquidity Planning Guide

Scope: classic Cash Management (ECC, FF7A / FF7B). In S/4HANA the cash position and forecast come from One Exposure from Operations and the Fiori apps.

## Planning Level Setup

### What is a Planning Level?

A planning level tells where a cash flow comes from (e.g., bank account posting, customer / vendor item, memo record).
Planning groups classify customers and vendors by payment behavior (e.g., domestic, foreign, group companies).

### Configuration Path

SPRO → search for the activities "Define Planning Levels" and "Define Planning Groups"

### Planning Level Structure (example, codes are customer-defined)

| Level | Type | Description |
|-------|------|-------------|
| F0 | Posting | Bank accounts (G/L) |
| B1 | Posting | Outgoing payments on bank clearing accounts |
| B2 | Posting | Incoming payments on bank clearing accounts |
| F1 | Posting | Customer / vendor items |
| AB | Memo | Manual forecast entries (FF63) |

### Where the Level and Group Come From

| Object | Field | Used in |
|--------|-------|---------|
| Planning levels | T036 | both reports |
| Planning groups | T035 | FF7B |
| G/L account master (FS00) | SKB1-FDLEV | FF7A |
| Vendor / customer master | LFB1-FDGRV / KNB1-FDGRV | FF7B |
| FI document line | BSEG-FDLEV, BSEG-FDGRP, BSEG-FDTAG | both reports |
| Totals by G/L account | FDSB | FF7A |
| Totals by planning group | FDSR | FF7B |
| Memo records | FDES | both reports |

## Rebuilding the Data (FDFD)

### When

- After planning levels or planning groups were changed in the master data of accounts that already have postings
- When FDSB / FDSR totals do not match the documents

### How

1. FDFD (Cash Management Implementation Tool), test system first
2. Rebuild outside posting hours, limited to the affected company codes
3. Compare FF7A with the bank G/L balances (FS10N) and FF7B with open items (FBL1N / FBL5N)

## Liquidity Planner Is a Different Tool

FLQITEM (line items), FLQC1 (liquidity items) and FLQC10 (regenerate flow data) report actual cash flows by liquidity item. Correcting them does not change FF7A / FF7B.

## FF7A / FF7B Troubleshooting Checklist

```
□ Is cash management active for the company code (OBY6: "Cash management activated")?
□ Bank / clearing G/L account: is SKB1-FDLEV filled?
□ Customer / vendor: is KNB1-FDGRV / LFB1-FDGRV filled?
□ Does the document line carry BSEG-FDLEV, FDGRP and FDTAG?
□ Do FDSB / FDSR contain totals for the expected date?
□ Is the level / group included in the grouping selected in the report?
□ Is the planning date within the display horizon ("Display as of", increment)?
□ Is the display currency correct?
```
