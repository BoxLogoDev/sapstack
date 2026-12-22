<!-- Claude-authored draft (community review welcome) -->

# sap-ewm Schnellanleitung (Deutsch)

## 🔑 Umgebungsabfrage

Vor SAP-EWM-Arbeit (Extended Warehouse Management) klären:

### 1. SAP-Plattform & Deployment
- **S/4HANA On-Premise**: Embedded EWM seit 1610, dezentrales EWM auf S/4HANA ab 1809 FPS
- **RISE (Private Cloud)**: EWM verfügbar, Upgrades plant der Kunde
- **Cloud Public Edition**: anderer Funktionsumfang im Warehouse Management (Scope Items prüfen)

### 2. EWM-Deployment-Architektur
- **Embedded**: gleiche Instanz wie S/4HANA 
- **Decentralized**: unabhängige Instanz + RFC/ALE (unabhängiger Betrieb oder hohes Volumen)

### 3. DC-Größe & Komplexität
- Tagesvolumen (Ein-/Ausgangspositionen)
- Multi-Lagerstrategie (FIFO/LIFO), Cross-Dock, Retourenzentrum
- MM/SD/TM-Integrationstiefe

### 4. Lokale Anforderungen
- **E-Commerce**: Same-/Next-Day → automatisiertes Picking/Sortieren
- **Regulierung**: Schutz der Lieferadressen, e-Liefernachweis (Carrier-Integration)
- **Betrieb**: Nacht-/24h-Betrieb → Systemstabilität kritisch

## 📚 Wichtige T-Codes & Rollen

### Monitoring
| T-Code | Funktion |
|--------|------|
| **/SCWM/MON** | Integriertes Monitoring-Dashboard |
| **/SCWM/LS03** | Lagerplatz anzeigen |

### Eingang
| T-Code | Funktion |
|--------|------|
| **/SCWM/PRDI** | Anlieferung bearbeiten, Wareneingang buchen |
| **/SCWM/TODLV_I** | Einlagerungs-Lageraufgaben anlegen |
| **/SCWM/TO_CONF** | Lageraufgabe quittieren (Desktop) |

Ablauf: MM PO → Anlieferung → EWM (/SCWM/PRDI) → Scan + QC → /SCWM/TODLV_I Auto-Bin → RF-Bestätigung.

### Ausgang
| T-Code | Funktion |
|--------|------|
| **/SCWM/WAVE** | Wellenplanung & -ausführung |
| **/SCWM/TODLV_O** | Kommissionier-Lageraufgaben anlegen (ohne Welle) |
| **/SCWM/PACK** | Packen & Label |
| **/SCWM/PRDO** | Auslieferungsauftrag, Warenausgang buchen |

Ablauf: SD SO → Auslieferung → EWM → /SCWM/WAVE Gruppierung → /SCWM/RFUI (Barcode) → /SCWM/PACK Verpacken → /SCWM/PRDO Warenausgang → Carrier-Liefernachweis.

### RF / Mobil
| T-Code | Funktion |
|--------|------|
| **/SCWM/RFUI** | RF-Terminal Basis |
| **/SCWM/RSRC** | Ressourcen pflegen (Benutzer, Stapler) für RF |

### Abrechnung / Schnittstelle
| T-Code | Funktion |
|--------|------|
| **/SCWM/PI_CREATE, /SCWM/PI_PROCESS** | Inventur (anlegen / bearbeiten) |
| **/SCWM/TU** | Transporteinheit (Verladung, TM-Anbindung) |
| **VLPOD** | Liefernachweis (ERP-Lieferung) |

## 🇩🇪 Deutsche Lokalisierung

### Online-Fulfillment-Center Tagesbetrieb (Beispielwerte)
- Vormittag (06-12): Eingangsfokus — /SCWM/PRDI + /SCWM/TODLV_I (Ziel: Eingang→Bin < 2h)
- Mittag (12-17): Picking-Fokus — /SCWM/WAVE in 3-4 Wellen, parallel /SCWM/RFUI + /SCWM/PACK (300-500 Pos/h)
- Abend (17-22): Carrier-Abholung — /SCWM/PRDO + VLPOD (Liefernachweis-API → Kundentracking)

