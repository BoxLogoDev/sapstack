---
name: sap-s4-migration
description: >
  This skill supports SAP S/4HANA migration projects including approach selection
  (brownfield, greenfield, bluefield), SAP Readiness Check analysis, simplification
  item resolution, Business Partner migration, custom code remediation via ATC,
  Universal Journal migration, and post-cutover validation. Use when user mentions
  S/4HANA migration, system conversion, greenfield, brownfield, SUM, DMO, readiness
  check, simplification item, BP migration, custom code, ACDOCA, Clean Core,
  RISE with SAP, S/4HANA Cloud, selective data transition, H4S4, conversion project, S/4 전환, 마이그레이션, 컨버전.
allowed-tools: Read, Grep
---

## 1. Approach Decision Tree

Ask first: ECC release and EhP, database, Unicode yes/no, target release (2022 / 2023 / 2025), deployment, number of clients and company codes, custom code volume, allowed downtime.

```
Q1: Keep existing configuration and historical data?
  YES  → System Conversion (Brownfield)
  NO   → New Implementation (Greenfield)
  SOME → Selective Data Transition (Bluefield / Shell Conversion)

Q2: Target deployment model?
  On-premise        → Full flexibility; classic extensions possible
  RISE (PCE)        → Operated by SAP; same application scope as on-premise
  S/4HANA Cloud PE  → New implementation only; extensions by key user, ABAP Cloud and BTP
```

### Approach Comparison

| Aspect | Brownfield | Greenfield | Bluefield |
|--------|-----------|-----------|----------|
| Data migration | In place with SUM, plus finance data migration per client | App "Migrate Your Data" (from release 2020; before that LTMC) | Selective, with SAP or partner tools |
| Configuration | Carried over | Redesigned | Mix |
| Custom code | Must be checked and adapted | Starts empty, take over only what is justified | Checked for the part that moves |
| Main risk | Downtime and custom code | Process decisions and data quality | Consistency of the selected data |

A non-Unicode ECC system needs two steps: first upgrade with Unicode conversion on a supported start release, then the S/4HANA conversion.

---

## 2. Two different checks

| | SAP Readiness Check | Simplification Item-Check |
|---|---|---|
| Purpose | Planning overview early in the project | Operational cleanup until downtime |
| Start | Collect data with `RC_COLLECT_ANALYSIS_DATA`, upload to the SAP cloud application (SAP Note 2913617) | Report `/SDF/RC_START_CHECK` in SA38 (SAP Notes 2399707, 2502552) |
| Mandatory | No | Yes, SUM calls it |
| Covers | Items, custom code, add-ons, sizing, Fiori apps, business functions | Item relevance and data consistency |

SI-Check result:

- Return code 8 or 12: inconsistency. SUM stops with 12 at the start and with 8 or higher before downtime.
- Return code 7: skippable error. Read it, then exempt it. The exemption is logged.
- Return code 4: warning. It can still mean data loss, for example for custom table appends.

Run it early in a copy of production. DEV data does not show the inconsistencies.

### Items that affect most projects

| Topic | What changes | SAP Note |
|---|---|---|
| Business Partner | Customer and vendor are maintained through Business Partner. CVI must be complete before the conversion | 2265093 |
| Finance (G/L, AA, CO, ML) | Data moves to the Universal Journal (ACDOCA). New Asset Accounting is mandatory | 2332030 |
| Material Ledger | Mandatory for inventory valuation. Actual costing stays optional | 2332591 |
| Inventory management | MATDOC replaces MKPF and MSEG as storage | 2206980 |
| Material number | Up to 40 characters | 2216958, 2270396 |
| Credit management | FI-AR-CR replaced by SAP Credit Management | 2270544 |
| SD data model, pricing | Status tables and KONV change | 2198647, 2267308 |
| SD revenue recognition | Replaced by Revenue Accounting and Reporting | 2225170, 2227824 |
| Compatibility scope | Limited usage rights | 2269324 |

More topics: `references/simplification-items.md`. The catalog and the result of the own system decide, not this table.

New G/L is not a prerequisite: a classic G/L can be converted directly. Functions such as document splitting or parallel ledgers are not switched on by the conversion. Decide on them before the project starts.

---

## 3. Business Partner Conversion (CVI)

Done in ECC, before SUM. Every customer and vendor needs a linked Business Partner.

```
Step 1: Analyse
  CVI analysis in SAP Readiness Check, CVI Cockpit (transaction CVI_COCKPIT, release dependent)
  Find duplicates, invalid tax numbers, postal codes, e-mail addresses

Step 2: Clean the master data
  In ECC, by the business. Archive or block what nobody uses

Step 3: Customizing
  BP number ranges and groupings, BP role mapping, tax categories, field attributes
  Decide: same number for BP and customer/vendor?
  Decide: one BP for a company that is customer and vendor?

Step 4: Synchronize
  MDS_LOAD_COCKPIT → customer → BP, vendor → BP
  Test client first, then blocks. Correct errors and repeat

Step 5: Prove completeness
  Number of customers without an entry in CVI_CUST_LINK = 0
  Number of vendors without an entry in `CVI_VEND_LINK` = 0
  Then activate the synchronization for new records until cutover
```

