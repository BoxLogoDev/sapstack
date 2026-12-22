<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-ko.png" alt="표준씨: 머그컵을 들고 반쯤 웃으며 한 손을 든 sapstack 마스코트" width="360" />

**"스탠다드라서 안 됩니다. …근데 잠깐만요, 되는 길 찾아볼게요."**<br />
<sub>표준씨. 재무팀에서 저 말을 듣다가, SAP 운영팀에서 저 말을 하게 된 사람. ([소개](MASCOT.md))</sub>

AI 코딩 도구에 넣는 SAP 개발·운영 지식

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

SAP 일을 AI에게 맡기면 없는 T-code를 지어내거나, 확인도 없이 "해결됐습니다"라고 할 때가 있습니다. sapstack은 AI가 SAP 담당자처럼 일하게 하는 오픈소스 플러그인입니다.

- **개발**: ABAP, 설정 변경, 이관을 요청부터 증적까지 단계대로 진행합니다. 표준으로 되는지부터 봅니다.
- **운영**: 장애를 가설, 확인, 조치, 롤백 순서로 좁혀갑니다. SAP 접속은 없어도 됩니다.
- **지식**: 모듈 23개의 T-code, 업무 절차, ECC와 S/4HANA의 차이를 근거로 답합니다.

## 설치

Claude Code에서 두 줄이면 됩니다. 모든 모듈, 에이전트, 커맨드, 개발 스택이 들어갑니다.

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

그다음 평소 말투로 물어보세요. 작업을 맡길 때는 이렇게 시작합니다.

```
/sapstack:standard-mode 판매오더 저장할 때 납품처 없으면 막아줘. S/4HANA 2023, on-premise
/sapstack:sap-dev-help 뭐부터 해야 할지 모르겠어요
F110 돌렸는데 벤더 하나만 'No valid payment method' 떠요
```

- 모듈 하나만 필요하면 둘째 줄 대신 `/plugin install sap-fi@sapstack`처럼 설치합니다. **`sapstack`과 개별 모듈 중 하나만 고르세요.** 둘 다 설치하면 스킬이 두 번 뜹니다.
- 개별 모듈에는 그 모듈의 스킬만 들어 있습니다. 컨설턴트 에이전트, 커맨드, `data/`는 `sapstack`에만 있습니다.
- 커맨드 앞에는 플러그인 이름이 붙습니다. 예: `/sapstack:sap-fi-closing`
- 처음이라면 [5분 시작](docs/quickstart-5min.md)을 보세요.

## 개발 스택

입구는 하나, `/sapstack:standard-mode`(표준씨 모드)입니다. 작업에 맞는 플레이북을 고르고, 그 단계를 할 일 목록으로 만들어 진행합니다.

| 상황 | 플레이북 |
|---|---|
| 어떻게 도는지, 가능한지 알고 싶다 | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| 고장 났다, 덤프가 났다, 느리다 | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| 기능을 바꾸거나 새로 만든다 | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| S/4HANA로 옮기거나 정리한다 | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| 검토하고 이관한다 | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

스킬만 따로 불러도 됩니다.

| 스킬 | 답하는 질문 |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | 표준, 설정, 확장, CBO 중 무엇이 맞고 비용은 얼마나 드나 |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | 고치기 전에 어떤 테스트가 실패해야 하나 |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | 어떤 입력이 이 변경을 깨뜨리나 |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | 이 트포가 다른 곳에서 무엇을 깨고, 어떻게 되돌리나 |

판단의 근거가 되는 말에는 증거 등급이 붙습니다. 들었다(said), 읽었다(read), 도구로 검사했다(checked), DEV에서 돌렸다(ran in DEV), 실제 시스템에서 확인했다(observed in target). "해결"은 마지막 등급에서만 씁니다.

DEV나 abapGit 저장소에 넣을 ABAP과 테스트를 씁니다. 공용 오브젝트 활성화, 릴리즈, 임포트는 사람이 합니다. QAS와 PRD에는 쓰지 않습니다. 자세히: [개발 스택 가이드](docs/sap-dev.md)

