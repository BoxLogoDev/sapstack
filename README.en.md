<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-en.png" alt="Ms. Standard, the sapstack mascot, holding a mug with a half smile and one hand raised" width="360" />

**"It's standard, so no. …But hang on. Let's find a way."**<br />
<sub>Ms. Standard. She used to hear that sentence in finance. Now she works in SAP operations and has to say it. ([About her](MASCOT.md#in-english))</sub>

SAP development and operations knowledge for AI coding tools

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

Give SAP work to an AI and it may invent a T-code, or say "fixed" without checking anything. sapstack is an open-source plugin that makes it work the way an SAP team does.

- **Development**: ABAP, configuration and transports, step by step from request to evidence. It checks first whether standard already does the job.
- **Operations**: incidents narrowed down by hypothesis, check, fix and rollback. No SAP connection needed.
- **Knowledge**: T-codes, business procedures and ECC versus S/4HANA differences for 23 modules.

## Install

Two lines in Claude Code. You get every module, agent and command, plus the development stack.

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

Then ask in your own words. To hand over a task, start like this.

```
/sapstack:standard-mode Block saving a sales order without a ship-to party. S/4HANA 2023, on-premise
/sapstack:sap-dev-help I don't know where to start
F110 ran, but one vendor shows 'No valid payment method'
```

- Need only one module? Replace the second line with, for example, `/plugin install sap-fi@sapstack`. **Choose either `sapstack` or single modules.** With both, every skill appears twice.
- A single module contains only its own skill. The consultant agents, the commands and `data/` come only with `sapstack`.
- Commands carry the plugin name, for example `/sapstack:sap-fi-closing`.
- New here? See the [5-minute start](docs/quickstart-5min.md) (Korean).

## Development stack

There is one entry point: `/sapstack:standard-mode` (Ms. Standard mode). It picks the playbook that fits the task and works through its steps as a todo list.

| Situation | Playbook |
|---|---|
| How does this work, is this possible? | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| It broke, it dumped, it is slow | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| Change or build something | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| Move to S/4HANA or clean up | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| Review and transport | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

You can also call a skill on its own.

| Skill | Question it answers |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | Standard, configuration, extension or custom code, and at what cost? |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | Which test has to fail before the fix? |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | Which input breaks this change? |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | What does this transport break elsewhere, and what is the way back? |

Every claim a decision rests on carries an evidence level: said, read, checked (by a tool), ran in DEV, observed in target. "Fixed" is used only at the last level.

It writes ABAP and tests for DEV or an abapGit repository. A human activates shared objects, releases and imports. It never writes to QAS or PRD. More: [development guide](docs/sap-dev.md) (Korean)

The structure follows [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT). The text and the SAP content were written for sapstack.

## Operations: Evidence Loop

An incident is narrowed down in four turns, not declared solved in one. Every hypothesis has a condition that would disprove it. Every fix has a rollback plan.

```
Symptom       "I'm posting a goods receipt in MIGO and it keeps failing"
1 Intake      Asks for release, movement type, and the M7 message number and text
2 Hypotheses  A. Material period not open. Dropped if MMRV's current period fits the posting date
              B. Account determination (OBYC) missing. Dropped if the message is about the period
3 Collect     The operator checks MMRV and reports back
4 Verify      A confirmed. The owner checks company code and period, then opens it with MMPV.
              Moving to the next period is hard to undo, so that is said before anyone runs it
```

Common situations have a command. All 22 are listed in the [workflow guide](docs/workflow.md) (Korean).

| Situation | Start with |
|---|---|
| Month, quarter and year-end close | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| Goods receipt, payment run, Korean e-tax invoice | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| Failed transport, performance, S/4HANA readiness | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| IMG configuration, master data | `sap-img-guide` · `sap-master-data-check` |
| Diagnosis over several turns | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| Unsure which module, or new to SAP | `sap-tutor` agent |

## Modules

| Area | Plugins |
|---|---|
| Finance | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| Logistics | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| HR | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| Technology | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| Cloud, integration, trade | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| Diagnosis | [sap-session](plugins/sap-session/) |

Each module has an English skill and quick guides in Korean, English, Chinese, Japanese, German and Vietnamese. There are 76 IMG guides for 16 modules. `sap-bc` covers Korean Basis topics such as network separation, e-tax invoices and K-SOX.

Shared data is in [`data/`](data/): a T-code registry, 90 symptoms (Korean and English, about a quarter also in Japanese, Chinese, German and Vietnamese), 112 SAP Notes and KBAs, synonyms, a 24-step closing sequence and 3 industries. [`country/`](country/) covers 6 countries.

## Other tools

| Tool | How |
|---|---|
| Codex CLI, Copilot, Cursor, Continue.dev, Aider, Kiro, Cody, Windsurf, JetBrains AI | Clone the repository. It contains an instruction file for each tool. [Guide per tool](docs/multi-ai-compatibility.md) (Korean) |
| Claude Desktop and other MCP clients | `npm install -g @boxlogodev/sapstack-mcp`. 20 tools, 10 prompts, stored sessions |
| VS Code | An extension that manages Evidence Loop sessions. It is not on the Marketplace yet. The source is in [`extension/`](extension/) |

The npm package is released separately. Neither it nor the VS Code extension contains the development stack yet.

## Limits

- No SAP connection is included. If you already have an ADT or MCP tool connected to DEV, it is used on DEV only.
- The development stack has no recorded end-to-end run on a real SAP system yet. The ABAP examples were checked for syntax only, with abaplint.
- Diagnostic accuracy and time saved have not been measured. An [evaluation tool](docs/eval/methodology.md) exists, but no run is recorded.
- The English, Chinese, Japanese, German and Vietnamese quick guides are AI-written drafts [waiting for review](docs/TRANSLATION-REVIEW.md).
- It can be wrong. Test before production, and let the responsible person decide. Remove customer names and personal data before you paste.

## More

- Principles: [ETHOS](ETHOS.md) · All rules: [CLAUDE.md](CLAUDE.md)
- Learn: [tutorial](docs/tutorial.md) · [5 scenarios](docs/scenarios/) · [glossary](docs/glossary.md) · [FAQ](docs/faq.md)
- Audit and security reference: [compliance](docs/compliance/) · [SECURITY](SECURITY.md)
- Next: [roadmap](docs/roadmap.md) · [changelog](CHANGELOG.md)
- Take part: [contributing](CONTRIBUTING.md) · [issues](https://github.com/BoxLogoDev/sapstack/issues)

## License

[MIT](LICENSE). sapstack is an unofficial community project and is not affiliated with SAP SE. SAP and related product names are trademarks of SAP SE.
