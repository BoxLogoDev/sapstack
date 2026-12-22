# SAP 개발 스택 (sap-dev)

ABAP 개발, 설정 변경, 이관을 요청부터 증적까지 끌고 가는 워크플로입니다. 입구는 하나, `standard-mode`(표준씨 모드)입니다.

## 설치

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

개발 워크플로만 쓰려면 둘째 줄을 `/plugin install sap-dev@sapstack`으로 바꿉니다. 둘 다 설치하면 같은 스킬이 두 번 뜹니다.

앞에 붙는 이름은 설치한 쪽을 따릅니다. `sapstack`이면 `/sapstack:standard-mode`, `sap-dev`만이면 `/sap-dev:standard-mode`입니다. 아래 예시는 `sapstack` 기준입니다.

## 시작하기

```
/sapstack:standard-mode 판매오더 저장할 때 납품처 없으면 막아줘. S/4HANA 2023, on-premise
/sapstack:standard-mode ST22 덤프 분석해줘. 덤프 전문은 아래에 붙일게.
/sapstack:standard-mode 이 트포 내일 운영에 올려도 되는지 봐줘. 오브젝트 목록은 아래.
```

무엇을 골라야 할지 모르겠으면 `/sapstack:sap-dev-help`. 상황을 말하면 입력할 문장을 돌려줍니다.

진행 순서는 늘 같습니다.

1. 목표와 가장 작은 변경을 한두 문장으로 다시 말한다. 변경이 필요 없을 때도 많다.
2. 답이 달라지는 정보만 한 번에 묻는다. 릴리스, 배포 형태, 접근 권한, 문제가 난 시스템과 클라이언트.
3. 플레이북 하나를 고르고, 그 단계를 할 일 목록으로 만든다.
4. 끝날 때 무엇을 확인했고 무엇을 못 했는지 나눠서 보고한다.

## 플레이북 12개

| 상황 | 플레이북 | 받는 것 |
|---|---|---|
| 어떻게 도는지, 가능한지 알고 싶다 | [investigation](../plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) | 출처가 붙은 답 |
| 되던 게 안 된다, 결과가 틀리다 | [incident-fix](../plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) | 응급 조치, 원인, 영향받은 전표 |
| ST22 덤프 | [short-dump](../plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) | 값이 처음 틀어진 지점과 재현 테스트 |
| 느리다, 타임아웃 | [performance](../plugins/sap-dev/skills/standard-mode/playbooks/performance.md) | 바꾸기 전후 측정값 |
| 표준 화면이나 로직을 바꾸고 싶다 | [enhancement](../plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) | 고른 확장 방식과 업그레이드 때 볼 것 |
| CBO 신규 개발 | [new-development](../plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) | 인수 예시별 결과 |
| IDoc, RFC, OData, 파일 연계 | [interface](../plugins/sap-dev/skills/standard-mode/playbooks/interface.md) | 끊긴 구간과 중복 처리 방법 |
| IMG 설정 변경 | [config-change](../plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) | 이전 값, 새 값, 영향 범위 |
| S/4HANA 전환, ATC 결과 정리 | [custom-code-migration](../plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) | 버릴 것과 고칠 것 |
| 동작은 그대로, 구조만 정리 | [refactoring](../plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) | 동작을 고정한 방법과 약한 곳 |
| 코드 리뷰 | [code-review](../plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) | 판정, 실패 시나리오가 있는 지적 |
| 릴리즈, 이관, 컷오버 | [transport-release](../plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) | 순서, 수작업, 돌아갈 방법 |

판단이 갈릴 때 쓰는 [원칙 12개](../plugins/sap-dev/skills/standard-mode/references/principles.md)도 따로 읽을 수 있습니다.

## 따로 불러 쓰는 스킬