### Automatisierungs-Integration
- Sorter, Fördertechnik, AS/RS: Materialflusssystem (SPS-Anbindung) oder WCS-Schnittstelle

### Retourenzentrum
- /SCWM/PRDI (separater Retouren-Zone-Bin) → QC → Wiederausgabe oder Verschrottung
- Hohe E-Commerce-Retourenquote → dedizierte Verfolgung essenziell

### Adress-Datenschutz (DSGVO)
- Lieferadresse schützen; Kommissionierrollen erhalten keinen Zugriff darauf
- Adressen nach Aufbewahrungsfrist löschen

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| Vorteil | einfach, keine Stammdatenreplikation | hoher Durchsatz, unabhängig, skalierbar |
| Nachteil | teilt Ressourcen und Downtime mit dem ERP | komplexe Konfig, Schnittstellen-Monitoring |
| Empfehlung | Lager kann mit dem ERP laufen | 24h-Betrieb, mehrere ERPs, hohes Volumen (per Sizing entscheiden) |

Referenzarchitektur: S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data) → EWM (Decentralized) → API/EDI → TM → Sorter/RF/Carrier-System.

## Häufige Probleme

| Symptom | Ursache | Diagnose | Fix |
|---------|--------|----------|-----|
| Picking-Verzögerung (Wellenstau) | Bin-Mangel/Item-Platzierung | /SCWM/MON | Nachschub (/SCWM/REPL) und Lagertypfindung prüfen |
| Liefernachweis nicht verknüpft | Warenausgang nicht gebucht/Carrier-API | /SCWM/PRDO, VLPOD | Carrier-API prüfen |
| RF-Fehler (Ware nicht gefunden) | Scan-Daten-Mismatch | RF-Log | Barcode prüfen |
| Bestandsdifferenz | unbestätigter WE/WA | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | offene WE/WA buchen, Cycle Count |
| Performance-Degradation | Volumen > Kapazität | /SCWM/MON, ST03N | Wellengröße/Scaling |

## 📊 KPI (Zielwerte sind Beispiele)
- Eingangsdurchsatz (100-200/h)
- Picking-Genauigkeit (/SCWM/MON Fehler < 0,5%)
- Lieferzeit (Auftragsanlage → Druck des Versandscheins < 30 Min)
- Bestandsgenauigkeit (> 99,5%)
- Systemverfügbarkeit (99,9% SLA)

## Prozessflüsse (Process Flows)

Inbound:
```
MM PO → Anlieferung → Verteilung an EWM
/SCWM/PRDI: Anlieferung prüfen, Wareneingang buchen
Scan + QC → bei Abweichung Retourenanweisung
/SCWM/TODLV_I: Auto-Bin-Zuweisung → RF-Bestätigung
```

Outbound:
```
SD SO → Auslieferung → Verteilung an EWM
/SCWM/WAVE: in 3-4 Wellen gruppieren
/SCWM/RFUI: Kommissionierung (Barcode) → RF-Scan-Bestätigung
/SCWM/PACK Verpacken → /SCWM/PRDO Warenausgang → Carrier-Liefernachweis
```

RF-Arbeit:
```
1. Login → Arbeitstyp wählen (Eingang / Kommissionierung / Packen)
2. Produkt-Barcode scannen oder Ort eingeben
3. System vergleicht Sollmenge → bestätigen oder warnen
4. Bestätigen: RF-Taste → sofortige Server-Aktualisierung
```

Tagesbetrieb:
```
06-12 Eingang: /SCWM/PRDI + /SCWM/TODLV_I
12-17 Picking: /SCWM/WAVE + /SCWM/RFUI + /SCWM/PACK
17-22 Versand: /SCWM/PRDO + VLPOD Carrier-Abholung
```

Referenzarchitektur:
```
S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data)
  → EWM (Decentralized) → API/EDI
  → TM → Sorter / RF / Carrier-System
```

Retouren:
```
Kundenretoure → /SCWM/PRDI (Retouren-Zone-Bin)
QC → gut: Wiederausgabe / Defekt: Verschrottung/Rücksendung
In /SCWM/MON verfolgen; Adresse nach Frist löschen
```

## Verwandt
- `../../SKILL.md` — vollständiger EWM-Leitfaden
- `../img/overview.md` — IMG-Setup
- `../best-practices/operational.md` — Betriebsleitfaden
