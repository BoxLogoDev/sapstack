# 보전오더유형(Maintenance Order Type) IMG 구성 가이드

## SPRO 경로

SPRO 'Plant Maintenance and Customer Service' 영역에서 아래 활동 제목을 검색합니다.

| 활동 제목 | T-code | 용도 |
|----------|--------|------|
| Configure Order Types | OIOA | 오더유형 |
| Configure Number Ranges | OION | 번호범위 그룹 |
| Assign Order Types to Maintenance Plants | OIOD | 계획 플랜트별 허용 오더유형 |
| Assign Costing Parameters and Results Analysis Keys | | 원가계산 변형 |
| Maintain Settlement Profiles | OKO7 | 정산 프로파일 |
| Settlement Rule: Define Time and Creation of Distribution Rule | | 정산 규칙 필수 시점 |
| Assign User Status Profile to Order Types | | 사용자 상태 (프로파일은 BS02) |
| Indicate Order Types for Refurbishment Processing | | 재생정비 오더유형 |
| Indicate Order Types for Investment Measures | | 투자 오더유형 |

## 필수 선행 구성
- [ ] Maintenance Plant, Maintenance Planning Plant 할당
- [ ] Cost Centers 정의 (CO)
- [ ] 번호범위 구간 준비 (오더 번호는 최대 12자)
- [ ] 필요하면 User Status Profile 생성 (예: ZPM_STD — BS02)

## 구성 단계

### 1단계: 표준 오더유형 정의 (Order Types)

**T-code: OIOA**

오더유형 코드와 의미는 고정이 아니라 Customizing입니다. 시스템마다 다르므로 OIOA에서 실제 목록을 확인합니다. 아래는 예시 구성입니다.

| 오더유형 (예시) | 용도 | 정산 수신자 (예시) |
|----------------|------|------------------|
| PM01 | 예방·일반 보전 | 원가센터 |
| PM02 | 고장보전 | 원가센터 |
| PM03 | 점검 | 원가센터 |
| PM04 | 개보수 (자본 지출) | WBS, 건설중자산(AuC) 또는 고정자산 |

오더유형에서 정하는 주요 항목:
- 정산 프로파일, 예산 프로파일, 상주 기간(residence time)
- 즉시 릴리스 여부(release immediately)
- 계획 지표(planning indicator): 계획 / 비계획 / 긴급 구분

**통보에서 만드는 오더**: 별도 오더유형이 필요하지 않습니다. 'Assign Notification Types to Order Types'에서 통보유형별로 제안할 오더유형을 정하고, IW34나 통보 화면에서 생성합니다.

**재생정비**: 'Indicate Order Types for Refurbishment Processing'으로 지정한 오더유형을 IW81에서 사용합니다.

### 2단계: 번호범위 정의 (Number Ranges)

**T-code: OION**

- PM 오더는 CO/PP 오더와 같은 번호범위 오브젝트를 씁니다. 구간이 겹치지 않게 CO, PP 담당과 함께 정합니다
- 오더유형을 번호범위 그룹에 할당하고, 그룹에 구간을 지정합니다

| 그룹 (예시) | From | To | 외부 채번 |
|------------|------|----|----------|
| PM 일반 | 000004000000 | 000004999999 | 아니오 |
| PM 개보수 | 000005000000 | 000005999999 | 아니오 |

자동 채번 번호는 숫자입니다. 번호로 유형을 구분하지 말고 오더유형 필드로 조회합니다.

### 3단계: 상태 프로파일 (Status Profile)

**시스템 상태**는 SAP가 고정하며 업무 처리에 따라 자동으로 바뀝니다.

```
CRTD (생성) → REL (릴리스) → PCNF / CNF (부분 / 최종 확인)
→ TECO (기술적 완료) → CLSD (완료)
```

**사용자 상태**는 BS02에서 만드는 추가 단계입니다. 승인처럼 시스템 상태에 없는 통제가 필요할 때만 씁니다.

예시 (ZPM_STD):

| 상태 번호 | 상태 | Lowest | Highest | 용도 |
|----------|------|--------|---------|------|
| 10 | PLAN | 10 | 20 | 계획 중, 릴리스 금지 |
| 20 | APPR | 20 | 30 | 승인됨, 릴리스 허용 |
| 30 | WAIT | 20 | 30 | 부품 대기 |

각 상태의 업무 처리(business transaction) 허용/금지로 릴리스 같은 작업을 제어합니다.

### 4단계: 결산 프로파일 (Completion Profile)

"결산 프로파일"은 두 가지로 나뉩니다.

- **완료**: TECO는 IW32나 IW38에서 사용자가 실행합니다
- **정산**: 정산 프로파일(OKO7)이 허용 수신자, 기본 수신자 유형, 할당 구조를 정합니다

