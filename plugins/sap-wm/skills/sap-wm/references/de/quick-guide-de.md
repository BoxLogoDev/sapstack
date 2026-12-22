<!-- Claude-authored draft (community review welcome) -->

# sap-wm Schnellanleitung (Deutsch)

## 🔑 Umgebungsabfrage

Vor SAP-WM-Arbeit (Warehouse Management) klären:

### 1. SAP-Release & Support
- **ECC 6.0**: WM voll unterstützt
- **S/4HANA**: WM ist **veraltet** — Zwangsumstieg auf EWM

### 2. WM-Konfigurationsmodus
- **Standard WM**: Bestandsführung je Lagerplatz (Quants), Ein-/Auslagerungsstrategien
- **Lean WM**: keine Bestandsführung auf Platzebene; Transportaufträge nur als Kommissionierlisten

### 3. Barcode/RF-Setup
- RF-Terminal-Nutzung
- Barcodedrucker & Label-Policy
- Mobilfunk-Abhängigkeit

### 4. Logistikumgebung
- **E-Commerce-Versand**: B2C hohes Tagesvolumen
- **B2B-Distribution**: Massen-WE/WA
- **Retourenzentrum**: Retouren + Qualitätsprüfung

## 📚 Wichtige T-Codes & Rollen

### Wareneingang (Inbound)
| T-Code | Funktion |
|--------|------|
| **MIGO** | Wareneingang buchen (erzeugt den Transportbedarf, TB) |
| **LT04** | Einlagerungs-Transportauftrag (TA) zum TB anlegen |
| **LT12** | TA quittieren |
| **LT15** | TA stornieren |

Ablauf: MIGO mit PO-Referenz → TB → LT04 mit Bin-Vorschlag → LT12 oder RF-Quittierung (Platzbestand aktualisiert).

### Lagerung (Storage)
| T-Code | Funktion |
|--------|------|
| **LX02** | Bestandsliste |
| **LS24 / LS25** | Quants je Material / je Lagerplatz |

LX02: aktueller Bestand je Bin inkl. Bestandsqualifikation (Q-, Sperrbestand). Langsamdreher: LX14 (Bewegungshäufigkeit).

### Warenausgang (Outbound)
| T-Code | Funktion |
|--------|------|
| **LT03** | Kommissionier-TA zur Lieferung anlegen |
| **VL02N** | Warenausgang buchen |
| **VL06G** | Lieferungen zur Warenausgangsbuchung |

Ablauf: Lieferung → LT03 Kommissionier-TA (Druck mit LT31) → kommissionieren + TA quittieren (LT12 oder RF) → VL02N Warenausgang → Bestandsabbau in IM und FI.

## 🇩🇪 Deutsche Lokalisierung

### Online-DC-Tagesbetrieb
- Tagesvolumen: große Fulfillment-Center
- Vormittag WE (MIGO) + Kommissionier-Vorbereitung (LT03) → Nachmittag Kommissionierung + WA (VL02N) → Abend Carrier-Abholung + Abschluss

### Barcode/RF-Betrieb
- Barcode-Label Auto-Druck bei WE → an Bin anbringen
- RF-Terminal: Lager-Team Echtzeit-Kommissionier-/WA-Scan
- Netzwerkzuverlässigkeit: schwache WiFi-Zonen ggf. Offline-Modus

### Retourenabwicklung
- Prozess: Kundenretoure → WE → Qualitätsprüfung → Wiederausgabe oder Verschrottung
- Separate Retouren-Zone-Bins, in LX02 verfolgt
- Hohe E-Commerce-Retourenquote → effiziente WM-Abwicklung essenziell

## ⚠️ WM vs EWM & Umstellung

| Element | WM (ECC) | EWM (S/4HANA) |
|---------|---------|--------------|
| Support | ✓ (ECC EOL ~2027) | ✓ (empfohlen) |
| Skalierbarkeit | mittel | hoch (Multi-Lager) |
| Barcode/RF | Basis | erweitert (DAS, mobil) |
| Mobile App | begrenzt | voll |
| Integration | MM/SD | MM/SD/TM voll |

Umstellung: ECC+WM → S/4HANA+EWM empfohlen (6-12 Monate, Team-Nachschulung).

## Häufige Probleme

| Symptom | Ursache | Diagnose | Fix |
|---------|--------|----------|-----|
| WE-Verzögerung | Bin-Fehler/Zuweisung | LB10 (offene TBs) | Platzbestand/Sperren prüfen, Einlagerungsstrategie im Customizing korrigieren |
| Fehlender WA | Warenausgang nicht gebucht | VL06G | offene Kommissionier-TAs quittieren, dann gesammelt buchen |
| Barcode-Fehler | RF-Akku/Netz | Terminal-Log | WiFi prüfen, laden |
| Bestandsdifferenz | nicht quittierte TAs | LX23 (IM vs WM), LX02 vs physisch | TAs quittieren, Cycle Count (LX26) |

## 📊 KPI
- WE-Durchsatz (MIGO Tagesanzahl)
- WA-Genauigkeit (VL02N Fehlerrate, Ziel < 1%)
- Bestandsgenauigkeit (LX02 vs physisch, Ziel < 0,5%)

## Prozessflüsse (Process Flows)

Eingang (MIGO → LT04 → LT12):
```
1. MIGO: WE erfassen (PO-Referenz)
2. WE-Menge eingeben/scannen → TB entsteht
3. LT04: Bin Auto-Vorschlag oder manuell
4. LT12: TA quittieren → Platzbestand aktualisiert
```

Ausgang (LT03 → LT12 → VL02N):
```
1. Lieferung aus SO angelegt
2. LT03: Kommissionier-TA (Druck oder RF)
3. Lager: kommissionieren + scannen → TA quittieren (LT12 oder RF)
4. VL02N: Warenausgang → Bestandsabbau in IM und FI
```

Tagesbetrieb:
```
Vormittag: WE (MIGO) + Kommissionier-Vorbereitung (LT03)
Nachmittag: Kommissionierung + WA (VL02N)
Abend: Carrier-Abholung + Abschluss
```

S/4HANA-Umstellung:
```
Jetzt: ECC 6.0 + WM
Option 1: ECC behalten (bis ~2027 EOL) — Risiko: keine neue Technik
Option 2: S/4HANA + EWM (empfohlen) — 6-12 Monate Projekt
```

## Verwandt
- `../../SKILL.md` — vollständiger WM-Leitfaden
- `docs/enterprise/wm-ewm-migration.md` — S/4HANA-Umstellung
- `references/img/wm-configuration.md` — IMG-Setup
