<!-- Claude-authored draft (community review welcome) -->

# sap-integration-cloud Schnellanleitung (Deutsch)

> SAP BTP Integrationsplattform — Integration Suite (CPI) + Datasphere + API Management + Event Mesh + Open Connectors.

## 🔑 Umgebungsabfrage

1. **Integrationsumfang** — CPI / Datasphere / API Mgmt / Event Mesh?
2. **Source/Target** — S/4 / SuccessFactors / Ariba / extern?
3. **Protokoll** — REST / SOAP / OData / IDoc / SFTP / JDBC?
4. **Auth** — OAuth / Basic / Cert / SAML?

## 📚 Kernkomponenten

### Integration Suite
| Komponente | Verwendung |
|---|---|
| **Cloud Integration** | Früher CPI / HCI — iFlow Message-Routing/-Transformation |
| **API Mgmt** | Gateway · Throttling · Security |
| **Event Mesh** | Pub/Sub-Messaging |
| **Open Connectors** | Nicht-SAP-Pre-Built-Connectors (nicht mehr in Verlängerungen; Verfügbarkeit prüfen) |

### Datasphere
- Früher DWC (Data Warehouse Cloud)
- Space (Isolation) + Local Table + View + Federation
- On-Prem-Konnektivität: Data Provisioning Agent für Remote Tables, Cloud Connector für Replication und Data Flows

## 🇩🇪 Deutsche Lokalisierung

### Häufige Muster

#### Behördensystem-Integration
- **E-Rechnung (XRechnung/ZUGFeRD)**: CPI iFlow + CA-Zertifikat
- **Sozialversicherungs-EDI**: SFTP + behördlicher Standard
- **ELSTER-Schnittstelle**: dedizierte API + Auth

#### Bank-Integration
- **Kontoauszüge**: MT940 (SWIFT) / camt.053 (ISO 20022) mit bankspezifischen Varianten
- **Überweisungsdatei**: DMEE SEPA-Format (pain.001) mit IBAN

#### Interne Integration
- **Zentrale ↔ Tochtergesellschaften**: Multi-Country-Konsolidierung (Datasphere)
- **Legacy-ERP ↔ S/4**: Hybrid während Migration

### Netzwerksegmentierte Umgebungen
- Cloud Connector + DMZ Proxy
- Externe Kommunikation über Security Gateway
- Zertifikate: STRUST (S/4) + BTP Keystore

## 🚨 Häufige Probleme

### „iFlow verarbeitet keine Messages"
- Sender-Adapter-Status (REST·SFTP·OData)
- Polling-Schedule
- Zertifikatablauf
- Message-Format (Schema-Mismatch)
→ Monitor → Messages → nach Status prüfen

### „Mapping-Fehler"
- Source/Target-Schema-Mismatch
- Pflichtfelder fehlen
- Typkonvertierung (String → Integer)
- Groovy-Script-Syntax

### „Out of Memory"
- Großes Payload (10MB+ Einzel-Message)
- Splitter hinzufügen
- Streaming-Modus nutzen

### „Zertifikat abgelaufen"
- Bevorstehende Zertifikate im BTP Keystore identifizieren
- Erneuerung 30 Tage vorher starten
- CA-spezifische Verfahren

### „Cloud Connector verbindet nicht"
- Outbound-443-Firewall
- Region-Host des Subaccounts (z. B. eu10)
- Virtual-Host-Mapping (intern vs extern)

## 🔧 Empfohlene Muster

### S/4 → SuccessFactors Sync
1. S/4 ABAP CDS View freigegeben
2. CPI iFlow: S/4 OData → Mapping → SFSF OData
3. SFSF Write API
4. Error → E-Mail/Slack-Alert; JMS-Queue oder Data Store für die Wiederverarbeitung vorsehen

### MT940 Bankdatei-Parsing
1. SFTP-Polling (Sender-Adapter)
2. Integrität und Zeichensatz prüfen, Original archivieren
3. Datei an einen für S/4 lesbaren Ort liefern
4. Import in S/4 mit FF_5 (Format MT940)

### Datasphere → SAC
1. Analytic Model in Datasphere Space gestalten
2. SAC Live Connection
3. Model in Story konsumieren

## 📚 Referenzen

- `references/iflow-patterns.md` — iFlow-Designmuster (TBD)
- `references/datasphere-modeling.md` — Datasphere-Modellierung (TBD)
- `../../../../../sap-btp/skills/sap-btp/SKILL.md` — BTP-Umgebung
- `../../../../../sap-sac/skills/sap-sac/SKILL.md` — SAC-Integration
- `../../../../../sap-sfsf/skills/sap-sfsf/SKILL.md` — SFSF-Integration

## ⚠️ Nicht im Umfang

- BW/4HANA On-Prem Data Warehouse (BW)
- Nicht-SAP-iPaaS (Boomi, MuleSoft, Workato)
- PO/PI (On-Premise-Generation — Mainstream-Wartung bis Ende 2027; Umstieg auf Integration Suite planen)
