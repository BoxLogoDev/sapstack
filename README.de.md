<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-en.png" alt="Ms. Standard, das sapstack-Maskottchen, mit Kaffeebecher, halbem Lächeln und erhobener Hand" width="360" />

**„Das ist Standard, das geht nicht. … Moment mal, irgendwie kriegen wir das hin.“**<br />
<sub>Ms. Standard. Früher hat sie den Satz in der Buchhaltung gehört. Heute arbeitet sie im SAP-Betrieb und muss ihn selbst sagen. ([Über sie](MASCOT.md#in-english), Englisch)</sub>

SAP-Wissen für Entwicklung und Betrieb, für KI-Coding-Tools

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

Wer SAP-Arbeit an eine KI gibt, bekommt manchmal erfundene T-Codes oder ein „behoben“, das niemand geprüft hat. sapstack ist ein Open-Source-Plugin, mit dem die KI so arbeitet wie ein SAP-Team.

- **Entwicklung**: ABAP, Customizing und Transporte, Schritt für Schritt von der Anforderung bis zum Nachweis. Zuerst wird geprüft, ob der Standard reicht.
- **Betrieb**: Störungen über Hypothese, Prüfung, Korrektur und Rollback eingrenzen. Eine SAP-Verbindung ist nicht nötig.
- **Wissen**: T-Codes, Geschäftsabläufe und Unterschiede zwischen ECC und S/4HANA für 23 Module.

## Installation

Zwei Zeilen in Claude Code. Damit sind alle Module, Agenten, Befehle und der Entwicklungs-Stack installiert.

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

Danach einfach in eigenen Worten fragen. Eine Aufgabe übergeben Sie so:

```
/sapstack:standard-mode Kundenauftrag ohne Warenempfänger soll sich nicht sichern lassen. S/4HANA 2023, On-Premise
/sapstack:sap-dev-help Ich weiß nicht, womit ich anfangen soll
F110 ist gelaufen, aber ein Kreditor zeigt 'No valid payment method'
```

- Nur ein Modul nötig? Dann ersetzen Sie die zweite Zeile zum Beispiel durch `/plugin install sap-fi@sapstack`. **Wählen Sie entweder `sapstack` oder einzelne Module.** Mit beidem erscheint jeder Skill doppelt.
- Ein einzelnes Modul enthält nur seinen eigenen Skill. Die Berater-Agenten, die Befehle und `data/` gibt es nur mit `sapstack`.
- Vor Befehlen steht der Plugin-Name, zum Beispiel `/sapstack:sap-fi-closing`.
- Neu hier? Siehe [5-Minuten-Start](docs/quickstart-5min.md) (Koreanisch).

## Entwicklungs-Stack

Es gibt einen Einstieg: `/sapstack:standard-mode` (Ms.-Standard-Modus). Er wählt das passende Playbook und arbeitet dessen Schritte als To-do-Liste ab.

| Situation | Playbook |
|---|---|
| Wie funktioniert das, geht das überhaupt? | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| Defekt, Dump, zu langsam | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| Etwas ändern oder neu bauen | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| Nach S/4HANA umziehen oder aufräumen | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| Prüfen und transportieren | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

Skills lassen sich auch einzeln aufrufen.

| Skill | Beantwortet die Frage |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | Standard, Customizing, Erweiterung oder Eigenentwicklung, und was kostet es? |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | Welcher Test muss vor der Korrektur fehlschlagen? |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | Welche Eingabe bringt diese Änderung zu Fall? |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | Was macht dieser Transport anderswo kaputt, und wie kommt man zurück? |

Jede Aussage, auf der eine Entscheidung beruht, trägt eine Evidenzstufe: gehört (said), gelesen (read), mit einem Werkzeug geprüft (checked), in DEV gelaufen (ran in DEV), im Zielsystem beobachtet (observed in target). „Behoben“ gibt es erst auf der letzten Stufe.

Er schreibt ABAP und Tests für DEV oder ein abapGit-Repository. Gemeinsam genutzte Objekte aktivieren, freigeben und importieren bleibt Sache eines Menschen. In QAS und PRD wird nie geschrieben. Mehr dazu: [Entwicklungsleitfaden](docs/sap-dev.md) (Koreanisch)

Der Aufbau orientiert sich an [pstack](https://github.com/cursor/plugins/tree/main/pstack) von Lauren Tan (MIT). Texte und SAP-Inhalte wurden für sapstack neu geschrieben.

## Betrieb: Evidence Loop

Eine Störung wird in vier Runden eingegrenzt, nicht in einer für gelöst erklärt. Zu jeder Hypothese gehört eine Bedingung, die sie widerlegt. Zu jeder Korrektur gehört ein Rollback-Plan.

```
Symptom       „Ich buche in MIGO einen Wareneingang und es klappt einfach nicht“
1 Aufnahme    Fragt nach Release, Bewegungsart, M7-Meldungsnummer und Meldungstext
2 Hypothesen  A. Materialperiode nicht offen. Entfällt, wenn die aktuelle Periode in MMRV passt
              B. Kontenfindung (OBYC) fehlt. Entfällt, wenn die Meldung die Periode betrifft
3 Prüfung     Der Betrieb sieht in MMRV nach und meldet das Ergebnis
4 Bestätigung A trifft zu. Die zuständige Person prüft Buchungskreis und Periode, dann MMPV.
              Ein Periodenwechsel ist schwer rückgängig zu machen. Das wird vorher gesagt
```

Für häufige Situationen gibt es Befehle. Alle 22 stehen im [Workflow-Leitfaden](docs/workflow.md) (Koreanisch).

| Situation | Einstieg |
|---|---|
| Monats-, Quartals- und Jahresabschluss | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| Wareneingang, Zahllauf, koreanische E-Steuerrechnung | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| Transportfehler, Performance, S/4HANA-Readiness | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| IMG-Customizing, Stammdaten | `sap-img-guide` · `sap-master-data-check` |
| Diagnose über mehrere Runden | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| Modul unklar oder neu bei SAP | Agent `sap-tutor` |

## Module

| Bereich | Plugins |
|---|---|
| Finanzen | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| Logistik | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| Personal | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| Technik | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| Cloud, Integration, Handel | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| Diagnose | [sap-session](plugins/sap-session/) |

Zu jedem Modul gibt es einen englischen Skill und Kurzanleitungen auf Koreanisch, Englisch, Chinesisch, Japanisch, Deutsch und Vietnamesisch. Dazu kommen 76 IMG-Anleitungen für 16 Module. `sap-bc` behandelt koreanische Basis-Themen wie Netztrennung, E-Steuerrechnung und K-SOX.

Gemeinsame Daten liegen in [`data/`](data/): ein T-Code-Register, 90 Symptome (Koreanisch und Englisch, etwa ein Viertel auch auf Japanisch, Chinesisch, Deutsch und Vietnamesisch), 101 SAP-Hinweise und KBAs, Synonyme, eine Abschlussreihenfolge mit 24 Schritten und 3 Branchen. [`country/`](country/) deckt 6 Länder ab.

## Andere Tools

| Tool | So geht es |
|---|---|
| Codex CLI, Copilot, Cursor, Continue.dev, Aider, Kiro, Cody, Windsurf, JetBrains AI | Repository klonen. Es enthält für jedes Tool eine Anweisungsdatei. [Anleitung je Tool](docs/multi-ai-compatibility.md) (Koreanisch) |
| Claude Desktop und andere MCP-Clients | `npm install -g @boxlogodev/sapstack-mcp`. 20 Tools, 10 Prompts, gespeicherte Sitzungen |
| VS Code | Erweiterung für Evidence-Loop-Sitzungen. Noch nicht im Marketplace, der Quellcode liegt in [`extension/`](extension/) |

Das npm-Paket wird getrennt veröffentlicht. Weder das Paket noch die VS-Code-Erweiterung enthält bisher den Entwicklungs-Stack.

## Grenzen

- Eine SAP-Verbindung ist nicht enthalten. Ein vorhandenes ADT- oder MCP-Werkzeug mit DEV-Verbindung wird nur auf DEV benutzt.
- Für den Entwicklungs-Stack gibt es noch keinen dokumentierten vollständigen Durchlauf auf einem echten SAP-System. Die ABAP-Beispiele wurden nur mit abaplint auf Syntax geprüft.
- Diagnosegenauigkeit und Zeitersparnis wurden nicht gemessen. Ein [Auswertungswerkzeug](docs/eval/methodology.md) ist da, ein dokumentierter Lauf noch nicht.
- Die Kurzanleitungen auf Englisch, Chinesisch, Japanisch, Deutsch und Vietnamesisch sind KI-Entwürfe und [warten auf Durchsicht](docs/TRANSLATION-REVIEW.md).
- sapstack kann sich irren. Vor der Produktion testen, entscheiden muss die zuständige Person. Kundennamen und personenbezogene Daten vor dem Einfügen entfernen.

## Mehr

- Grundsätze: [ETHOS](ETHOS.md) · Alle Regeln: [CLAUDE.md](CLAUDE.md)
- Lernen: [Tutorial](docs/tutorial.md) · [5 Szenarien](docs/scenarios/) · [Glossar](docs/glossary.md) · [FAQ](docs/faq.md)
- Referenz zu Prüfung und Sicherheit: [Compliance](docs/compliance/) · [SECURITY](SECURITY.md)
- Ausblick: [Roadmap](docs/roadmap.md) · [Changelog](CHANGELOG.md)
- Mitmachen: [Beitragen](CONTRIBUTING.md) · [Issues](https://github.com/BoxLogoDev/sapstack/issues)

## Lizenz

[MIT](LICENSE). sapstack ist ein inoffizielles Community-Projekt und steht in keiner Verbindung zu SAP SE. SAP und zugehörige Produktnamen sind Marken der SAP SE.
