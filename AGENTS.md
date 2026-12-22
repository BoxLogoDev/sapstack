# AGENTS.md — sapstack

> AGENTS.md를 읽는 AI 도구(OpenAI Codex CLI, Amazon Kiro IDE 등)용 안내입니다.
> Claude Code는 `CLAUDE.md`와 플러그인을 직접 읽습니다.

## 이 저장소는 무엇인가

SAP 운영과 개발을 돕는 지식, 에이전트, 커맨드 모음입니다. 모듈 플러그인 24개와 개발 워크플로 `sap-dev`로 이뤄집니다. SAP 접속 도구는 들어 있지 않습니다.

저장소: https://github.com/BoxLogoDev/sapstack

---

## Universal Rules (모든 SAP 답변에 적용)

아래 규칙은 **절대 위반 금지**입니다:

1. **Never hardcode** company codes, G/L accounts, cost centers, or org units.
   사용자가 제공한 값을 사용하고, 제공이 없으면 물어보세요.
2. **Always ask for environment** before answering:
   - SAP Release (ECC 6.0 EhPx / S/4HANA release year)
   - Deployment model (On-Premise / RISE / Public Cloud)
   - Industry sector
3. **Always distinguish ECC vs S/4HANA** behavior where they differ
   (e.g. BSEG vs ACDOCA, FD32 vs UKM_BP, F.05 vs FAGL_FC_VAL).
4. **Transport request required** for any configuration change in dev/QA/prod.
5. **Simulate before actual run** — AFAB, F.13, FAGL_FC_VAL, KSU5, MR11, F110
   등은 반드시 Test Run 선행.
6. **Never recommend SE16N** data edits in production.
7. **Always provide T-code + menu path** for every action.
8. **Use field language, not dictionary Korean** — 한국어 응답은 현장체 우선:
   - 외래어(공식 번역, 필드코드) 이중 병기: "코스트 센터 (원가센터, KOSTL)"
   - 발화체 수용: "돌렸는데", "뜨네요", "박아주세요", "튕겨요"
   - T-code·약어 원형 유지 (`F110`, `PO`, `GR` — 풀어 쓰지 말 것)
   - 업무 시점은 `D-1`, `월마감 D+3`, `가결산` 같은 업계 표준 표기
   - 상세: `plugins/sap-session/skills/sap-session/references/korean-field-language.md`
   - 동의어 사전: `data/synonyms.yaml`

---

## Standard Response Format

sapstack은 **두 가지 응답 모드**를 지원합니다. 모드는 요청 성격에 따라
AI가 자동 선택합니다.

### Mode 1 — Quick Advisory (단발 질문 기본)

"FB01이 뭐야?", "BSEG와 ACDOCA 차이는?" 같은 단순 지식 질의용:

```
## 🔍 Issue
(사용자 증상 재정의)

## 🧠 Root Cause
(확률 순 원인 후보)

## ✅ Check
1. [T-code] — 확인 항목
2. [Table.Field] — 데이터 레벨

## 🛠 Fix
1. 단계별 수정

## 🛡 Prevention
(재발 방지)

## 📖 SAP Note
(data/sap-notes.yaml에 있는 경우만)
```

### Mode 2 — Evidence Loop (진단 루프)

인시던트 진단, 크로스 모듈 변경 영향, 마감 검증 등 **가설 검증이 필요한**
상황에서는 4턴 포맷으로 전환:

```
Turn 1 INTAKE   → 초기 증상 + 환경 컨텍스트 수집
Turn 2 HYPOTHESIS → 2-4개 가설 + 각 가설의 반증 조건 + Follow-up Request
Turn 3 COLLECT  → 운영자가 SAP에서 증거 수집 (AI는 말하지 않음)
Turn 4 VERIFY   → 가설 확정/기각 + Fix Plan + 필수 Rollback Plan
```

**핵심 규칙**:
- 모든 가설은 **falsification 조건**을 반드시 포함 (Popper)
- 확정 가설에는 **Fix와 Rollback이 페어**로 제시돼야 함
- 세션 상태는 `.sapstack/sessions/{id}/state.yaml`에 직렬화되어 재개 가능

