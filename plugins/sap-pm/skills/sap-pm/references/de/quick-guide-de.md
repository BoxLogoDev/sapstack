<!-- Claude-authored draft (community review welcome) -->

# SAP PM Schnellanleitung (Deutsch)

## Umgebungsabfrage
1. SAP-Release (ECC EhP / S/4HANA-Jahr)
2. Deployment-Modell (On-Premise / RISE / Cloud PE)
3. Planungswerk (Planning Plant)
4. Branche (Fertigung, Chemie, Energie, Versorgung)

## Wichtige T-Codes

### Equipment-Stammdaten
| T-Code | Verwendung |
|--------|------|
| IE01 | Equipment anlegen |
| IE02 | Equipment ändern |
| IE03 | Equipment anzeigen |
| IL01 | Technischen Platz anlegen |
| IL02 | Technischen Platz ändern |

### Instandhaltungsmeldung (Notification)
| T-Code | Verwendung |
|--------|------|
| IW21 | Meldung anlegen (Störungsmeldung) |
| IW22 | Meldung ändern |
| IW28 | Meldungsliste |
| IW29 | Meldungsliste anzeigen |

### Instandhaltungsauftrag (Maintenance Order)
| T-Code | Verwendung |
|--------|------|
| IW31 | Auftrag anlegen (Arbeitsauftrag) |
| IW32 | Auftrag ändern |
| IW38 | Auftragsliste |
| IW39 | Auftragsliste anzeigen |

### Vorbeugende Instandhaltung
| T-Code | Verwendung |
|--------|------|
| IP01 | Wartungsplan anlegen |
| IP10 | Wartungsplan terminieren |
| IP30 | Fälligkeitsüberwachung |
| IA01 | Equipment-Arbeitsplan anlegen |

### Abrechnung / KPI
| T-Code | Verwendung |
|--------|------|
| KO88 | Auftragsabrechnung |
| IK11 | Messbeleg anlegen (Zählerstand) |

## Deutsche Lokalisierung

### Arbeitsschutzrecht
- Aufbewahrung der Anlagenprüfhistorie: Fristen nach geltendem Recht prüfen
- Betreiberverantwortung: verschärfte Anlagensicherheitspflicht
- Gesetzliche Prüfzyklen in vorbeugende Wartungspläne aufnehmen

### Fertigungsanlagen-Management
- MES-Integration: Anlagenstatus → Meldung über eine Schnittstelle (Eigenentwicklung)
- 3-Schicht-Betrieb: Schichtübergabe-Protokoll je Anlage
- Fremdwartung: externer Vorgang im Auftrag → Bestellung → Wareneingang oder Leistungserfassung (ML81N)

### KPI
- MTBF (mittlere Betriebsdauer zwischen Ausfällen): höher = besser
- MTTR (mittlere Reparaturdauer): niedriger = besser
- OEE (Gesamtanlageneffektivität): Verfügbarkeit × Leistung × Qualität

## Verwandt
- `../../SKILL.md` — vollständiger Inhalt
- `/plugins/sap-mm/skills/sap-mm/SKILL.md` — Material/Ersatzteile
- `/plugins/sap-co/skills/sap-co/SKILL.md` — Instandhaltungskosten
