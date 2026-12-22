<!-- Claude-authored draft (community review welcome) -->

# sap-pp Schnellanleitung (Deutsch)

## 🔑 Umgebungsabfrage
1. Fertigungsart (Diskret / Prozess / Serien / KANBAN)
2. MRP-Verfahren (Klassisches MRP / MRP Live — S/4)
3. Werk & Produktionsorganisation (nutzerseitig)

## 📚 Essentials

### Stammdaten
- **CS01/CS02**: Stückliste (BOM)
- **CA01/CA02**: Arbeitsplan (Routing)
- **CR01/CR02**: Arbeitsplatz
- **MD04**: Bedarfs-/Bestandsliste

### MRP
- **MD01**: MRP-Lauf (gesamt — nicht während der Betriebszeit)
- **MD02**: MRP-Lauf (Einzelmaterial, mehrstufig)
- **MD03**: MRP-Lauf (Einzelmaterial, einstufig)
- **MD41/MD43**: MPS-Lauf (Einzelmaterial, mehrstufig / interaktiv)
- S/4HANA: **MRP Live** (CDS + HANA Push-down)

### Fertigungsaufträge
- **CO01/CO02**: Fertigungsauftrag anlegen/ändern
- **CO11N**: Rückmeldung (Confirmation)
- **CO13**: Rückmeldung stornieren
- **COGI**: fehlerhafte automatische Warenbewegungen nachbearbeiten

### Serienfertigung
- **MFBF**: Backflush
- **MF50**: Plantafel

## 🇩🇪 Deutsche Lokalisierung
- **Fertigungsstarke Regionen** — PP ist Kernmodul
- **Lohnbearbeitung** (Subcontracting) komplex — eigene Vergabe mit Beistellung und Fertigung im Kundenauftrag unterscheiden
- **Liefersteuerung** oft streng (OEM-Lieferantenstandards, z. B. Automotive)

## ⚠️ Hinweise
- Gesamt-MRP (MD01) nur **außerhalb der Betriebszeit**
- SAP pflegt den Low-Level-Code bei Stücklistenänderungen automatisch; bei Inkonsistenzen mit **DISCALC** neu berechnen
