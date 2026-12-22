<!-- Claude-authored draft (community review welcome) -->

# sap-cloud Quick Guide (English)

> SAP S/4HANA Cloud Public Edition (Cloud PE) — Clean Core enforced, Key User extensibility, two major releases a year.

## 🔑 Environment Intake
1. **Cloud PE version** — 2502/2508/2602/2608 (YYMM, major releases in February and August)
2. **Extension Tier** — Tier 1 (Key User) / Tier 2 (Side-by-Side BTP) / Tier 3 (On-Stack ABAP Cloud)
3. **Deployment** — Cloud PE only (on-prem SE38/SE80/SMOD/CMOD forbidden)
4. **Change Control** — Fit-to-Standard phase vs Operations phase

## 📚 Essentials

### Clean Core Principles (non-negotiable)
- No modification of SAP standard code/tables
- No customer STMS → software collections and transport apps, Test → Production
- Extensions only via 3-Tier model

### Key User Extensibility (Tier 1)
- **Custom Fields**: Custom Fields app → enable usages → publish
- **Custom Logic**: released BAdIs in the Custom Logic app (restricted ABAP)
- **Custom CDS Views**: read-only analytics
- **Custom Business Objects**: define nodes and fields in the app, generate UI and service

### Fit-to-Standard
- Adapt to standard process — only gaps become Tier 1/2/3 extensions
- Workshop → scope decision → CBC configuration

### Cloud ALM
- Implementation/operations lifecycle (SAP's direction after Solution Manager, for cloud customers)
- Task and test management, operations monitoring; extensions move with software collections

## 🌍 Locale Considerations
- **Release upgrades are mandatory** (twice a year) — review What's New and FSD ahead
- **Localization** — verify e-invoicing / country version content is in Cloud PE standard scope
- **Clean Core education** — shift from custom Z-development to Key User extensibility

## 🚨 Common Issues

### "Standard T-code missing"
- Cause: Cloud PE forbids SE38/SE80/SMOD/CMOD
- Fix: replace with Key User Extensibility (Custom Logic/Fields)

### "Custom breaks after a release upgrade"
- Cause: deprecated API usage
- Fix: What's New pre-review + regression test in the Test system

## ⚠️ Forbidden
- ❌ Assuming on-prem T-codes (SE38/SE80/SMOD/CMOD/SE16N)
- ❌ Modifying standard objects (Clean Core violation)
- ❌ Attempting to avoid release upgrades

## 📖 Related
- `../../SKILL.md` — full content
- `../img/fit-to-standard.md` / `../img/key-user-extensibility.md`
- `sap-btp` — Tier 2 Side-by-Side
- `sap-s4-migration` — On-Prem → Cloud PE transition
