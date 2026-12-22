# 계정결정(Account Determination) IMG 구성 가이드

## SPRO 경로
`SPRO → Materials Management → Valuation and Account Assignment → Account Determination → Account Determination Without Wizard`

Primary T-codes: **OMSK** (평가클래스 정의), **OBYC** (평가클래스→GL계정 매핑)

## 필수 선행 구성
- [ ] Chart of Accounts (회계) → FI-GL 계정 생성
- [ ] 회사코드 정의(OX02)와 계정과목표 할당
- [ ] 플랜트 정의(OX10)와 회사코드 할당(OX18)
- [ ] 이동유형 확인 (OMJJ) — 계정 수정자 포함

## 핵심 개념: 계정결정 3계층 매핑

```
자재 마스터 회계 뷰 (MBEW-BKLAS)
    ↓
평가클래스 (Valuation Class) — OMSK
    ↓
트랜잭션 키 (Transaction Key) — 이동유형의 값 문자열에서 결정
    ↓
GL 계정 (General Ledger Account) — OBYC
```

## 구성 단계

### 1단계: 평가클래스 정의 (OMSK)

#### SPRO 경로
`SPRO → Materials Management → Valuation and Account Assignment → Account Determination → Account Determination Without Wizard → Define Valuation Classes`

T-code: **OMSK**

```
세 가지를 순서대로 설정:
├─ Account Category Reference: 0001 (원자재), 0008 (반제품) 등
├─ Valuation Class → Account Category Reference 할당
│  ├─ 3000 "원자재"  → 0001
│  └─ 7900 "반제품"  → 0008
└─ Material Type → Account Category Reference 할당
   └─ ROH → 0001
```

GL 계정은 여기서 지정하지 않습니다. 평가클래스별 GL 계정은 OBYC에서 지정합니다.

### 2단계: 자재에 평가클래스 할당 (MBEW-BKLAS)

T-code: **MM01** (자재 생성) 또는 **MM02** (자재 변경)

```
자재 마스터 화면:
└─ Accounting 1 뷰 (플랜트 선택)
   └─ Valuation Class: 3000 (드롭다운)
      ├─ Material: TEST-RM-001
      ├─ Type: ROH (Raw Material)
      └─ Valuation Class: 3000 ✓
```

### 3단계: 이동유형과 Transaction Key의 연결

이동유형마다 값 문자열(Value String)이 정해져 있고, 그 안에 트랜잭션 키가 들어 있습니다. 표준 설정이므로 보통 바꾸지 않습니다.

```
Movement Type 101 (GR from PO, 재고 입고)
├─ BSX (재고)      + 평가클래스 3000 → GL 계정 101100
├─ WRX (GR/IR)     + 평가클래스 3000 → GL 계정 131000
└─ PRD (가격차이)  표준가 자재에서 차이가 있을 때

Movement Type 201 (코스트센터 출고)
├─ BSX (재고)            + 평가클래스 3000 → GL 계정 101100
└─ GBB (수정자 VBR)      + 평가클래스 3000 → GL 계정 504010
```

### 4단계: OBYC 계정 할당 설정 — 가장 중요!

T-code: **OBYC**

```
트랜잭션 키를 고른 뒤 계정과목표별로 계정을 지정:
├─ 키: Chart of Accounts + 트랜잭션 키
└─ 규칙(Rules)에서 켠 조건별로 계정 지정
   ├─ 차변/대변 구분
   ├─ 계정 수정자 (General modification — GBB, PRD, KON)
   ├─ 평가그룹코드 (Valuation modification)
   └─ 평가클래스

GBB의 주요 계정 수정자:
├─ VBR: 내부 출고 (코스트센터, 오더)
├─ VAX / VAY: 판매 출고 (계정지정 없음 / 있음)
├─ AUF: 생산오더 입고
├─ INV: 재고실사 차이
├─ BSA: 기초재고 입력
└─ VNG: 스크랩
```

회사코드는 OBYC의 키가 아닙니다. 회사코드에 할당된 계정과목표로 계정을 찾습니다.

#### 구체적 설정 예시 (계정 번호는 예시)

**Valuation Class 3000 (원자재)**

