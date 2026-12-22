# 검사계획(Inspection Plan) IMG 구성 가이드

## SPRO 경로
검사계획과 샘플링은 대부분 마스터 데이터입니다. SPRO에서는 task list usage, 상태, 기본값 정도를 관리하고, 나머지는 아래 T-code로 만듭니다.
```
검사계획
├── QP01 — Create Inspection Plan
├── QP02 — Change Inspection Plan
└── QP03 — Display Inspection Plan
샘플링
├── QDV1 / QDV2 — Sampling Procedure (정성적/정량적 공통)
└── QDR1 — Dynamic Modification Rule
검사 특성·방법
├── QS21 — Master Inspection Characteristic
└── QS31 — Inspection Method
```

## 필수 선행 구성
- [ ] Material Master 생성 (MM01)
- [ ] 공정검사인 경우 Routing 생성 (CA01)
- [ ] Work Center 정의 (CR01, 검사 작업장)
- [ ] Inspection Characteristics 정의

## 구성 단계

### 1단계: 검사 특성(Characteristics) 정의

**T-code: QS21** (Create Master Inspection Characteristic)

검사 특성은 측정 항목(예: 직경, 무게, 색상)을 정의합니다.

#### 예시: 베어링 부품 검사 특성

```
Characteristic 1:
├── Code: BRG-OD (외경)
├── Type: Quantitative (정량적, 숫자)
├── Unit: mm
├── Target Value: 25.00
├── Tolerance: 24.95 ~ 25.05
└── Inspection method: 마이크로미터 측정 (QS31)

Characteristic 2:
├── Code: BRG-ID (내경)
├── Type: Quantitative
├── Target: 15.00 mm
└── Tolerance: 14.97 ~ 15.03

Characteristic 3:
├── Code: BRG-RUN (흔들림)
├── Type: Quantitative
└── Upper limit: 0.02 mm (하한 없음)

Characteristic 4:
├── Code: BRG-SURF (표면 상태)
├── Type: Qualitative (정성적)
└── Selected set(catalog 1)으로 허용 코드와 합부 정의
```
특성의 중요도는 characteristic weighting(QPMK-MERKGEW)으로 구분합니다.

### 2단계: 공정 검사계획 생성 (Routing-based, CA01)

**T-code: CA01** (Create Routing → Operation에 Inspection Characteristics 지정)

공정검사(type 03)는 별도 검사계획이 아니라 생산오더에 쓰인 Routing의 검사특성을 사용합니다.

#### 예시: 조립 공정

```
Routing: BEARING 조립, Plant 1000

Operation 0010: 압입
└── Characteristics: 압입 깊이

Operation 0020: 조립 후 측정
├── Characteristics: BRG-RUN, 치수
└── Sampling procedure: 특성별 지정

Operation 0030: 최종 외관
└── Sampling procedure: 100% inspection
```
입고 검사는 이 Routing이 아니라 자재 기반 검사계획(3단계)을 사용합니다.

### 3단계: 자재 기반 검사계획 생성 (QP01 — Material-based)

**T-code: QP01** (Create Inspection Plan)

자재 기반 검사계획은 구매 입고 검사, 생산 입고 검사, 출하 검사 등에 사용됩니다.

#### 예시: 베어링 검사계획

```
Header:
├── Plant: 1000
├── Usage: 검사유형에 배정된 usage와 일치해야 함
├── Status: 4 (Released general)
├── Lot size from / to
└── Valid from

Material assignment:
├── Material: BEARING-25
└── Vendor / Customer (공급업체·고객별 계획인 경우)

Operation 0010:
├── BRG-OD, BRG-ID, BRG-RUN, BRG-SURF
└── 특성별 sampling procedure (QDV1)
```

### 4단계: 샘플링 절차 정의 (QDV1)

**T-code: QDV1** (Create Sampling Procedure, 변경: QDV2) — 정성적·정량적 모두 QDV1에서 만들고 Valuation Mode로 구분

#### 정성적 샘플링 (Attributes)

AQL(Acceptance Quality Limit) 기반으로 합격/불합격을 판정합니다.

```
ISO 2859-1, 일반검사수준 II, 보통검사, 1회 샘플링, AQL 1.0:
├── Lot 281~500:        n=50,  Ac 1 / Re 2
├── Lot 501~1,200:      n=80,  Ac 2 / Re 3
├── Lot 1,201~3,200:    n=125, Ac 3 / Re 4
├── Lot 3,201~10,000:   n=200, Ac 5 / Re 6
└── Lot 10,001~35,000:  n=315, Ac 7 / Re 8
```
더 작은 로트와 다른 AQL, 다회 샘플링은 사용하는 판본의 표에서 확인하세요.

