# HCM Payroll Reference Guide

## Country-Specific Payroll T-codes

| Country | Calc T-code | Posting T-code | DME T-code | Notes |
|---------|-------------|----------------|------------|-------|
| Germany (DE) | PC00_M01_CALC | PC00_M99_CIPE | PC00_M01_CDTA | Schema: D000 |
| USA (US) | PC00_M10_CALC | PC00_M99_CIPE | PC00_M10_CDTC | Schema: U000 |
| Great Britain (GB) | PC00_M08_CALC | PC00_M99_CIPE | PC00_M08_CDTA | Schema: G000 |
| Japan (JP) | PC00_M22_CALC_MNTH | PC00_M99_CIPE | PC00_M22_CDTA_MNTH | Schema: J000 (separate codes for bonus and year-end runs) |
| Korea (KR) | PC00_M41_CALC | PC00_M99_CIPE | PC00_M41_CDTA | Schema: Korean country schema (look it up in PE01) |
| Australia (AU) | PC00_M13_CALC | PC00_M99_CIPE | PC00_M13_CDTA | Schema: Q000 |
| France (FR) | PC00_M06_CALC | PC00_M99_CIPE | PC00_M06_CDTA | Schema: F000 |
| Canada (CA) | PC00_M07_CALC | PC00_M99_CIPE | PC00_M07_CDTA | Schema: K000 |
| Switzerland (CH) | PC00_M02_CALC | PC00_M99_CIPE | PC00_M02_CDTA | Schema: C000 |
| Netherlands (NL) | PC00_M05_CALC | PC00_M99_CIPE | PC00_M05_CDTA | Schema: N000 |

---

## Payroll Schema Structure

### Schema Hierarchy

```
International schema X000 (country schemas such as D000 follow the same pattern with their own subschemas)
  └── XIN0 — Initialization
  └── XBD0 — Edit basic data
  └── XPRO — Import previous result for the current period
  └── XLR0 — Import last payroll result
  └── XT00 — Gross remuneration (time management)
  └── XAP0 — Import further payments / deductions
  └── XAL0 — Factoring and storage
  └── XRR0 — Retroactive accounting
  └── XNN0 — Net payments / deductions and transfer
  └── XEND — Final processing
```

### Schema Editing (PE01)

- PE01: payroll schema editor
- Each line in schema: Function code + Parameter 1/2/3/4 + Description
- Key functions:

| Function | Description |
|----------|-------------|
| COPY | Include sub-schema |
| BLOCK | Begin / end block (BEG/END) |
| IF | Conditional processing |
| ACTIO | Call to a PCR (Personnel Calculation Rule) |
| WPBP | Read work center and basic pay data (IT0000, IT0001, IT0007, IT0008) |
| P0014 | Read infotype 0014 (recurring payments / deductions) |
| P0015 | Read infotype 0015 (additional payments) |
| PIT | Process input table IT with a PCR |
| PRT | Process results table RT with a PCR |

---

## PCR (Personnel Calculation Rule) Logic

### PCR Structure (PE02)

Each PCR processes wage types through:
1. Selection of wage type(s)
2. Reading of variables
3. Conditional operations
4. Output / result

### Key PCR Operations

| Operation | Description |
|-----------|-------------|
| ADDWT | Transfer wage type to the output or another table (ADDWTE → RT) |
| SUBWT | Like ADDWT, with the sign reversed |
| MULTI | Multiply two of the fields number / rate / amount |
| AMT=  | Set amount |
| NUM=  | Set number |
| ELIMI | Remove split indicators from a wage type |

### Internal Tables Used by Rules

| Table | Description |
|-------|-------------|
| IT | Input table: wage types being processed |
| OT | Output table: result of a rule, becomes the next IT |
| RT | Results table of the current payroll period |
| CRT | Cumulated results (month / quarter / year) |
| BT | Bank transfer data |

---

## Wage Type Configuration Reference

### Wage Type Tables

| Table | Description |
|-------|-------------|
| T512W | Wage type valuation (valuation bases, processing classes, cumulations, evaluation classes) |
| T512Z | Permissibility per infotype (IT0008, IT0014, IT0015) |
| T511 | Wage type characteristics for data entry (amount / number / unit, limits) |

T512W is maintained through partial views: V_512W_B (valuation bases), V_512W_D (processing classes, cumulations, evaluation classes), V_512W_O (complete view), V_512W_T (texts).

### Processing Classes (V_512W_D)

| Class | Description |
|-------|-------------|
| 1 | Valuation bases (which wage types go into /001 and following) |
| 3 | Cumulation and storage of time wage types |
| 20 | Cumulation and storage of master data wage types after factoring |
| 30 | Annual cumulation (CRT, function ADDCU) |

Specifications and country-specific classes: check the values offered in V_512W_D or run report RPDLGA40.

---

## Payroll Status Management (PA03)

### Payroll Status Flow

```
Initial
  → Released for payroll    (PA03: Release payroll)
  → Released for correction  (PA03: Release for correction — if errors found)
  → Exited                  (PA03: Exit payroll — after results are checked and correct)
```

### PA03 Actions

| Action | Description | When |
|--------|-------------|------|
| Release payroll | Allow payroll run | Before PC00_Mxx_CALC |
| Release for correction | Allow master data changes after run | When errors found in log |
| Check payroll results | Lock period while results are checked | After the run |
| Exit payroll | Close period — later changes are handled by retroactive accounting | When results are correct, normally before posting and bank transfer |
| Set payroll status back | Reset to earlier status | Emergency — document reason |

---

## FI/CO Posting Reference

### Mapping Chain

```
Wage type in RT
  → Symbolic account (V_T52EL)
    → G/L account (expense: OBYE, balance sheet: OBYG)
      → FI document (debit: salary expense / credit: wages payable, tax and insurance payables)
```

### Key Posting Tables

| Table | Description |
|-------|-------------|
| V_T52EL | Wage type → symbolic account assignment |
| T52EK | Symbolic account definition |
| T030 | Symbolic account → G/L account (maintained with OBYE / OBYG) |

### Cost Distribution (IT0027)

- Multiple cost centers / orders from one employee's pay
- Distribution by percentage
- If IT0027 not maintained: cost goes to IT0001 cost center