| Transaction Key | 설명 | GL Account | 계정명 |
|-----------------|------|-----------|--------|
| **BSX** | Inventory(재고) | 101100 | Raw Materials |
| **GBB** (VBR) | Material Consumption(소비) | 504010 | Cost of Materials |
| **WRX** | GR/IR(미정산) | 131000 | GR/IR Clearing Account |
| **PRD** | Price Diff(가격차이) | 501210 | Purchase Price Variance |

매입세(VST)는 평가클래스가 아니라 세금코드의 계정 설정(OB40)에서 정해집니다.

**Valuation Class 7900 (반제품)**

| Transaction Key | GL Account | 계정명 |
|-----------------|-----------|--------|
| BSX | 102100 | Semi-Finished Goods |
| GBB (VBR) | 504020 | Semi-Finished Consumption |
| WRX | 131000 | GR/IR Clearing Account |
| PRD | 501220 | Price Variance |

### 5단계: 가격차이(Variance) 계정 설정

표준가(S) 자재는 표준가와 PO 가격의 차이를 입고 시점에 PRD로 전기합니다:

```
표준가(Standard Price): 100 USD/EA
PO 가격: 105 USD/EA

입고(MIGO 101) 자동전기:
├─ 차변: GL 101100 (재고, BSX) — 100
├─ 차변: GL 501210 (Price Variance, PRD) — 5
└─ 대변: GL 131000 (GR/IR, WRX) — 105

송장(MIRO) 자동전기:
├─ 차변: GL 131000 (GR/IR, WRX) — 105
└─ 대변: 공급업체 — 105 (세금 제외)
```

이동평균가(V) 자재는 입고 시 PO 가격 그대로 재고에 반영되므로 보통 PRD가 생기지 않습니다.

**OBYC 설정**:
```
Transaction Key PRD + Valuation Class 3000 → GL 501210
```

### 6단계: 자동전기 시뮬레이션 (OMWB)

T-code: **OMWB** (자동전기 설정과 시뮬레이션)

```
시뮬레이션 입력:
├─ Plant: 1000
├─ Material 또는 Valuation Class: 3000
├─ Movement Type: 101
└─ 결과:
   ├─ BSX → 101100 ✓
   └─ WRX → 131000 ✓
```

**검증 흐름:**
```
OMWB → 검증 성공
  ↓
MM01: 자재 생성 + Valuation Class 3000
  ↓
MIGO: 101 이동유형으로 입고 (ECC는 MB01도 가능)
  ↓
FB03: Document Display → 자동전기 확인
  ├─ 차변: 101100 ✓
  ├─ 대변: 131000 (GR/IR) ✓
  └─ Amount: 100 USD × 10 EA = 1000 USD ✓
```

## 평가영역(Valuation Area)과 평가그룹코드(Valuation Grouping Code)

### 평가영역: 플랜트 또는 회사코드

평가 수준은 플랜트와 회사코드 중 하나로 정합니다. 보통 플랜트 수준을 쓰며, 운영을 시작한 뒤에는 바꾸기 어렵습니다.

```
회사코드: 1000
├─ Valuation Area: 1000 (플랜트 1000)
└─ Valuation Area: 1100 (플랜트 1100)
```

### 평가그룹코드 (ECC와 S/4HANA 공통)

평가영역을 묶어 OBYC 설정을 함께 쓰거나 나눕니다. 같은 계정과목표 안에서 플랜트마다 다른 계정을 써야 할 때 그룹코드를 나눕니다.

```
Chart of Accounts: INT
├─ 평가그룹코드 0001: 평가영역 1000, 1100 → 같은 계정
└─ 평가그룹코드 0002: 평가영역 2000      → 다른 계정
```

S/4HANA에서는 Material Ledger가 필수이지만 계정결정 방식은 같습니다. OMWB는 시뮬레이션이며 전표나 원장에 기록하지 않습니다.

## 구성 검증

### 검증 1: OMSK에서 평가클래스 확인
```
T-code: OMSK
├─ Valuation Class 3000 → Account Category Reference 0001 ✓
└─ Material Type ROH → Account Category Reference 0001 ✓
```

