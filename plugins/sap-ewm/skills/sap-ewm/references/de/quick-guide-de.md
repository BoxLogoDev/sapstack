<!-- Claude-authored draft (community review welcome) -->

# sap-ewm Schnellanleitung (Deutsch)

## 🔑 Umgebungsabfrage

Vor SAP-EWM-Arbeit (Enhanced Warehouse Management) klären:

### 1. SAP-Plattform & Deployment
- **S/4HANA On-Premise**: EWM 2020+ empfohlen
- **RISE (Private Cloud)**: volles EWM + Auto-Update
- **Cloud Public Edition**: eingeschränktes EWM (nur Basis)

### 2. EWM-Deployment-Architektur
- **Embedded**: gleiche Instanz wie S/4HANA (klein/mittel)
- **Decentralized**: unabhängige Instanz + RFC (groß, empfohlen > 5.000 Positionen/Tag)

### 3. DC-Größe & Komplexität
- Tagesvolumen (Ein-/Ausgangspositionen)
- Multi-Lagerstrategie (FIFO/LIFO), Cross-Dock, Retourenzentrum
- MM/SD/TM-Integrationstiefe

### 4. Lokale Anforderungen
- **E-Commerce**: Same-/Next-Day → automatisiertes Picking/Sortieren
- **Regulierung**: Lieferadressen-Verschlüsselung, e-Liefernachweis (Carrier-Integration)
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

Ablauf: MM PO → EWM → /SCWM/PRDI Inbound Delivery → Scan + QC → /SCWM/TODLV_I Auto-Bin → RF-Bestätigung.

### Ausgang
| T-Code | Funktion |
|--------|------|
| **/SCWM/WAVE** | Wellenplanung & -ausführung |
| **/SCWM/TODLV_O** | Kommissionier-Lageraufgaben anlegen (ohne Welle) |
| **/SCWM/PACK** | Packen & Label |
| **/SCWM/PRDO** | Auslieferungsauftrag, Warenausgang buchen |

Ablauf: SD SO → EWM → /SCWM/WAVE Gruppierung → /SCWM/RFUI (Barcode) → /SCWM/PACK Kartonvorschlag → /SCWM/PRDO Warenausgang → Carrier-Liefernachweis.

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

### Online-Fulfillment-Center Tagesbetrieb
- Vormittag (06-12): Eingangsfokus — /SCWM/PRDI + /SCWM/TODLV_I (Ziel: Eingang→Bin < 2h)
- Mittag (12-17): Picking-Fokus — /SCWM/WAVE in 3-4 Wellen, parallel /SCWM/RFUI + /SCWM/PACK (300-500 Pos/h)
- Abend (17-22): Carrier-Abholung — /SCWM/PRDO + VLPOD (Liefernachweis-API → Kundentracking)

### Automatisierungs-Integration
- Sorter: /SCWM/PACK Sorter-Ausgangsanweisung
- AS/RS: /SCWM/TODLV_I Auto-Bin-Zuweisung

### Retourenzentrum
- /SCWM/PRDI (separater Retouren-Zone-Bin) → QC → Wiederausgabe oder Verschrottung
- Hohe E-Commerce-Retourenquote → dedizierte Verfolgung essenziell

### Adress-Datenschutz (DSGVO)
- Lieferadresse verschlüsseln; Picking-Team sieht nur Liefernachweis-Nummer
- Adressen nach Aufbewahrungsfrist löschen

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| Vorteil | einfach, kostengünstig | hoher Durchsatz, unabhängig, skalierbar |
| Nachteil | hohe Systemlast, begrenzte Skalierung | komplexe Konfig, RFC-Management |
| Empfehlung | DC < 2.000 Pos/Tag | DC > 5.000 Pos/Tag |

Referenzarchitektur: S/4HANA (Core) → RFC/OData → EWM (Decentralized) → API/EDI → TM → Sorter/RF/Carrier-System.

## Häufige Probleme

| Symptom | Ursache | Diagnose | Fix |
|---------|--------|----------|-----|
| Picking-Verzögerung (Wellenstau) | Bin-Mangel/Item-Platzierung | /SCWM/MON | Put-away optimieren (FIFO) |
| Liefernachweis nicht verknüpft | Warenausgang nicht gebucht/Carrier-API | /SCWM/PRDO, VLPOD | Carrier-API prüfen |
| RF-Fehler (Ware nicht gefunden) | Scan-Daten-Mismatch | RF-Log | Barcode prüfen |
| Bestandsdifferenz | unbestätigter WE/WA | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | offene WE/WA buchen, Cycle Count |
| Performance-Degradation | Volumen > Kapazität | /SCWM/MON, ST03N | Wellengröße/Scaling |

## 📊 KPI
- Eingangsdurchsatz (100-200/h)
- Picking-Genauigkeit (/SCWM/MON Fehler < 0,5%)
- Lieferzeit (Auftrag → Liefernachweis < 30 Min)
- Bestandsgenauigkeit (> 99,5%)
- Systemverfügbarkeit (99,9% SLA)

## Prozessflüsse (Process Flows)

Inbound:
```
MM PO → EWM Auto-Transfer
/SCWM/PRDI: Inbound Delivery registrieren
Scan + QC → bei Abweichung Retourenanweisung
/SCWM/TODLV_I: Auto-Bin-Zuweisung → RF-Bestätigung
```

Outbound:
```
SD SO → EWM Auto-Transfer
/SCWM/WAVE: in 3-4 Wellen gruppieren
/SCWM/RFUI: Kommissionierung (Barcode) → RF-Scan-Bestätigung
/SCWM/PACK Kartonvorschlag → /SCWM/PRDO Warenausgang → Carrier-Liefernachweis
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
S/4HANA (Core) → RFC/OData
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
- `references/img/ewm-configuration.md` — IMG-Setup
- `docs/enterprise/ewm-operations-korea.md` — Betriebsleitfaden