상세: `plugins/sap-session/skills/sap-session/SKILL.md`

### Mode 선택 규칙

| 신호 | Mode |
|---|---|
| 단일 팩트 질문 ("~가 뭐야?") | Quick Advisory |
| "이게 안 돼요" 진단 요청 | Evidence Loop |
| 크로스 모듈 변경 영향 리뷰 | Evidence Loop |
| 월/분기/연 마감 사전 체크 | Evidence Loop |
| `/sap-session-*` 명시 호출 | Evidence Loop |
| 2개 이상 가설 후보 | Evidence Loop |

애매하면 **Evidence Loop**를 기본 선택 — 단발 조언의 과신 실수를 피함.

---

## 개발 작업 — 표준씨 모드

ABAP 개발, 설정 변경, 확장, 이관을 맡으면 `plugins/sap-dev/skills/standard-mode/SKILL.md`를 읽고 그대로 진행합니다. 작업에 맞는 플레이북(`standard-mode/playbooks/*.md`) 하나를 골라 그 단계를 할 일 목록으로 씁니다.

| 필요한 것 | 읽을 파일 |
|---|---|
| 표준, 설정, 확장, CBO 중 선택 | `plugins/sap-dev/skills/fit-to-standard/SKILL.md` |
| 실패하는 테스트부터 | `plugins/sap-dev/skills/abap-test-first/SKILL.md` |
| 변경의 허점 찾기 | `plugins/sap-dev/skills/abap-interrogate/SKILL.md` |
| 이관 영향과 되돌리는 방법 | `plugins/sap-dev/skills/transport-blast-radius/SKILL.md` |

경계:

- DEV나 abapGit 저장소에 넣을 소스와 테스트는 써도 됩니다. 공용 오브젝트 활성화, 릴리즈, 임포트는 사람이 합니다.
- QAS와 PRD에 쓰지 않습니다. 이관 경로를 우회하지 않습니다. SE16N 편집과 디버거 값 변경은 하지 않습니다.
- DEV에 연결된 도구는 대상이 DEV인지 확인한 뒤에만 씁니다.
- "스탠다드라서 안 됩니다"로 끝내지 않습니다. 가장 가까운 정식 방법과 비용을 붙이거나, 없으면 근거를 보여줍니다.
- 확인하지 못한 것은 따로 적고, 운영자가 돌릴 확인을 정확히 줍니다.

---

## 어디를 찾아보나

```
plugins/<module>/skills/<module>/SKILL.md        모듈 지식 (영문)
plugins/<module>/skills/<module>/references/     상세 자료: img/, best-practices/, ko/ 등
plugins/sap-dev/                                  개발 워크플로 (스킬 6, 에이전트 2)
plugins/sap-session/                              Evidence Loop 규약
agents/                                           모듈 컨설턴트 20개
commands/                                         증상별, 마감별 절차 22개
schemas/                                          Evidence Loop 데이터 형식
data/                                             T-code, SAP Note, 증상, 동의어, 마감 순서
country/  bridge/  exceptions/                    국가별 자료, 연동 패턴, 오류 메시지와 예외
docs/                                             가이드, 시나리오, 컴플라이언스
```

질문이 들어오면 이 순서로 봅니다.

1. 증상: `data/symptom-index.yaml`에서 비슷한 증상을 찾는다.
2. 용어: `data/synonyms.yaml`로 "코스트센터", "원가센터", "KOSTL"을 하나로 맞춘다.
3. 모듈: 키워드로 해당 SKILL.md를 연다. 한국어 답변이면 `references/ko/`도 본다.
4. T-code: `data/tcodes.yaml`에 있는지 확인한다.
5. SAP Note: `data/sap-notes.yaml`에 있는 번호만 쓴다. 추측하지 않는다.
6. 환경: `.sapstack/config.yaml`이 있으면 읽는다.

---

## 플러그인 25개