### 검증 2: OBYC에서 계정 할당 확인
```
T-code: OBYC → 트랜잭션 키 선택 → Chart of Accounts: INT
├─ BSX + 3000 → 101100 ✓
├─ GBB + VBR + 3000 → 504010 ✓
└─ WRX + 3000 → 131000 ✓
```

### 검증 3: OMWB로 시뮬레이션 실행
```
T-code: OMWB
├─ Plant: 1000
├─ Material 또는 Valuation Class: 3000
├─ Movement Type: 101
└─ 결과: 트랜잭션 키별 GL 계정 (BSX → 101100, WRX → 131000) ✓
```

### 검증 4: 실제 거래로 엔드-투-엔드 테스트
```
1. MM01: 자재 생성
   └─ Material: TEST-RM-001
   └─ Valuation Class: 3000

2. MIGO: 입고 (Movement Type 101)
   └─ Material: TEST-RM-001
   └─ Qty: 100 EA
   └─ [Post]

3. FB03: 자동전기 확인
   └─ Document: (자동생성번호)
   ├─ Line 1: GL 101100 (차변, BSX) ✓
   └─ Line 2: GL 131000 (대변, WRX) ✓

4. MM03: Accounting 1 뷰에서 재고 금액 확인
   └─ TEST-RM-001 → 총 재고, 총 금액 ✓
```

## 자재별 계정결정 조회 (OMWB 없이)

T-code: **MM03** (자재 조회 → Accounting 1 뷰)

```
T-code: MM03
├─ Material: TEST-RM-001
├─ Plant: 1000
└─ Accounting 1
   ├─ Valuation Class: 3000
   ├─ 총 재고: 100 EA
   ├─ 가격: 10 USD/EA
   └─ 총 금액: 1000 USD
```

이 평가클래스로 OBYC의 BSX를 조회하면 재고 계정(101100)을 알 수 있습니다. MMBE는 수량만 보여주며 금액과 GL 계정은 나오지 않습니다.

## 주의사항

### 1. Valuation Class 미할당 → 자동전기 실패
**문제**: 자재 MM01에서 Valuation Class 선택 안 함
```
결과: 회계 뷰가 없거나 평가클래스가 없어 MIGO에서 계정결정 불가
```
**해결**: MM02로 자재 수정 → Valuation Class 할당 → 재입고

### 2. OBYC 설정 불완전 → 특정 이동유형 처리 불가
**문제**: GBB에 평가클래스 3000 + 계정 수정자 VBR 항목이 없음
```
결과: 코스트센터 출고(Movement Type 201) 시 계정결정 에러
```
**해결**: OBYC → GBB → VBR + 3000 → 504010 입력

### 3. GR/IR 계정 설정 오류 → 정산 불가
**문제**: OBYC에서 WRX(GR/IR) 계정을 잘못 설정하거나 운영 중에 변경
```
결과: 입고와 송장이 서로 다른 계정에 전기되어 GR/IR 잔액이 정산되지 않음
```
**해결**: OBYC 재확인 + OMWB 시뮬레이션

### 4. 가격 관리 방식 혼재 → 차이 해석 혼란
**문제**: 같은 평가클래스 안에서 일부 자재는 이동평균가(V), 일부는 표준가(S) 사용
```
결과: 같은 재고 계정인데 구매 차이가 재고(V)와 PRD(S)로 나뉘어 분석이 어려움
```
**해결**: 자재 유형별로 가격 관리 방식 기준을 정하고 MBEW-VPRSV로 점검

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| OMSK / OBYC 설정 | T-code 동일 | T-code 동일 |
| OBYC 조회 기준 | 계정과목표 + 평가그룹코드 등 | 동일 |
| Material Ledger | 선택 | 필수 (실제원가 계산은 선택) |
| 재고 금액·수량 | MBEW에 저장 | 자재원장·자재문서에서 계산, MBEW는 마스터 속성 |
| 자동전기 시점 | 입고(MIGO) 시점 | 동일 |

## 참고 자료

- **SAP 공식**: IMG → Materials Management → Valuation and Account Assignment
- **T-codes**: OMSK(클래스), OBYC(매핑), OMWB(시뮬레이션), MM03(조회)
- **심화**: 테이블 T030(계정결정), MBEW(자재 평가), ACDOCA(S/4 유니버설 저널)
