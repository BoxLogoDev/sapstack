# Simplification Items — S/4HANA Conversion Reference

## How to Read This Document

- A selection of items that affect many ECC systems. It is not complete.
- The items of your system come from the Simplification Item-Check (`/SDF/RC_START_CHECK`) and the Simplification Item Catalog in SAP for Me.
- Item titles in the catalog start with `S4TWL - `. There are no IDs in the form `S4TWL_NAME`.
- Notes marked (CG) are named in SAP's Conversion Guide for SAP S/4HANA 2023. Read the current version of the note before acting.
- Effort is not given here. Estimate it from the hits in your own system.

---

## Master data and cross-application

| Topic | What changes | First action | SAP Note |
|---|---|---|---|
| Business Partner approach | Customer and vendor maintained through BP; CVI required | Measure unlinked customers and vendors, start cleansing | 2265093 (CG) |
| Material number length | Up to 40 characters | Run the check program, list interfaces with 18 characters | 2216958, 2270396 (CG) |
| Compatibility scope | Usage rights limited in time. SAP moved the general end from 2025-12-31 to the end of May 2026; some scopes run until 2030 | Compare used functions with the scope list and the contract | 2269324 |

## Finance and Controlling

| Topic | What changes | First action | SAP Note |
|---|---|---|---|
| Universal Journal | ACDOCA is the journal. BKPF and BSEG remain; BSEG holds the operational entry view | Reconcile FI, CO, AA and ML in ECC first | 2332030 (CG) |
| Classic G/L | Can be converted directly. Document splitting and parallel ledgers do not come with it | Decide the target G/L functions before the project | 2332030 (CG) |
| Asset Accounting | New Asset Accounting is mandatory | Check depreciation areas and open asset periods | 2332030 (CG) |
| Material Ledger | Mandatory for inventory valuation. Actual costing remains optional | Decide on actual costing separately | 2332591 |
| Credit management | FI-AR-CR (FD32, VKM1 logic) replaced by SAP Credit Management | List credit exits and custom reports | 2270544 (CG) |
| Cash management | Replaced by the new Cash Management | Check bank account management and forecast scope | 2270400 (CG) |

## Logistics

| Topic | What changes | First action | SAP Note |
|---|---|---|---|
| Inventory data model | MATDOC is the storage. MKPF and MSEG remain readable | Find writes and appends on MKPF and MSEG | 2206980, 2238690, 2236753 (CG) |
| SD data model | Status tables VBUK and VBUP and index tables simplified | Find direct reads and writes | 2198647, 2224436 (CG) |
| SD pricing | KONV data moved, field lengths changed | Find reads on KONV, check pricing routines (VOFM) | 2267308 (CG) |
| SD revenue recognition | Replaced by Revenue Accounting and Reporting | Clarify before the project: the target is an own work package | 2225170, 2227824 (CG) |
| SD rebates | Replaced by settlement management (condition contracts) | List active rebate agreements and their end dates | 2226380 (CG) |
| Foreign trade | Replaced by SAP Global Trade Services | List used functions: licences, Intrastat, declarations | 2223144, 2205202 (CG) |

## Human Resources

| Topic | What changes | First action | SAP Note |
|---|---|---|---|
| SAP ERP HCM in S/4HANA | HCM was part of the compatibility scope. The successor on-premise is SAP HCM for SAP S/4HANA (H4S4), activated and licensed separately | Compare used functions with the H4S4 scope, some are not taken over | 3091160 |
| HR master data integration | Employee data linked to Business Partner | Check the integration for active employees | 2340095 (CG) |

## ABAP

| Topic | What changes | First action |
|---|---|---|
| Replaced tables | Views (FI index and totals), or tables where a write has no effect (MKPF, MSEG, stock quantities) | ATC with `S4HANA_READINESS_<release>`, remove every write |
| Custom appends on replaced tables | Not retained automatically | Read SI-Check return code 4 messages |
| Unused code | Costs effort without benefit | SCMON and SUSG for a year, then delete |
