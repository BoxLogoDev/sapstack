---
name: sap-dev-help
description: "Short guide to the sap-dev plugin. Picks the right skill or playbook for the situation and hands back one prompt to type. Use for /sap-dev-help, 'which skill should I use', 'how do I start', 뭐부터 해야 하나, 어떤 스킬 써야 하나, 사용법, 도움말."
disable-model-invocation: true
allowed-tools: Read, Grep, Glob
---

# sap-dev help

Pick one starting point and give the user a prompt to type. Do not do the task here. Reply in the user's language, in ten lines or fewer.

## Pick

Take the first row that fits. When two rows fit, take the upper one.

| Situation | Start with |
|---|---|
| Something is broken, slow or dumping | `standard-mode` |
| A whole task from request to transport | `standard-mode` |
| "Can SAP do this?", "Do we need custom code?" | `fit-to-standard` |
| Code is written, find what is wrong with it | `abap-interrogate` |
| Something is about to be released or imported | `transport-blast-radius` |
| A bug or rule in ABAP, and a test should come first | `abap-test-first` |
| Not sure | `standard-mode`. It routes to one of its playbooks |

`standard-mode` chooses among these playbooks: investigation, incident-fix, short-dump, performance, enhancement, new-development, interface, config-change, custom-code-migration, refactoring, code-review, transport-release. The user can name one directly.

A single question, such as what a T-code does, needs no skill. Tell the user to just ask.

For questions about how a module works (FI, MM, SD and others), point to the module skill if it is installed.

## Hand back

1. One sentence: which skill, and why.
2. A prompt to copy, filled with what the user already said. Use `<...>` for what is missing.
3. At most three facts that would make the answer better.

Skills carry the prefix of the installed plugin: `/sap-dev:` when it was installed alone, `/sapstack:` when the whole pack was installed. Use the prefix this skill was started with. If you cannot see it, use `/sap-dev:` and mention the other one.

Example:

> 덤프니까 표준씨 모드로 시작하세요. short-dump 플레이북으로 갑니다.
>
> ```
> /sap-dev:standard-mode ST22 덤프 분석해줘. 에러명 <런타임 에러>, 프로그램 <이름>, 릴리스 <S/4HANA 연도 또는 ECC EhP>. 덤프 텍스트는 아래에 붙일게.
> ```
>
> 있으면 좋은 것: 덤프 전문, 같은 프로그램이 정상으로 돈 사례, 최근 들어간 트포 번호.

## Remind once, only if it matters

- Remove customer names, personal data and internal hosts before pasting.
- These skills never write to QAS or PRD. A human releases and imports.
- Install either the whole pack `sapstack` or single modules such as `sap-dev`. With both, every skill appears twice.
