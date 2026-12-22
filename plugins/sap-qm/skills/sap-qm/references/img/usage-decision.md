# 사용결정(Usage Decision) IMG 구성 가이드

## SPRO 경로
```
SPRO → Quality Management → Quality Inspection (활동 제목으로 검색)
├── Maintain Catalogs for Usage Decisions
├── Plan Automatic Usage Decision
├── Define Default Values for Inspection Type (자동 UD에 쓸 selected set/code 포함)
└── Define Quality Score Procedure

마스터 데이터 T-code
├── QS41 — Code Groups and Codes (catalog 3)
└── QS51 — Selected Sets (플랜트별 UD 코드 + 재고 전기 제안 + follow-up action)
```

## 필수 선행 구성
- [ ] Inspection Types 정의 완료
- [ ] Inspection Plans 생성 완료 (QP01)
- [ ] 폐기·재작업 비용을 받을 Cost Center와 계정결정(OBYC) 확인

## 구성 단계

### 1단계: 사용결정 코드 정의 (QS51)

**T-code: QS41** (Code Groups and Codes, 카탈로그 3) + **QS51** (Selected Sets) — 판정 기록은 **QA11**

사용결정은 검사 결과에 따른 최종 판정입니다. SAP이 보는 것은 코드의 valuation(A=Accept / R=Reject)이고, 코드 이름과 개수는 회사가 정합니다.

#### 사용결정 코드 예시

| 코드(예) | Valuation | 의미 | 재고 전기 제안 (예) |
|------|------|------|---------|
| A | A | 합격 | Unrestricted-use stock |
| C | A | 특채 (조건부 합격, 사유 필수) | Unrestricted-use stock |
| R1 | R | 공급업체 반품 | Return delivery 또는 blocked stock |
| R2 | R | 폐기 | Scrap |
| R3 | R | 재작업 대상 | Blocked stock |

#### 합격

```
QA11:
├── 특성 결과 확인
├── UD code = A
└── Inspection lot stock 탭: 전량 unrestricted-use stock (이동유형 321)
```
GR은 MIGO에서 이미 전기되었고 재고 금액도 그때 확정됩니다. UD의 재고 유형 이동은 금액을 바꾸지 않습니다.

#### 불합격

```
QA11:
├── UD code = R 계열
└── Inspection lot stock 탭:
    ├── Blocked stock (350)
    ├── Scrap (553) → 스크랩 비용 전표 발생
    └── Return delivery (122) → GR/IR 정산, 송장 처리분은 credit memo(MIRO)
```
샘플 불합격 개수와 재고 처리 수량은 다릅니다. 로트를 불합격으로 판정하면 전량 반품할지, 전수 선별할지를 별도로 정합니다.

#### 선별 / 부분 합격

```
예: 500개 로트, 전수 선별 결과 485개 양품 / 15개 불량
├── UD 전에 선별을 마치고 수량 확정
└── Inspection lot stock 탭:
    ├── Unrestricted-use stock = 485
    └── Blocked stock = 15
```
판정을 보류할 때는 UD를 하지 않고 품질검사재고에 둡니다. "restricted-use stock"은 batch 상태에 쓰는 재고 유형이므로 검사 보류 재고와 구분하세요.

### 2단계: 자동 사용결정 (Automatic Usage Decision)

**SPRO 활동**: Plan Automatic Usage Decision / 실행 **QA10**, job 계획 **QA17**

자동 UD는 문제가 없는 로트를 합격 처리하는 기능입니다.

```
대상 조건:
├── 자재의 검사유형 설정에서 automatic UD 허용
├── required characteristic 결과 완료
├── reject된 특성 없음, defect 기록 없음
└── 설정한 대기 시간 경과

처리:
└── 검사유형별 기본 UD code로 QAVE 생성 + 코드에 정의된 재고 전기
```
불합격, 선별, 공급업체 차단은 자동 UD로 처리되지 않습니다.

### 3단계: 후속 조치 (Follow-up Actions)

UD 코드에 follow-up action을 연결하면 UD 저장 시 지정한 function module이 실행됩니다. 메일 발송, 통보 생성 같은 처리는 여기서 개발하거나 workflow로 구현합니다.

#### 불합격 → 품질통보

```
방법 1: 결과 기록 중 defect 입력 → 검사유형에 지정된 통보 유형으로 통보 생성
방법 2: QM01에서 Q2(공급업체) 또는 Q3(내부) 수동 생성
방법 3: UD code의 follow-up action (개발 필요)
```
공급업체에 보내는 시정조치 요구서, 회신 기한 알림은 통보의 task와 output으로 관리합니다.

## 구성 검증

**T-code: QA10** (Trigger Automatic Usage Decision), 개별 판정은 **QA11**

```
테스트 1: 합격 로트
├── 500 pcs, 특성 모두 accept, defect 없음
├── QA10 → 자동 UD 생성
└── MMBE: 품질검사재고 0, 사용가능재고 +500

테스트 2: 불합격 로트
├── 특성 1개 reject
├── QA10 대상에서 제외되는지 확인
├── QA11에서 불합격 code → blocked stock
└── 필요 시 통보 생성 확인

테스트 3: 부분 합격
├── QA11에서 485 / 15로 나누어 전기
└── MB51에서 자재전표 확인
```

## 주의사항

### 1. UD 생성 지연
❌ **하지 말 것**: 검사 완료 후 UD 미생성 (품질검사재고에 묶임)
✅ **권장**: 합격 로트는 자동 UD, 나머지는 QA32/QA33으로 매일 점검

### 2. 불합격 통보 누락
❌ **하지 말 것**: 공급업체 귀책 불합격을 UD로만 끝냄
✅ **권장**: Q2 통보 생성 → 원인·조치 추적

### 3. 비용 계정 오류
❌ **하지 말 것**: 폐기 비용 계정을 확인하지 않고 전기
✅ **권장**: 이동유형 553/555의 계정결정(OBYC, transaction GBB / modifier VNG)과 cost center를 확인

### 4. Quality score와 공급업체 평가
❌ **하지 말 것**: UD 직후 ME61 점수가 바로 바뀐다고 가정
✅ **권장**: UD code별 quality score를 정의하고 ME63을 주기적으로 실행

### 5. 한국 현장: A/S 및 Recall 추적 부재
❌ **하지 말 것**: 특채(조건부 합격) 자재의 추적 안 함
✅ **권장**: batch 관리 자재로 운영하고 UD 사유를 기록 → 고객 클레임 시 batch where-used로 추적

## S/4 HANA 신기능

- UD와 재고 전기 구조는 ECC와 같음
- Fiori 앱 제공 범위는 릴리즈별 Fiori apps reference library에서 확인

## 다음 단계
- 품질통보 카탈로그 정의 — `quality-notification-type.md` 참조
- RCA (Root Cause Analysis) 및 8D Report — Advanced
