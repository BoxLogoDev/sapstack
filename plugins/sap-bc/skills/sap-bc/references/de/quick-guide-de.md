<!-- Claude-authored draft (community review welcome) -->

# sap-bc Schnellanleitung (Deutsch)

> Lokaler BC-Berater-Kontext. Globale Basis-Themen → siehe `sap-basis`.

## 🔑 Umgebungsabfrage (lokaler Kontext zuerst)
1. Deployment: On-Prem / RISE / netzwerksegmentiert (geschlossenes Netz)
2. Lokalisierung: Länderversion / E-Rechnung / e-Document
3. DB: HANA (Locale-Einstellungen) / Oracle (NLS_LANG)
4. SAPGUI-Sprache: lokal / EN / gemischt

## 🇩🇪 Deutsche BC-Themen — Top 10

### 1. Codepage-Dump (CONVT_CODEPAGE)
- Symptom: `CONVT_CODEPAGE` ABAP-Dump
- Ursache: Unicode-Konvertierungsfehler (Legacy Non-Unicode)
- Fix: SAP Note 1929350, passende Codepages für Dateien und RFC; das von der Installation gesetzte `NLS_LANG` beibehalten

### 2. STMS-Import-Fehler 8
- Ursache: fehlender Vorgängertransport, Dictionary-Aktivierungsfehler, Syntaxfehler
- Log: Schrittprotokolle und `ALOG` in `/usr/sap/trans/log/`
- Fix: Objekt korrigieren und erneut importieren; fehlen nur Texte einer Sprache, installierte Sprachen prüfen (SMLT)

### 3. E-Rechnung-Integration (STRUST)
- **CA-Kette** des Partnerservers registrieren
- Zertifikat für die digitale Signatur: von länderspezifischen Zertifizierungsstellen
- **TLS 1.2+ erforderlich** (lokale Sicherheitsrichtlinie/BSI)
- Web Dispatcher `ssl/ciphersuites` härten

### 4. Kernel-Upgrade in segmentiertem Netz
1. Download vom SAP Launchpad im externen Netz
2. SHA256-Hash-Prüfung
3. Freigabe Informationssicherheitsteam
4. Verschlüsselter USB-Transfer
5. Internes `/usr/sap/<SID>/SYS/exe/` ersetzen

### 5. SAPGUI-Zeichensalat
- Unterstütztes SAP-GUI-Release (8.x)
- Windows „Sprache für Nicht-Unicode-Programme"
- Prüfen, ob die SAP-GUI-Schrift die Sprache unterstützt

### 6. SOX/ISA-[DE]-315-Berechtigungs-Rezertifizierung
- Regelmäßiges (z. B. quartalsweises) PFCG-Rollen-Review
- SUIM / S_BCE_68001398
- SoD-Matrix-Management (FI/MM)

### 7. Lokaler SAP-Support (OSS)
- Bei lokalem SAP-Support (Landessprache) eröffnen
- Lokalisierungsthemen über lokales Support-Team
- Priority Very High (Produktion down) → 24/7

### 8. HANA-Locale
- Sortieren mit ABAP `SORT ... AS TEXT`
- CDS-Textviews: `@Semantics.language`, `@Semantics.text`
- SAPGUI- vs Fiori-Rendering-Unterschiede

### 9. ChaRM-Workflow
- Urgent Changes brauchen Begründung und Nachweis der späteren Genehmigung
- Genehmigungspfad auf lokales Org-Chart gemappt
- Benannte Vertreter für Genehmigungen an Wochenenden und Feiertagen

### 10. Lokale SaaS-Integration
- Länderspezifische Buchhaltungs-SaaS (z. B. DATEV) — viele Legacy-Connectors
- Firewall/IP-Whitelist je Kunden-Sicherheitsrichtlinie
- SMICM-Log bei Proxy prüfen

## 📚 Häufige T-Codes
| T-Code | Verwendung |
|--------|------|
| STRUST | SSL-Zertifikatsverwaltung |
| SMICM | ICM (HTTP) Monitor |
| STMS | Transportverwaltung |
| PFCG | Rollenverwaltung |
| SUIM | Berechtigungsinformationssystem |
| SU53 | Berechtigungsfehler-Trace |
| SM59 | RFC-Destination |
| SM21 | Systemprotokoll |
| ST22 | Dump-Analyse |
| RZ20 | CCMS (Monitoring) |

## ⚠️ Verboten
- ❌ Produktive SE16N-Direktbearbeitung (SOX-Verstoß)
- ❌ STMS Forced Import (Missbrauch der tp Unconditional Modes)
- ❌ Private Schlüssel ungeschützt als OS-Datei speichern
- ❌ Kernel-Upgrade ohne Backup + Neustart-Test

## 📖 Verwandt
- `../../SKILL.md` — vollständiger Inhalt
- `sap-basis` — globale Basis-Themen
- `sap-s4-migration` — Kernel/Unicode-Konvertierung
