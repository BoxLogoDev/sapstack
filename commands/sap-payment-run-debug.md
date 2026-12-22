---
description: F110 지급실행(Payment Run) 에러를 단계별로 진단. 벤더 마스터 → 지급방법 → 하우스뱅크 → 은행결정 → DME 순서로 탐색. 한국 은행 이체 파일 포함.
argument-hint: [벤더번호 또는 Run ID]
---

# F110 Payment Run 디버그

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 🎯 목표
F110 지급실행 실패 시 파라미터부터 DME 생성까지 단계별 원인 탐색.

## 진단 순서

### Step 1. Run 상태 확인
1. **F110 → Status 탭**: Proposal / Payment / Printout 단계별 상태
2. **S_P99_41000099**: Payment List (지급 목록)
3. 체크:
   - Proposal 미실행?
   - Proposal 실행했으나 "No items selected"?
   - Payment 단계에서 DME 생성 실패?

### Step 2. 벤더 마스터 확인
- **XK03 / BP** (S/4): 벤더 조회
- **LFB1.ZWELS**: 지급방법 (payment method) 등록 여부
- **LFB1.ZAHLS**: 지급 보류 키 (비어 있어야 함), 전사 보류는 LFA1.SPERZ
- **LFBK**: 은행 정보 (은행 국가·키, 계좌번호). IBAN은 TIBAN, SWIFT는 은행 마스터 BNKA
- 체크:
  - 한국 국내 계좌는 IBAN 대신 은행코드+계좌번호
  - 사업자등록번호 등 세금 번호 (LFA1의 STCD 필드)

### Step 3. Open Items 선택 조건
- **FBL1N**: 벤더 Open Items
- 체크:
  - 만기일이 다음 지급일(Next payment date) 전인가? 만기 전 항목은 다음 실행으로 넘어간다
  - Payment block 없는가?
  - 선급금 등 특수 G/L 항목이면 FBZP Paying company codes에 해당 특수 G/L 지시자가 등록됐는지?
  - Document 분할 설정 — 일부만 지급 대상일 수 있음

### Step 4. 지급방법 & House Bank
- **FBZP**: 전체 Payment 설정
  - **Paying company codes**: 지급 회사코드 설정
  - **Payment methods in country**: 국가(KR) 내 지급방법 (C=수표, T=이체)
  - **Payment methods in company code**: 회사코드별 활성화
  - **Bank determination**:
    - Ranking order
    - Amounts (한도)
    - Accounts (하우스뱅크 + Account ID)
    - Available amounts
    - Value date

### Step 5. House Bank / Bank Account
- **FI12** (S/4HANA는 계좌 마스터를 Bank Account Management 앱에서 관리):
  - House bank ID
  - Account ID
  - Bank key (한국 은행 코드)
- 체크:
  - Bank account balance 적정한가 (FF7A — Cash Position, FF_6 — 은행명세서 조회)
  - Outgoing payments 계정 매핑

### Step 6. Payment Medium (DME)
- **DMEE** (S/4HANA는 DMEEX): DME Engine Tree
- 한국 특화:
  - 은행별 XML/Flat file 구조 다름
  - 은행 사양별로 별도 Tree가 필요할 수 있음
- 체크:
  - Payment method에 DMEE format 할당됐는지
  - OBPM1/OBPM4 — Payment Medium Format 설정

### Step 7. 환율 / 통화
- **OB08**: 환율 유형별 환율 유지
- 체크:
  - KRW 외 통화 지급 시 환율 적용일
  - 환차손익 계정 결정 (OBA1)

### Step 8. 한국 특화
- **원천세 (Withholding Tax)**:
  - 벤더 마스터에 WT type 등록 (`LFBW`)
  - 지급 시 자동 원천 분개 확인
- **전자세금계산서**: 매입 송장이 전자세금계산서 기반이면 승인번호 검증

### Step 9. 감사 흔적
- **F110 → Additional Log 탭**: 만기 확인, 지급방법·은행 선택 과정을 켜고 다시 제안 실행 → 제안 로그 확인
- **SM21**: 시스템 로그
- K-SOX: 지급실행자 ≠ 승인자 증빙

## 📤 출력 형식

```
## 🔍 진단 결과
- 증상: (사용자 보고)
- Run 단계: (Proposal / Payment / Printout)
- 확률 높은 원인:
  1. ...
  2. ...
  3. ...

## 🛠 수정 단계
1. ...

## 🛡 재발 방지
- ...

## 📖 SAP Note / T-code
- ...
```

## 참조
- `plugins/sap-fi/skills/sap-fi/SKILL.md`
- `plugins/sap-tr/skills/sap-tr/SKILL.md` (Treasury·은행 관리)
- `plugins/sap-bc/skills/sap-bc/SKILL.md` (STRUST 인증서, 한국 은행 연동)
- `agents/sap-fi-consultant.md`