구조는 Lauren Tan의 [pstack](https://github.com/cursor/plugins/tree/main/pstack)(MIT)을 참고했고, 문장과 SAP 내용은 새로 썼습니다.

## 운영: Evidence Loop

장애는 한 번에 단정하지 않고 네 턴으로 좁힙니다. 가설마다 반증 조건이, 조치마다 롤백 계획이 있습니다.

```
증상      "MIGO로 입고 치는데 자꾸 안 돼요"
1 접수    릴리스, 이동유형, M7 메시지 번호와 전문을 묻는다
2 가설    A. 자재 기간이 안 열렸다. MMRV의 현재 기간이 전기일과 맞으면 기각
          B. 계정 결정(OBYC)이 빠졌다. 기간 메시지라면 기각
3 확인    운영자가 MMRV를 조회해서 알려준다
4 검증    A 확정. 담당자가 회사코드와 기간을 확인한 뒤 MMPV로 연다.
          기간 이월은 되돌리기 어려우므로 실행 전에 그 점부터 알린다
```

자주 있는 상황에는 커맨드가 있습니다. 전체 22개는 [워크플로](docs/workflow.md)에 있습니다.

| 상황 | 시작점 |
|---|---|
| 월, 분기, 연 마감 | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| 입고, 지급, 전자세금계산서 | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| 이관 실패, 성능, S/4HANA 준비도 | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| IMG 설정, 마스터 데이터 | `sap-img-guide` · `sap-master-data-check` |
| 여러 턴에 걸친 진단 | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| 어느 모듈인지 모르겠다, 신입이다 | `sap-tutor` 에이전트 |

## 모듈

| 영역 | 플러그인 |
|---|---|
| 재무 | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| 물류 | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| 인사 | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| 기술 | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| 클라우드, 통합, 무역 | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| 진단 | [sap-session](plugins/sap-session/) |

모듈마다 영문 스킬과 한국어, 영어, 중국어, 일본어, 독일어, 베트남어 퀵가이드가 있습니다. IMG 가이드는 16개 모듈에 76개입니다. `sap-bc`는 망분리, 전자세금계산서, K-SOX 같은 한국 Basis 주제를 다룹니다.

공용 데이터는 [`data/`](data/)에 있습니다. T-code 레지스트리, 증상 90개(한국어와 영어, 일부는 일본어·중국어·독일어·베트남어), SAP Note와 KBA 112개, 동의어, 마감 순서 24단계, 업종 3개. 국가별 자료는 [`country/`](country/)에 6개국이 있습니다.

## 다른 도구에서

| 도구 | 방법 |
|---|---|
| Codex CLI, Copilot, Cursor, Continue.dev, Aider, Kiro, Cody, Windsurf, JetBrains AI | 저장소를 받으면 각 도구의 지침 파일이 들어 있습니다. [도구별 안내](docs/multi-ai-compatibility.md) |
| Claude Desktop 등 MCP 클라이언트 | `npm install -g @boxlogodev/sapstack-mcp`. 도구 20개, 프롬프트 10개, 세션 저장 |
| VS Code | Evidence Loop 세션 관리 확장. 마켓플레이스에는 아직 없습니다. 소스는 [`extension/`](extension/)에 있습니다 |

npm 패키지는 따로 배포합니다. 개발 스택은 npm 패키지와 VS Code 확장에 아직 들어 있지 않습니다.

## 한계

- SAP 접속 도구는 들어 있지 않습니다. DEV에 연결된 ADT나 MCP 도구가 이미 있으면 DEV에서만 씁니다.
- 개발 스택을 실제 SAP 시스템에서 처음부터 끝까지 돌려본 기록은 아직 없습니다. 예제 ABAP은 abaplint로 문법만 검사했습니다.
- 진단 정확도와 절감 시간은 측정하지 않았습니다. [평가 도구](docs/eval/methodology.md)는 있지만 실측 기록은 없습니다.
- 영어, 중국어, 일본어, 독일어, 베트남어 퀵가이드는 AI가 쓴 초안입니다. [검수를 기다립니다](docs/TRANSLATION-REVIEW.md).
- 틀릴 수 있습니다. 운영에 넣기 전에 테스트하고, 결정은 담당자가 합니다. 붙여 넣기 전에 고객명과 개인정보는 지우세요.

## 더 보기

- 원칙: [ETHOS](ETHOS.md) · 전체 규칙: [CLAUDE.md](CLAUDE.md)
- 배우기: [튜토리얼](docs/tutorial.md) · [시나리오 5개](docs/scenarios/) · [용어집](docs/glossary.md) · [FAQ](docs/faq.md)
- 감사와 보안 참고 자료: [컴플라이언스](docs/compliance/) · [SECURITY](SECURITY.md)
- 앞으로: [로드맵](docs/roadmap.md) · [변경 기록](CHANGELOG.md)
- 참여: [기여 가이드](CONTRIBUTING.md) · [이슈](https://github.com/BoxLogoDev/sapstack/issues)

## 라이선스

[MIT](LICENSE). sapstack은 SAP SE와 무관한 비공식 커뮤니티 프로젝트입니다. SAP와 관련 제품명은 SAP SE의 상표입니다.
