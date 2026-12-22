# sap-dev

The SAP development workflow of [sapstack](https://github.com/BoxLogoDev/sapstack). One entry point, twelve playbooks, and evidence for every claim.

## Install

Add the marketplace, then install one of the two. With both, every skill appears twice.

```
/plugin marketplace add BoxLogoDev/sapstack
```

- Everything, this plugin included: `/plugin install sapstack@sapstack`
- Only the development workflow: `/plugin install sap-dev@sapstack`

## Use

Start with `/sap-dev:standard-mode <task>`. If you installed the whole pack, the prefix is `/sapstack:`. Not sure where to start? Type `/sap-dev:sap-dev-help`.

| Skill | What it answers |
|---|---|
| [standard-mode](skills/standard-mode/SKILL.md) | Runs a whole task. Ms. Standard (표준씨) picks the playbook |
| [fit-to-standard](skills/fit-to-standard/SKILL.md) | Setting, extension or custom code, and what does it cost? |
| [abap-test-first](skills/abap-test-first/SKILL.md) | Which test fails before the fix? |
| [abap-interrogate](skills/abap-interrogate/SKILL.md) | Which input breaks this change? |
| [transport-blast-radius](skills/transport-blast-radius/SKILL.md) | What breaks elsewhere, and what is the way back? |
| [sap-dev-help](skills/sap-dev-help/SKILL.md) | Which of these do I need? |

| Agent | Role |
|---|---|
| [ms-standard-reviewer](agents/ms-standard-reviewer.md) | Reviews. Has read tools only |
| [abap-worker](agents/abap-worker.md) | Writes ABAP and tests from a bounded brief |

## Limits

- It never writes to QAS or PRD, never goes around the transport route, and never edits table content.
- It may write source in a repository or in a DEV system. A human activates shared objects, releases and imports.
- Without SAP access it says what it did not verify and gives you the exact check.

## Credits

The structure follows [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT License): one mode skill, playbooks as todo lists, named principles, adversarial review. The text and the SAP content were written for sapstack.

sapstack is an unofficial community project and is not affiliated with SAP SE.