**T-code: QDV1 설정**:
```
Sampling Procedure
├── Sampling type: Use sampling scheme
├── Valuation mode: 불량 단위 수 기준 (attributive)
├── Sampling scheme: ISO 2859-1 표
└── Inspection severity, AQL
    (검사수준은 자재마스터 QM 뷰의 검사유형 설정에서 관리)
```

#### 정량적 샘플링 (Variables)

측정 수치의 평균과 표준편차로 로트를 판정합니다(ISO 3951, s-method의 예).

```
Q_U = (USL - x̄) / s
Q_L = (x̄ - LSL) / s

한쪽 규격: Q ≥ k 이면 합격
양쪽 규격: 표준이 정한 결합 판정 방법 적용
k(합격판정계수)와 n은 로트 크기·AQL에 따라 표에서 결정
```

**예시 계산**:
```
BRG-OD: LSL=24.95, USL=25.05
Sample: [25.01, 24.98, 25.02, 24.99, 25.03] (n=5)
x̄ = 25.006, s = 0.0207

Q_U = (25.05 - 25.006) / 0.0207 = 2.12
Q_L = (25.006 - 24.95) / 0.0207 = 2.70
→ 표에서 찾은 k와 비교하여 판정
```

### 5단계: 동적 수정 규칙 (QDR1 — Dynamic Modification)

**T-code: QDR1** (마스터 데이터)

이전 검사 결과에 따라 검사 단계(엄격도, skip)를 바꿉니다.

#### 전환 규칙 (Switching Rules)

```
ISO 2859-1 전환 규칙:
├── Normal → Tightened: 연속 5개 이하 로트 중 2개 불합격
├── Tightened → Normal: 연속 5개 로트 합격
├── Normal → Reduced: switching score 30 이상, 생산 안정, 책임자 승인
└── Reduced → Normal: 1개 로트 불합격, 생산 불규칙 등
```
전환할 때 AQL 값은 그대로 두고 보통/까다로운/수월한 검사표를 바꿉니다. AQL 자체를 올리거나 내리는 방식이 아닙니다.

**설정** (QDR1):
```
Dynamic Modification Rule
├── Modification at: lot creation 또는 usage decision
├── Inspection stages: 예) 1 Normal, 2 Tightened, 3 Reduced, 4 Skip
└── Stage별:
    ├── 합격 로트 수 → 다음 stage
    └── 불합격 로트 수 → 다음 stage
```

## 구성 검증

**T-code: QA01** (Create Inspection Lot with Plan 적용)

```
검증 체크리스트:

1. Plan 적용 테스트:
   ├── Create Lot (QA01)
   ├── Inspection Plan 자동 선택 확인
   └── Characteristics 확인

2. Sampling 검증:
   ├── Lot Qty: 500 pcs, AQL 1.0, 수준 II, 보통검사
   └── Sample = 50, Ac 1 / Re 2

3. 동적 수정 확인:
   ├── 규칙에서 정한 수만큼 합격/불합격 로트 처리
   └─→ Quality Level에서 다음 stage 확인 (QDL3)
```

## 주의사항

### 1. Characteristics 중복 정의
❌ **하지 말 것**: 같은 항목을 여러 Characteristics로 정의
✅ **권장**: Master Inspection Characteristic으로 중앙 관리

### 2. Tolerance 오류
❌ **하지 말 것**: 규격 단위나 소수점 자리수를 확인하지 않고 입력
✅ **권장**: 도면·Control Plan의 상·하한과 목표값을 대조 (한쪽 규격 특성은 한쪽만 입력 가능)

### 3. AQL 수준 오류
❌ **하지 말 것**: 모든 특성에 같은 AQL 적용
✅ **권장**: 결함 중요도(치명/중/경)와 고객 요구에 따라 차등

### 4. 샘플링 무작위성 부족
❌ **하지 말 것**: 처음 몇 개만 검사 (Bias)
✅ **권장**: 무작위 샘플링 (팔레트·박스가 여러 개면 층별 추출)

## S/4 HANA 신기능

- QP01~QP03, QDV1, QDR1은 S/4HANA에서도 사용
- 특성 분석은 QM Analytics Fiori 앱(Characteristic Analytics)에서 평균, 표준편차, Cp/Cpk 등을 조회 가능

## 다음 단계
- 사용결정 규칙 정의 — `usage-decision.md` 참조
- 공급업체 평가 및 등급 관리 — Advanced