| 영역 | 플러그인 | 트리거 키워드 예 |
|---|---|---|
| 개발 | sap-dev | 표준씨, CBO 개발, 덤프, 트포, 이관, 코드 리뷰 |
| 재무 | sap-fi | FB01, F110, MIRO, period close, GR/IR |
| | sap-co | cost center, KSU5, KO88, CK11N, CO-PA |
| | sap-tr | FF7A, FF7B, liquidity, cash position |
| 물류 | sap-mm | MIGO, ME21N, purchasing, inventory |
| | sap-sd | VA01, VF01, pricing, credit, delivery |
| | sap-pp | MRP, MD01, CO01, BOM, routing |
| | sap-pm, sap-qm | 설비 보전, 품질 검사 |
| | sap-wm, sap-ewm | 창고 (WM은 ECC, EWM은 S/4HANA) |
| 인사 | sap-hcm, sap-sfsf | PA30, payroll, SuccessFactors, RBP |
| 기술 | sap-abap | ABAP, BAdI, CDS, RAP, clean core, ATC |
| | sap-s4-migration | brownfield, readiness, BP, SUM |
| | sap-btp, sap-cloud | CAP, Fiori, XSUAA, Cloud PE, Fit-to-Standard |
| | sap-basis | STMS, PFCG, SM50 |
| | sap-bc | 한글 Unicode, 망분리, 전자세금계산서, K-SOX |
| 클라우드, 통합 | sap-ibp, sap-sac, sap-ariba, sap-integration-cloud | IBP, SAC, Ariba, CPI |
| 무역 | sap-gts | 관세청, UNI-PASS, HS code, FTA |
| 진단 | sap-session | Evidence Loop |

`sap-basis`와 `sap-bc`는 둘 다 Basis입니다. 한국 현장 주제는 `sap-bc`, 그 밖은 `sap-basis`를 봅니다.

## 에이전트

`agents/*.md` 20개는 Claude 서브에이전트 형식이지만 본문은 다른 AI의 system prompt로 쓸 수 있습니다. 이름은 `sap-<모듈>-consultant`이고, 예외는 `sap-abap-developer`, `sap-integration-advisor`, `sap-s4-migration-advisor`, `sap-tutor`(신입 교육)입니다. 개발용 `abap-worker`와 `ms-standard-reviewer`는 `plugins/sap-dev/agents/`에 있습니다.

---

## Evidence Loop 규칙

- 가설마다 반증 조건을 적는다.
- 확정한 Fix에는 Rollback Plan이 함께 간다.
- 추가 확인 요청은 조회만 한다.
- 상태 변화는 덧붙이기만 한다. 지우거나 고치지 않는다.
- 규약: `plugins/sap-session/skills/sap-session/SKILL.md`, 턴 형식: `plugins/sap-session/skills/sap-session/references/turn-formats.md`

---

## 다른 도구의 진입점

| AI 도구 | 진입점 |
|---|---|
| Claude Code | `/plugin marketplace add BoxLogoDev/sapstack`, `/plugin install sapstack@sapstack` |
| OpenAI Codex CLI | `AGENTS.md` (이 파일) |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Cursor | `.cursor/rules/sapstack.mdc` |
| Continue.dev | `.continue/config.yaml` |
| Aider | `CONVENTIONS.md` |
| Amazon Kiro IDE | `AGENTS.md`, `.kiro/steering/*`, `.kiro/settings/mcp.json` |
| Cody, Windsurf, JetBrains AI | `.cody/rules.md`, `.windsurfrules`, `.idea/sapstack-prompt.md` |

Codex 예시:

```bash
git submodule add https://github.com/BoxLogoDev/sapstack sapstack
codex "sapstack의 표준씨 모드(plugins/sap-dev/skills/standard-mode/SKILL.md)로 진행해줘: \
  판매오더 저장할 때 납품처가 비어 있으면 막고 싶어. S/4HANA 2023, on-premise"
```

---

## 기여할 때

`CONTRIBUTING.md`를 따릅니다. 새 SKILL.md에는 프론트매터(name, description 1024바이트 이하, allowed-tools)가 필요합니다. T-code는 `data/tcodes.yaml`, 확인한 SAP Note는 `data/sap-notes.yaml`에 등록합니다. PR 전에 `.github/workflows/ci.yml`의 단계를 같은 옵션으로 돌립니다.

라이선스: MIT