| 스킬 | 이럴 때 |
|---|---|
| [fit-to-standard](../plugins/sap-dev/skills/fit-to-standard/SKILL.md) | 표준, 설정, 확장, CBO 중 무엇이 맞는지. "안 됩니다"로 끝내지 않고 가장 가까운 길과 비용을 댄다 |
| [abap-test-first](../plugins/sap-dev/skills/abap-test-first/SKILL.md) | 고치기 전에 실패하는 ABAP Unit 테스트부터. 테스트할 수 없는 레거시를 다루는 법 포함 |
| [abap-interrogate](../plugins/sap-dev/skills/abap-interrogate/SKILL.md) | 변경을 깨뜨려 본다. 실패 시나리오를 못 대는 지적은 버린다 |
| [transport-blast-radius](../plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | 이 트포가 다른 곳에서 무엇을 깨는지. 순서와 되돌릴 방법 |

에이전트는 둘입니다. [abap-worker](../plugins/sap-dev/agents/abap-worker.md)가 코드를 쓰고, [ms-standard-reviewer](../plugins/sap-dev/agents/ms-standard-reviewer.md)는 읽기 도구만 가지고 검토합니다.

## 증거 등급

결정에 쓰인 주장에는 등급이 붙습니다. "해결"은 마지막 등급에서만 씁니다.

| 등급 | 뜻 |
|---|---|
| said | 누군가 그렇게 말했다 |
| read | 소스, 로그, SAP 문서를 직접 읽었다 |
| checked | 실행 없이 도구로 검사했다. 문법, ATC, where-used, abaplint |
| ran in DEV | DEV에서 돌렸고 출력을 봤다 |
| observed in target | 실제로 쓰는 시스템과 클라이언트에서 확인했다 |

## SAP 접속이 없어도 됩니다

없는 게 보통입니다. 코드, 덤프 전문, 오브젝트 목록을 붙여 넣으면 읽고 분석한 뒤, 직접 돌려볼 확인을 한 번에 최대 세 개 줍니다. "A가 보이면 이 뜻, B가 보이면 저 뜻"까지 적어서요.

- abapGit 저장소에서 열면 소스와 테스트를 직접 고칩니다. 활성화는 사람이 합니다.
- DEV에 연결된 ADT나 MCP 도구가 이미 있으면 DEV에서만 씁니다. sapstack에는 SAP 접속 도구가 들어 있지 않습니다.
- 붙여 넣기 전에 고객명, 개인정보, 내부 호스트명은 지우세요.

## 하지 않는 것

- QAS와 PRD에 쓰지 않는다. 이관 경로를 우회하지 않는다.
- SE16N 편집이나 디버거 값 변경으로 데이터를 고치지 않는다.
- 공용 오브젝트 활성화, 릴리즈, 임포트는 하지 않는다. 멈추고 영향과 되돌릴 방법을 적어 사람에게 넘긴다.

한번 임포트한 트포는 빼낼 수 없습니다. 되돌리기는 이전 버전을 담은 새 트포이고, 바뀐 데이터는 따로 복구해야 합니다.

## 아직 모르는 것

- 실제 SAP 시스템에서 전체 흐름을 돌려본 기록이 없습니다. 예제 ABAP은 abaplint로 문법만 검사했습니다.
- 정답률이나 절감 시간은 측정하지 않았습니다.
- 릴리스마다 다른 클래스와 도구는 스킬이 확인 방법을 알려줍니다. SE24, SE18, ADT에서 있는지 먼저 보세요.

## 다른 AI 도구에서

Claude Code 밖에서는 스킬이 자동으로 뜨지 않습니다. 저장소를 받아 두고 이렇게 시킵니다.

```
plugins/sap-dev/skills/standard-mode/SKILL.md를 읽고 그대로 진행해줘. 작업: ...
```

## 출처

구조는 Lauren Tan의 [pstack](https://github.com/cursor/plugins/tree/main/pstack)(MIT)을 참고했습니다. 모드 스킬 하나, 할 일 목록이 되는 플레이북, 이름 붙은 원칙, 반박 검토가 그것입니다. 문장과 SAP 내용은 sapstack에서 새로 썼습니다.
