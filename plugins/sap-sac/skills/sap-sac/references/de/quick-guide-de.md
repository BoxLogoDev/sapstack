<!-- Claude-authored draft (community review welcome) -->

# sap-sac Schnellanleitung (Deutsch)

> SAP Analytics Cloud — integrierte Cloud-BI-/Planungs-/Prognoseplattform.

## 🔑 Umgebungsabfrage

1. **Tenant-Region** — kr/eu/us/ap?
2. **Edition** — BI / Planning / Smart Predict?
3. **Verbindungstyp** — Live (HANA · BW · S/4 · Datasphere) vs Import (Dateien · Nicht-SAP-DB)
4. **Datenquelle** — S/4HANA / BW / Datasphere / externe DB
5. **Anwendungsfall** — Story / Analytic App / Planning / Predict

## 📚 Kernkonzepte

| Element | Bedeutung |
|---|---|
| Live Connection | Echtzeit-Query (keine Datenkopie) |
| Import Connection | Periodisches Laden (Kopie gehalten) |
| Story | Dashboard (Drag & Drop) |
| Analytic Application | Skriptfähige App (JS); klassische Funktion, für Neues Optimized Story nutzen |
| Planning Model | Eingabefähig · versioniert · Verteilung |
| Predictive Model | Regression · Klassifikation · Zeitreihe |

## 🇩🇪 Deutsche Lokalisierung

### Häufige Szenarien
- **Executive-Dashboard**: KPI-Karten + Drill-down (Monat/Quartal/Jahr)
- **Finanzberichterstattung**: Planning Model + S/4-Ist + Budgetvergleich
- **Vertriebsanalyse**: Geo Map + Kunden-/Produktmatrix
- **Bedarfsprognose**: Smart Predict + IBP-Integration
- **Behördenberichte**: Datenresidenz/Netzwerktrennung (DSGVO), Maskierung

### Lokalisierte UI
- Story-Titel/Labels/Text lokalisierbar
- Dimensionsnamen besser Englisch (Cross-Tenant-Kompatibilität)
- Datumsformat: regionaler Standard (z. B. TT.MM.JJJJ / YYYY-MM-DD)

## 🚨 Häufige Probleme

### „Story-Bildschirm leer"
- Berechtigung prüfen: Story → Sharing → Role
- Modellberechtigung: Modeler permission
- Filter prüfen: Member geändert?

### „Zahlen stimmen nicht mit S/4"
- Live vs Import Unterschied (Cache-Zeitpunkt)
- Währungs-/Einheitenumrechnung
- Geschäftsjahresvariante (z. B. K4 Kalenderjahr vs V3 April–März)

### „Live-Verbindung schlägt fehl"
- Typ Direct: CORS-Allowlist, S/4 aus dem Browser erreichbar
- Typ Tunnel: Status des Cloud Connector und freigegebene Ressourcen
- SICF `/sap/bw/ina` aktiv, TLS-Zertifikat (STRUST) Ablauf

### „Planning speichert nicht"
- Versionsstatus (Public Locked?)
- Dimension-Lock-Einstellung
- Unzureichende Schreibberechtigung

## 🔧 Empfohlene Muster

### S/4 → SAC Integration
1. S/4: analytische Query-CDS-Views bereitstellen (Analytic Query, keine reinen `I_*`-Interface-Views)
2. Direct (CORS) oder Tunnel (Cloud Connector) einrichten
3. SAC: Live Connection anlegen (gewählter Typ)
4. Live-Model auf der analytischen Query erstellen → in Story verwenden

### Datenmodellierung
- Time Dimension: Quartal/Monat/Woche/Tag-Hierarchie
- Währungs-/Einheitenumrechnung
- Account-Dimension: Vorzeichenregel (Income vs Expense)

## 📚 Referenzen

- `references/connectivity-guide.md` — Verbindungsmuster (TBD)
- `references/planning-best-practices.md` — Planning Best Practices (TBD)
- `../../../../../sap-btp/skills/sap-btp/SKILL.md` — BTP-Umgebung
- `../../../../../sap-cloud/skills/sap-cloud/SKILL.md` — Cloud-PE-Integration

## ⚠️ Nicht im Umfang

- BW-Datenfluss-Design (BW/4HANA)
- Datasphere-Modellierung (sap-integration-cloud)
- Nicht-SAC-BI-Tools (Tableau, Power BI)
