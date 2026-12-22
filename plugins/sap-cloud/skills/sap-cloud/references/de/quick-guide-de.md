<!-- Claude-authored draft (community review welcome) -->

# sap-cloud Schnellanleitung (Deutsch)

> SAP S/4HANA Cloud Public Edition (Cloud PE) — Clean Core erzwungen, Key-User-Erweiterbarkeit, zwei Hauptreleases pro Jahr.

## 🔑 Umgebungsabfrage
1. **Cloud-PE-Version** — 2502/2508/2602/2608 (JJMM, Hauptreleases im Februar und August)
2. **Extension Tier** — Tier 1 (Key User) / Tier 2 (Side-by-Side BTP) / Tier 3 (On-Stack ABAP Cloud)
3. **Deployment** — nur Cloud PE (On-Prem SE38/SE80/SMOD/CMOD verboten)
4. **Change Control** — Fit-to-Standard-Phase vs Operations-Phase

## 📚 Essentials

### Clean-Core-Prinzipien (nicht verhandelbar)
- Keine Modifikation von SAP-Standardcode/-Tabellen
- Kein STMS für Kunden → Software Collections und Transport-Apps, Test → Produktion
- Erweiterungen nur via 3-Tier-Modell

### Key User Extensibility (Tier 1)
- **Custom Fields**: App Custom Fields → Verwendungen aktivieren → veröffentlichen
- **Custom Logic**: freigegebene BAdIs in der App Custom Logic (eingeschränktes ABAP)
- **Custom CDS Views**: Read-Only-Analytik
- **Custom Business Objects**: Knoten und Felder in der App definieren, UI und Service generieren

### Fit-to-Standard
- An Standardprozess anpassen — nur Gaps werden Tier 1/2/3
- Workshop → Scope-Entscheidung → CBC-Konfiguration

### Cloud ALM
- Implementierungs-/Betriebs-Lifecycle (SAPs Weg nach dem Solution Manager, für Cloud-Kunden)
- Aufgaben- und Testmanagement, Betriebsüberwachung; Erweiterungen laufen über Software Collections

## 🇩🇪 Deutsche Lokalisierung
- **Release-Upgrades sind verpflichtend** (zweimal pro Jahr) — What's New und FSD vorab prüfen
- **Lokalisierung** — E-Rechnung / Länderversion im Cloud-PE-Standardscope prüfen
- **Clean-Core-Schulung** — von Custom-Z-Entwicklung zu Key-User-Erweiterbarkeit

## 🚨 Häufige Probleme

### „Standard-T-Code fehlt"
- Ursache: Cloud PE verbietet SE38/SE80/SMOD/CMOD
- Fix: durch Key User Extensibility ersetzen (Custom Logic/Fields)

### „Custom bricht nach Release-Upgrade"
- Ursache: Nutzung deprecierter APIs
- Fix: What's-New-Vorabprüfung + Regressionstest im Testsystem

## ⚠️ Verboten
- ❌ On-Prem-T-Codes annehmen (SE38/SE80/SMOD/CMOD/SE16N)
- ❌ Standardobjekte modifizieren (Clean-Core-Verstoß)
- ❌ Versuch, Release-Upgrades zu umgehen

## 📖 Verwandt
- `../../SKILL.md` — vollständiger Inhalt
- `../img/fit-to-standard.md` / `../img/key-user-extensibility.md`
- `sap-btp` — Tier 2 Side-by-Side
- `sap-s4-migration` — On-Prem → Cloud-PE-Übergang