`FLBPD1` (customer → BP) and `FLBPC1` (vendor → BP) create single partners. They are not the mass tool.

Roles: `FLCU00` customer company code data, `FLCU01` customer sales data, `FLVN00` vendor company code data, `FLVN01` vendor purchasing data.

| Error | Where to look |
|-------|-----------|
| Number range not defined | Grouping and interval of the BP number range |
| BP already exists for the vendor | Entry in `CVI_VEND_LINK` and the GUID in `BUT000` |
| Mandatory field missing | Field attributes of BP role against the vendor account group |
| Tax number not valid | Country check and tax category mapping |

---

## 4. Custom Code Remediation (ATC — ABAP Test Cockpit)

Order: delete first, then adapt, then modernize.

1. Collect usage in production: `SCMON`, aggregated with `SUSG`, for at least one year. Include year-end programs.
2. Scope: remove unused objects from the project. SUM can delete them during the conversion.
3. Load the current simplification database (SAP Note 2241080) into the central check system.
4. Run ATC with variant `S4HANA_READINESS_<release>` (or `S4HANA_READINESS_REMOTE` for all items) from the central system against ECC.
5. Use quick fixes in ADT where offered. After the conversion run SPDD, SPAU and SPAU_ENH, then `S4HANA_READINESS` locally.
6. Test. ATC does not find every difference.

### Most Common ATC Findings

| Finding | Root Cause | Direction |
|---------|-----------|---------------------|
| Write access to a replaced table | BSID and the FI totals are views now. MKPF, MSEG and stock quantity fields accept the write without any effect or error | API or BAPI, remove the write |
| SELECT from MKPF/MSEG | Storage is MATDOC | `I_MaterialDocumentHeader_2`, `I_MaterialDocumentItem_2` |
| SELECT from BSEG for G/L reporting | G/L view is ACDOCA | `I_JournalEntryItem`, `I_GLAccountLineItem` |
| SELECT from BSEG for the entry view | Still valid in Standard ABAP | `I_OperationalAcctgDocItem` when a released API is needed |
| SELECT from BSID/BSAD/BSIK/BSAK | Compatibility views | Read works. No released successor named by SAP |
| SELECT from KONV | Pricing data moved | `I_SlsPrcgConditionRecord`, or the class named in SAP Note 2267308 |
| MATNR with length 18 | Field extension | DDIC types, check offsets, files and interfaces |
| Missing ORDER BY | HANA returns no implicit order | Add `ORDER BY` or `SORT` |
| Customer or vendor created by batch input on XD01/XK01 | BP is the entry point | BP API |

Release state: check in ADT for the target release. Details in the `sap-abap` skill, section 5.

---

## 5. Phases

```
Phase 1 — Discover
  □ Maintenance Planner: add-ons, components, target stack
  □ SAP Readiness Check, SI-Check in a production copy
  □ SCMON / SUSG running in production
  □ Decision on approach, target release, G/L scope

Phase 2 — Prepare (in ECC)
  □ CVI complete
  □ SI-Check without return code 8 and 12
  □ Data archived, unused custom code listed
  □ Custom code findings estimated

Phase 3 — Realize
  □ Sandbox conversion from a production copy, runtime measured
  □ DEV conversion, custom code adaptation, dual maintenance with ECC defined
  □ Finance customizing and data migration
  □ Integration test, UAT, authorization and Fiori roles

Phase 4 — Deploy
  □ QAS conversion, regression test
  □ At least two rehearsals with the final runbook
  □ PRD conversion with go / no-go points and a restore path
  □ Hypercare over the first month-end close
```

Durations depend on volume and scope. Take them from the sandbox run and the rehearsal, not from this file.

Rollback: after business users post in S/4HANA there is no way back without data loss. The restore decision belongs before the release to users.

---

## 6. Post-Migration Validation Checklist

Extract the same reports before and after. SAP provides Data Transition Validation (SAP Note 3117879) for this.

```
FI:
□ Finance data migration finished without open errors in every client
□ Trial balance matches per company code and ledger (F.08 / FAGLB03)
□ AP and AR open items match in count and amount (FBL1N, FBL5N)
□ Asset values match per asset class (asset history sheet)

MM:
□ Stock quantity and value match (MB52, MB5B)
□ Open PO and GR/IR match (ME2M, MB5S)

SD:
□ Open orders and deliveries match (VA05, VL06O)
□ Billing due list matches (VF04)
□ Credit exposure plausible (UKM_BP)

ABAP / Basis:
□ ST22 and SM21: no new error pattern compared with the rehearsal
□ Update errors (SM13), queues (SMQ1, SMQ2), IDocs (WE02) clear
□ Jobs released and correct on schedule (SM37)
□ Silent data migration finished in every client
```

---

## 7. References

- `references/simplification-items.md` — simplification topics by module with SAP Note and first action
- `../sap-abap/SKILL.md` in the `sap-abap` plugin — tables and released CDS views
