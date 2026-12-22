# 5분 시작

설치하고 첫 답을 받는 데까지입니다. 코드를 몰라도 됩니다.

## 1. 설치

Claude Code에서 두 줄을 입력합니다.

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

전체가 한 번에 들어갑니다. FI만 쓰겠다면 둘째 줄을 `/plugin install sap-fi@sapstack`으로 바꾸세요. 둘 다 설치하면 스킬이 두 번 뜹니다.

## 2. 물어보기

평소 말투로 적습니다. 릴리스를 같이 적으면 되묻는 횟수가 줄어듭니다.

```
F110 돌렸는데 벤더 하나만 'No valid payment method' 떠요. S/4HANA 2023이에요.
```

돌아오는 답에는 이것이 들어 있습니다.

- 무엇을 볼지: T-code와 테이블, 필드
- 왜 그런지: 가능성이 큰 원인부터
- 어떻게 고치고, 어떻게 되돌리는지

장애가 복잡하면 한 번에 답하지 않고 확인할 것을 먼저 줍니다. 결과를 알려주면 거기서 좁혀갑니다.

## 3. 상황에 맞는 입구

| 상황 | 입력 |
|---|---|
| 지급 실행이 안 된다 | `/sapstack:sap-payment-run-debug` |
| 월마감 체크리스트가 필요하다 | `/sapstack:sap-fi-closing` |
| ABAP을 고치거나 새로 짠다 | `/sapstack:standard-mode <할 일>` |
| 표준으로 되는지 알고 싶다 | `/sapstack:fit-to-standard <요구사항>` |
| 무엇을 쓸지 모르겠다 | `/sapstack:sap-dev-help` |

## 4. 환경 저장 (선택)

매번 릴리스와 회사코드를 묻는 게 번거로우면 작업 폴더에 `.sapstack/config.yaml`을 둡니다.

```bash
mkdir -p .sapstack
curl -o .sapstack/config.yaml \
  https://raw.githubusercontent.com/BoxLogoDev/sapstack/main/.sapstack/config.example.yaml
echo ".sapstack/config.yaml" >> .gitignore
```

파일을 열어 자기 값으로 바꾸세요. 항목 설명: [`environment-profile.md`](environment-profile.md)

저장소를 직접 받아 쓴다면 `./setup.sh`(Windows는 `./setup.ps1`)가 질문 네 개로 이 파일을 만들어 줍니다. `./setup.sh --check`는 아무것도 바꾸지 않고 환경만 봅니다.

## 다음

| 하고 싶은 것 | 어디로 |
|---|---|
| 언제 무엇을 쓰는지 | [`workflow.md`](workflow.md) |
| ABAP 개발, 설정 변경, 이관 | [`sap-dev.md`](sap-dev.md) |
| Claude Desktop에서 쓰기 | [`mcp-server.md`](mcp-server.md) |
| sapstack이 지키는 원칙 | [`ETHOS.md`](../ETHOS.md) |

sapstack은 운영 SAP에 쓰지 않습니다. 결정과 실행은 사람이 합니다. 붙여 넣기 전에 고객명과 개인정보는 지우세요.
