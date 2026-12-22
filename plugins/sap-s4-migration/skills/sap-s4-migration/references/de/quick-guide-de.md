<!-- Claude-authored draft (community review welcome) -->

# sap-s4-migration Schnellanleitung (Deutsch)

> Kompakte Referenz für ECC → S/4HANA Migration. Details in `SKILL.md` und `references/simplification-items.md`.

## 🔑 Umgebungsabfrage

1. Aktuelle ECC-Version (EhP) + DB + Unicode-Status
2. Ziel-S/4HANA-Release (2022/2023/2025)
3. Deployment-Modell (On-Prem / RISE / Cloud PE)
4. Länderspezifische Lokalisierungsabhängigkeit

## 🛣 Drei Migrationspfade

| Pfad | Beschreibung | Beste Eignung |
|------|--------------|---------------|
| **Brownfield (System Conversion)** | In-place-Konvertierung des Bestandssystems | Großunternehmen mit Prozesserhalt |
| **Greenfield (Neuimplementierung)** | Neubau + Datenmigration | Mittelstand mit Prozessneugestaltung |
| **Selective (Selective Data Transition)** | Selektive Migration nach Org/Periode/Funktion | Multi-Tochter mit Stufenrollout |

## ⚠️ Hauptrisiken

### Brownfield
- Massive Custom-Code-Anpassung (ACDOCA-Konvertierung)
- Z-Programme, die Hauptbuchwerte aus BSEG bilden → auf ACDOCA-basierte Views umstellen
- CVI (Debitor/Kreditor → BP) und Länderversion validieren

### Greenfield
- Datenmigrationsumfang und -strategie
- Stammdatenbereinigung (schlechtere Qualität = schwierigere Migration)
- Entscheidungsgeschwindigkeit für Prozessneugestaltung

### Selective
- Komplexität der Scope-Definition
- Konsistenzprüfung im Zwischenzustand

## 📚 Wichtige Werkzeuge

- **Simplification Item-Check**: `/SDF/RC_START_CHECK` — Pflicht, wird von SUM aufgerufen
- **SAP Readiness Check**: `RC_COLLECT_ANALYSIS_DATA`, dann Upload — Planungsüberblick (SNOTE 2913617)
- **SUM (Software Update Manager)**: primäres Brownfield-Tool
- **DMO (Database Migration Option)**: DB + SW kombinierte Konvertierung
- **Non-Unicode-ECC**: zwei Schritte — zuerst Upgrade mit Unicode-Konvertierung, dann S/4HANA-Konvertierung

## 🇩🇪 Deutsche Lokalisierungsrisiken

- **GoBD-Konformität** — Belegunveränderbarkeit, Aufbewahrungsfristen erneut prüfen (Bücher und Abschlüsse 10 Jahre, Buchungsbelege 8 Jahre seit 2025)
- **Steuernummern in der CVI** — Steuertyp je Land zuordnen, ungültige Nummern stoppen die Übernahme
- **Country Version Germany Note** — DE-spezifische Lokalisierungs-Notes
- **DATEV-Schnittstelle** — Buchungsstapel-Format nach Migration revalidieren
- **DSGVO** — Datenklassifizierung bei Selective Transition kritisch

## ⚠️ Pflichtschritte
1. **Readiness Check** ausführen (AS-IS-Impact)
2. **Custom Code ATC** ausführen (Variante `S4HANA_READINESS_<Release>`)
3. **Dual-Cutover-Simulation** — mindestens 2 Zyklen
4. **Business UAT** — STG-Umgebung empfohlen

## 🤖 Zugehörige Agents / Commands
- `agents/sap-s4-migration-advisor.md`
- `/sap-s4-readiness --auto`

## 📖 Referenzen
- `../simplification-items.md`