TECO가 되면 자동으로 정산되는 설정은 정산 프로파일에 없습니다. 정기 정산은 KO8G를 백그라운드 작업으로 돌립니다.

**프로세스**:
1. 오더 확인 완료 후 TECO
2. 월마감에서 간접비 배부(원가계산표가 있을 때) → 정산 KO88(개별) / KO8G(집합)
3. 잔액이 0이면 IW32/IW38에서 업무 완료 → CLSD

### 5단계: 원가 할당 규칙 (Cost Assignment Rules)

**T-code: IW32** (오더의 Settlement Rule)

- 원가센터 수신자는 보통 설비나 기능위치의 원가센터에서 제안됩니다
- 분배 규칙은 수신자별 비율(또는 등가 번호)이며, 같은 정산 유형의 비율 합은 100%입니다
- 비용 종류에 따라 수신자를 나누려면 원천 구조(source structure)가 필요합니다

예시:

| 수신자 | 유형 | 비율 |
|--------|------|------|
| 원가센터 6500 | CTR | 70% |
| 내부오더 (설비 개선) | ORD | 30% |

설비 정지 손실은 오더에 자동으로 전기되지 않습니다. 통보의 정지 시간과 별도 단가로 관리 보고에서 계산합니다.

### 6단계: 우선순위 설정 (Priority Configuration)

**IMG 활동**: 'Define Priorities for Each Priority Type', 'Define Priority Type for Orders'

우선순위마다 상대 시작일·종료일을 넣으면 희망/기본 일자가 제안됩니다. 예시:

| Priority | 설명 | 목표 응답시간 (예시) |
|----------|------|---------|
| 1 | 긴급 | 1시간 |
| 2 | 높음 | 4시간 |
| 3 | 중간 | 1일 |
| 4 | 낮음 | 1주일 |

통보에서 오더를 만들면 우선순위가 넘어옵니다 (두 유형에 같은 우선순위 유형을 할당한 경우).

## 구성 검증

**T-code: IW31** (Create Maintenance Order 테스트)

1. 오더유형과 설비 입력
2. 확인: 자동 채번, 주 작업장·원가센터 제안, 상태 CRTD
3. 릴리스 → REL, 정산 규칙 존재 여부 확인

**T-code: IW39** (Display PM Orders): 오더유형 + 상태 TECO로 완료 오더 조회

**T-code: KOB1** (Orders: Actual Line Items): 오더별 실제 비용 라인. 설비별 비용은 MCI8

## 주의사항

### 1. 오더 번호 채번 오류
✅ **권장**: 구간은 여유 있게 잡고, 부족하면 겹치지 않는 새 구간을 추가합니다. 사용 중인 구간의 현재 번호를 줄이지 않습니다

### 2. 사용자 상태 남용
❌ **하지 말 것**: 시스템 상태와 같은 의미의 사용자 상태를 중복 정의
✅ **권장**: BS02의 Lowest/Highest No.로 되돌아가는 전이를 제한하고 단계 수를 최소로 유지

### 3. 정산 시기 실수
- 정산은 릴리스 이후에도 가능합니다. 월마다 정산하면 진행 중 오더의 비용도 그 달에 반영됩니다
- 정산 후 추가 비용이 들어오면 다음 정산에서 차액만 처리됩니다
- CLSD 전에 잔액 0과 미결 PO를 확인합니다

### 4. 한국 현장 비용 추적 어려움
❌ **하지 말 것**: 모든 설비를 하나의 원가센터에 연결
✅ **권장**: 설비를 사용하는 부서의 원가센터를 설비 마스터에 유지

### 5. 고장보전 비용 반영 지연
✅ **권장**: KO8G를 월마감 전에 추가 실행. 고장 원인 분석은 통보(M2)에서 별도로 진행

### 6. 통보-오더 연계 설정 누락
✅ **권장**: 'Assign Notification Types to Order Types'와 'Define Notification and Order Integration' 활동을 확인

## S/4 HANA 신기능

- 비용 전기는 ACDOCA에 바로 기록되지만 오더 정산(KO88/KO8G)은 그대로 필요
- Fiori 앱 'Manage Maintenance Notifications and Orders', 'Find Maintenance Order' 사용 가능 (릴리스별 제공 여부는 Fiori Apps Library에서 확인)
- PMIS(MCI0)는 LIS 기반이라 사용은 가능하지만 SAP의 목표 아키텍처가 아님

## 다음 단계
- 예방보전 계획 및 스케줄링 (IP11, IP42) — `preventive-maintenance.md` 참조
- 통보 카탈로그 구성 — `notification-catalog.md` 참조
- 고장 패턴 분석 및 근본 원인 제거 (RCA — Root Cause Analysis)
