# 회사간 거래(IC: Intercompany) 처리 가이드

## 개요

다중 회사코드 환경에서 회사 간 거래(Intercompany Transaction)는 피할 수 없다. 상품 판매, 서비스 제공, 자금 이동, 비용 배부 등 모든 거래가 IC 거래가 될 수 있으며, 연결 결산 시 모두 소거되어야 한다.

**sapstack의 역할**: IC 거래의 생성부터 소거까지 추적하고, 미소거 건을 식별하며, 이전가격(Transfer Pricing) 준수 여부를 검증한다.

---

## 1. IC 거래 유형

### 1.1 상품 매매 (Goods Sales)

**구조**:

```
Company Code 1000 (한국)
  └─ Plant 1100 (서울)
      └─ Material: ABC-001
      
⬇️ (판매)

Company Code 1100 (일본)
  └─ Plant 2100 (도쿄)
      └─ 입고

Accounting:
  CC 1000: Revenue ↑ (이전가격 기준)
  CC 1100: 재고 ↑ (이전가격 기준), 외부 판매 시 COGS
  Elimination (연결): 내부 매출·매입 상계, 기말재고의 미실현이익 제거 → Group 외부 매출/원가만 남김
```

**처리**:

| 단계 | T-code | 기록 |
|------|--------|------|
| 구매 (1100) | ME21N | Purchase Order (공급사 = CC 1000) |
| 수주 (1000) | VA01 | Sales Order (SO 번호) |
| 배송 | VL01N / VL02N | Outbound Delivery, PGI |
| 청구서 | VF01 | 매출 인식 (매출 계정 ↑) |
| 입고 | MIGO | Stock ↑, GR/IR ↑ |
| 송장 | MIRO | GR/IR ↓, IC Payable ↑ |
| 결제 | F110 | AP ↓, Bank ↓ |

**sapstack 추적**:

```
Evidence Loop:
1. VA01 → "SO-000100: CC 1000 → CC 1100, Qty 1000, Price 10,000"
2. VF03 → "Invoice-000100: Billed, Amount 10,000,000 KRW"
3. FBL5N (CC 1000) → "Customer IC-CC1100: AR 10,000,000 (미수금)"
4. FBL1N (CC 1100) → "Vendor IC-CC1000: AP 10,000,000 (미지급금)"
5. FBICR3 → "양측 미결 항목이 짝지어지는가?" (소거는 연결 시스템에서)

문제 탐지:
- "IC 청구서는 있는데, 일본 회사의 입고 기록 미흡"
- "미수금/미지급금 대사 5일 지연"
```

---

### 1.2 서비스 제공 (Service Delivery)

**예시**: 본사 총무팀이 자회사에 교육/컨설팅 제공

```
Company Code 1000 (한국)
  └─ Cost Center: 0100 (총무팀)
      └─ Service: "HR Training"
      
⬇️ (서비스 제공)

Company Code 1100 (일본) 직원 10명
  └─ 2주 교육 프로그램
      └─ Cost: 500만 원 × 10 = 5,000만 원

Accounting:
  CC 1000: Service Revenue 50,000,000
  CC 1100: HR Expense 50,000,000 (비용 배부)
  Elimination: 내부 수익과 내부 비용을 상계
```

**처리**:

```
Step 1: Billing (CC 1000에서 발행)
  T-code: FB70 (Customer Invoice)
  └─ DR 50,000,000 | GL 150100 (IC Receivable, 고객 = CC 1100)
  └─ CR 50,000,000 | GL 600100 (Service Revenue)

Step 2: Invoice Receipt (CC 1100에서 수령)
  T-code: FB60 (Vendor Invoice)
  └─ DR 50,000,000 | GL 400200 (HR Expense, 코스트센터 지정)
  └─ CR 50,000,000 | GL 200100 (IC Payable, 공급사 = CC 1000)
  (금액은 KRW 환산. 부가세 생략)

Step 3: Payment (CC 1100에서 송금)
  T-code: F110 (Payment)
  └─ CC 1100 Bank → CC 1000 Bank: 50,000,000
  
Step 4: Elimination (연결 결산)
  대사: FBICR3 (거래처 미결 항목) → 연결 시스템에서 소거
  └─ 채권 150100 (1000) 50M ↔ 채무 200100 (1100) 50M 상계
```

---

### 1.3 자금 이동 (Intercompany Loan)

**구조**:

```
Company Code 1000 (한국): 잉여 현금 1,000억
Company Code 1100 (일본): 자금 부족 (운영자금 필요)

⬇️ (대여)

Loan Agreement:
  Amount: 500억 원
  Duration: 3년
  Interest Rate: 3% p.a. (연 15억 원)
```

**회계 처리**:

| 시기 | 항목 | CC 1000 | CC 1100 | GL 계정 |
|------|------|---------|---------|---------|
| **Disbursement** | Loan 자금 송금 | Bank ↓ 50,000M | Bank ↑ 50,000M | IC Loan Receivable / IC Loan Payable |
| **월 이자** | Interest 계산 | Bank ↑ 125M | Bank ↓ 125M | Interest Income / Interest Expense |
| **연말 평가** | Exchange 조정 | 환율 변동분 | 환율 변동분 | Forex Gain/Loss |
| **상환(만기 3년)** | Principal 회수 | Bank ↑ 50,000M | Bank ↓ 50,000M | IC Loan Receivable / IC Loan Payable |

**설정 (T-code: OBYA, 회사코드 간 정산 계정)**:

```
Intercompany Account Configuration:
├─ 채권 정산 계정 (Due-from): GL 190100
└─ 채무 정산 계정 (Due-to): GL 190000

OBYA는 정산 계정과 전기키만 지정한다.
이자 계정, 허용 차이, 소거는 여기서 설정하지 않는다.
```

---

### 1.4 비용 배부 (Cost Allocation)

**예시**: 본사 관리비를 사업부별 배부

```
Company Code 1000 (한국)
  └─ Total Management Cost: 1,000,000,000 KRW
      ├─ IT Operations: 300M
      ├─ Finance & Audit: 400M
      ├─ Legal & HR: 200M
      └─ Facilities: 100M

배부 대상:
├─ CC 1000 (한국 제조): 40% → 400M
├─ CC 1100 (일본 판매): 30% → 300M
├─ CC 1200 (미국 물류): 20% → 200M
└─ CC 1300 (인도 IT): 10% → 100M
```

**배부 과정**:

```
Step 1: Cycle 정의 (T-code: KSU1)
  Sender Cost Center: 0100 (총무팀), Total 1,000M
  ├─ Receiver Cost Centers:
  │   ├─ 1000-0110 (제조): 40%
  │   ├─ 1100-0210 (판매): 30%
  │   ├─ 1200-0310 (물류): 20%
  │   └─ 1300-0410 (IT): 10%
  └─ Basis: 고정 비율 또는 통계 수치(예: 매출)

Step 2: Assessment 실행 (T-code: KSU5)
  └─ 배부용 2차 원가요소로 Sender 감소, Receiver 증가
  (KSW5 정기 재전기, KSV5 분배는 원래 1차 원가요소를 유지하는 다른 방법. 중복 실행 금지)

Step 3: CO → FI 실시간 통합 (회사코드를 넘는 배부)
  CC 1000 (공급자):
    └─ DR 600M   | GL 190100 (Due-from 1100·1200·1300)
    └─ CR 600M   | GL 611000 (배부 대체 계정)
    
  CC 1100 (수령):
    └─ DR 300M   | GL 611000 (배부 대체 계정)
    └─ CR 300M   | GL 190000 (Due-to CC 1000)

  CC 1200, CC 1300 (마찬가지)
  * 자기 회사 몫 400M은 CC 1000 안의 코스트센터 이동
  * ECC에서는 실시간 통합을 켜지 않으면 FI 전기가 생기지 않음
```

**sapstack 검증**:

```
Evidence Loop:
1. KSU5 실행 결과 → "배부 Cycle 실행 여부 확인"
2. FBL3N → "CC 1000 정산 계정(190100) vs CC 1100·1200·1300 정산 계정(190000) 합계일치?"
3. FBL3N (CC 1000, 190100) → "CC 1100에 대한 미정산 채권 300M 확인"

문제 탐지:
- "KSU5가 특정 월에만 미실행 → 배부 누락"
- "배부 비율이 실제 매출과 불일치 (예: 실제 39.8% vs 설정 40%)"
- "미수금 회수 지연: 3개월 이상 미정산"
```

---

## 2. FI: IC 거래 자동 전기

### OBYA 설정

**T-code: OBYA** (회사코드 간 거래의 정산 계정 결정)

```
회사코드 쌍마다 정산 계정과 전기키를 지정:

회사코드 쌍: 1000 ↔ 1100
├─ 1000에 전기, 1100에 대해 정산
│   ├─ 채권 계정 (Due-from): 190100
│   └─ 채무 계정 (Due-to): 190000
│
└─ 1100에 전기, 1000에 대해 정산
    ├─ 채권 계정 (Due-from): 190100
    └─ 채무 계정 (Due-to): 190000

전표 유형과 번호범위는 별도 설정:
├─ OBA7: 전표 유형 (예: AB)의 회사코드 간 전기 허용 여부
└─ FBN1: 전표 번호범위
```

### 자동 전기 메커니즘

**프로세스**:

```
Step 1: 송신 회사 (CC 1000)에서 거래 입력

  User: Finance Analyst
  T-code: FB50 (라인별 회사코드 지정)
  예: CC 1000이 CC 1100의 비용 500,000을 대신 지급
  
  Line 1: DR 500,000 | GL 400100 (비용)   | CC 1100
  Line 2: CR 500,000 | GL 120100 (Bank)   | CC 1000

Step 2: SAP System (자동)

  ① 회사코드가 다른 라인 인식
  ② OBYA에서 1000 ↔ 1100 정산 계정 검색
  ③ 회사코드별로 차대가 맞도록 정산 라인 추가:
  
     CC 1000 전표:
     ├─ DR 500,000 | GL 190100 (Due-from CC 1100)
     └─ CR 500,000 | GL 120100 (Bank)
     
     CC 1100 전표:
     ├─ DR 500,000 | GL 400100 (비용)
     └─ CR 500,000 | GL 190000 (Due-to CC 1000)
     
  ④ 두 전표를 회사코드 간 전표번호로 연결 (BKPF-BVORG, 조회: FBU3)

Step 3: GL 최종 상태

  CC 1000: GL 190100 (Due-from) +500,000
  CC 1100: GL 190000 (Due-to) -500,000
  
  → 양쪽 합산: 0 ✓

Step 4: 연결 결산 (Consolidation)

  연결 시스템에서 소거 실행 (ECC EC-CS: CX20 / S/4HANA: Group Reporting)
  
  Effect:
    Group 입장:
    ├─ Due-from (CC 1000) ↔ Due-to (CC 1100): 500,000 상계
    └─ 외부에 낸 비용 500,000만 남음
```

---

## 3. SD-MM: IC 판매 프로세스

### 회사간 판매 구조

**시나리오**: CC 1000이 고객에게 팔고, CC 1200의 플랜트가 고객에게 직접 배송

```
Step 1: 고객 주문 (CC 1000, Sales Org 1000)
  T-code: VA01
  ├─ Order Type: OR (표준 주문)
  ├─ Sold-to Party: 외부 고객
  ├─ Material: ABC-001, Qty 1,000 EA
  ├─ 고객 가격: PR00
  ├─ IC 가격: PI01 = 10,000 KRW (통계 조건)
  └─ Delivery Plant: 1200 (CC 1200 소속)

Step 2: 배송과 출고 (Plant 1200)
  T-code: VL01N → VL02N (Post Goods Issue)
  ├─ Plant 1200 재고: -1,000 EA (이동유형 601)
  └─ GL Posted (CC 1200):
      ├─ DR | 매출원가 (재고 평가액)
      └─ CR | 재고

Step 3: 고객 청구 (CC 1000)
  T-code: VF01 (Billing Type F2)
  └─ DR 고객 채권 / CR 매출

Step 4: 회사간 청구 (CC 1200 → CC 1000)
  T-code: VF01 (Billing Type IV)
  └─ GL Posted (CC 1200):
      ├─ DR 10,000,000 | GL 150100 (IC Receivable, 내부 고객)
      └─ CR 10,000,000 | GL 600100 (IC Sales)

Step 5: 회사간 송장 수령 (CC 1000)
  T-code: FB60 또는 IDoc 자동 전기
  └─ GL Posted (CC 1000):
      ├─ DR 10,000,000 | 매출원가 (IC)
      └─ CR 10,000,000 | GL 200100 (IC Payable, 공급사 = CC 1200)

Step 6: 결제
  T-code: F110 (CC 1000)
  └─ IC Payable 반제, CC 1200은 IC Receivable 반제

Step 7: 연결
  └─ IC Sales(1200) ↔ IC 매출원가(1000) 상계, 외부 매출만 남음
```

**회사 간 재고 이동(STO)**은 구매오더로 시작한다: ME21N (NB) → 납품 NLCC, 출고 643 → 입고 MIGO 101 → 회사간 청구 IV → MIRO.

### sapstack 검증

```
Evidence Loop:
1. VA03 → "Order #000100: Sales Org 1000, Plant 1200"
2. VL03N → "Delivery #000001: Plant 1200 → 고객"
3. MB51 → "GI #000001: Plant 1200 재고 -1000 EA (601)"
4. VF03 → "고객 청구 F2, 회사간 청구 IV 모두 생성되었는가?"
5. FBL5N (CC 1200) → "IC Receivable 10M"
6. FBL1N (CC 1000) → "IC Payable 10M"
7. FBICR3 → "양측 미결 항목이 일치하는가?"

문제 탐지:
- "Order-Delivery-GI-Billing 체인 끊김" 
  (예: F2는 있는데 IV 미생성)
- "IC Price vs Standard Cost 차이 이상" 
  (예: IC Price 12,000 vs Standard Cost 8,000 차이 50%)
- "STO 3-way 미일치"
  (예: PO 수량 vs GR 수량 vs Invoice 수량 차이)
```

---

## 4. 이전가격(Transfer Pricing) 설정

### 규제 배경

**K-세법 및 국제 기준**:

- **OECD Transfer Pricing Guidelines**: "Arm's Length Principle" (독립 제3자 가격 기준)
- **한국**: 국외특수관계인 거래는 「국제조세조정에 관한 법률」의 정상가격 원칙과 자료 제출 의무, 국내 특수관계인 거래는 법인세법 부당행위계산 부인
- **K-IFRS 제1024호**: 특수관계자 거래와 잔액 공시

### SAP 설정 (IC 가격 조건)

**T-code: VK11** (IC 가격 조건유형 PI01 금액/PI02 비율, 가격결정 절차는 V/08)

```
Material: ABC-001 (아래는 회사가 정하는 정책 예시. SAP 조건 레코드에는 금액·비율과 유효기간만 들어간다)
├─ Transfer Pricing Method:
│   ├─ [X] Standard Cost + Markup
│   │   └─ Standard Cost: 8,000 KRW
│   │   └─ Markup %: 25%
│   │   └─ IC Price = 10,000 KRW
│   │
│   ├─ [ ] Market Price (Benchmark)
│   │   └─ External Market Price: 11,000 KRW
│   │
│   └─ [ ] Full Cost
│       └─ Cost Allocation included
│
├─ Pricing Authority: CFO (결재자)
├─ Valid From: 2024-01-01
├─ Documentation Reference:
│   └─ "Transfer Pricing Study_2024.pdf"
│       (경영진 승인, 감사팀 보존)
│
└─ Validation Rules:
    ├─ IC Price >= Standard Cost (반드시)
    └─ IC Price <= Market Price (권장)
```

### 근거 문서

**보관할 기록 (예시)**:

```
Transfer Pricing Documentation:
├─ Year 1 (수립)
│   ├─ Executive Summary
│   │   └─ "ABC-001 IC Price = 10,000 (Standard Cost 25% 마진)"
│   │
│   ├─ Comparables Analysis
│   │   └─ "Market Research: 경쟁사 가격 9,500~11,500, 중앙값 10,500"
│   │   └─ "Our IC Price 10,000은 합리적 범위 내"
│   │
│   ├─ Board Approval
│   │   └─ "2024-01-15 이사회 승인"
│   │
│   └─ Compliance Sign-off
│       └─ "CFO, General Counsel 서명"

├─ Year 2-3 (보관)
│   └─ Annual Confirmation Letter
│       └─ "IC Price 변경 없음 (또는 변경 사유)"

└─ Audit Trail
    └─ 문서관리 시스템 또는 ArchiveLink에 보관
        └─ 과세당국 요청 시 법정 기한 안에 제출
```

### sapstack 검증

```
Evidence Loop:
1. VK13 (PI01) → "Transfer Pricing Rule: ABC-001 = 10,000"
2. VF05 (IC 청구 문서) → "최근 100건 청구 가격"
   ├─ 최고: 10,200 (±2%, OK)
   ├─ 최저: 9,800 (±2%, OK)
   └─ 평균: 10,005 (Rule과 일치 ✓)
3. FBL3N → "IC Revenue vs COGS 합계 검증"
4. Document Archive → "Transfer Pricing Study 최신 여부"

문제 탐지:
- "IC Order Price가 Rule을 초과: 11,500 (10,000 vs 15% 차이)"
- "IC Price가 표준원가보다 낮음: 7,500 vs 8,000 (확인 필요)"
- "Transfer Pricing 근거 문서 부재"
  (예: 2023년 문서는 있는데 2024년 신규 규칙 미증명)

sapstack Recommendation:
"Transfer Pricing Compliance 위험 3건:
1. ABC-001 IC Price 이상치 (11,500) → 근거 확인 필수
2. DEF-002 IC Price 원가 이하 → 근거 확인 후 수정 (정상가격 원칙 위험)
3. 2024년 TP 문서 미정비 → 감시 시 적발 위험

Action Plan:
- P1: DEF-002 IC Price 8,000 → 9,000으로 수정
- P2: ABC-001 Comparables Analysis 업데이트
- P3: 2024년 Transfer Pricing Study 수립 및 이사회 승인"
```

---

## 5. IC 소거(Elimination)

### 연결 결산에서의 소거

**원리**: IC 거래는 그룹 내 거래이므로, 연결 재무제표에서는 완전히 상계되어야 한다.

```
Individual Company Financials:
  CC 1000 Revenue: 1,000M
  CC 1000 → 1100 IC Sales: 100M
  Net External Revenue: 900M
  
  그룹 합산 COGS: 800M (내부 매입 100M 포함)
  Net External COGS: 700M

Consolidated (Group):
  Total Revenue: 1,000M - 100M (IC) = 900M (External only)
  Total COGS: 800M - 100M (IC) = 700M
  Group Gross Margin: 200M / 900M = 22.2%
  (내부 매입분이 모두 외부에 팔렸다고 가정. 재고로 남으면 미실현이익도 제거)
```

### Elimination 프로세스

**ECC EC-CS: CX20** (Consolidation Monitor) / **S/4HANA: Group Reporting**

```
Step 1: IC 거래 식별
  ├─ Sales (CC 1000): +100M
  ├─ COGS (CC 1100): +100M (IC 재료 입고 기준)
  └─ Status: "Posted" (개별 결산 완료)

Step 2: 소거 기준 설정
  T-code: CX54 (EC-CS Intercompany Elimination)
  ├─ 상계할 계정 쌍: 채권 150100 ↔ 채무 200100, 매출 600100 ↔ 매출원가
  ├─ 거래상대방(Trading Partner)이 전표에 있어야 짝을 찾을 수 있음
  └─ 허용 차이와 차이 계정 지정

Step 3: 소거 실행
  연결 시스템에서 실행 (CX20 또는 Group Reporting의 Consolidation Monitor)
  ├─ 매출 100M ↔ 매출원가 100M 상계
  ├─ IC 채권 ↔ IC 채무 상계
  └─ 개별 회사의 FI 잔액(FS10N)은 바뀌지 않음

Step 4: Consolidation Report
  연결 시스템의 보고서에서 확인
  ├─ Revenue (External): 900M (= 1,000M - 100M IC)
  ├─ COGS (External): 700M (= 800M - 100M IC)
  └─ Gross Profit: 200M
```

### 수동 소거 (Manual Elimination)

**자동화 실패 시** (예: 양측 금액 불일치):

```
Scenario: IC AR/AP 미대사

CC 1000 (매도자):
  AR Balance (to CC 1100): 100M (미회수)

CC 1100 (매수자):
  AP Balance (to CC 1000): 95M (미지급, 5M 차이)

Manual Elimination:
  T-code: CX50 (EC-CS 수동 전기)
  
  Document Type: 연결 시스템의 조정 분개 (예시, 개별 회사 장부에는 전기하지 않음)
  Description: "IC Manual Elimination - April 2024"
  
  Line 1: DR 95M   | GL 200100 (AP, CC 1100)
  Line 2: CR 95M   | GL 150100 (AR, CC 1000)
  
  Line 3: DR 5M    | GL 800900 (IC Adjustment) ← 차이 계정
  Line 4: CR 5M    | GL 150100 (AR, CC 1000)
  
  Result:
  ├─ GL 150100 (AR): 100M - 95M - 5M = 0 ✓
  ├─ GL 200100 (AP): 95M - 95M = 0 ✓
  └─ GL 800900 (Adjustment): 5M (조사 대기)
```

**차이 원인 분석**:

```
Investigation:
  5M 차이 원인:
  ├─ Hypothesis 1: 환율 변동 (달러 결제)
  │   └─ Actual: 환율 차이 3M, 설명 가능 (O)
  │
  ├─ Hypothesis 2: 반품 미기록
  │   └─ Actual: 반품 기록 발견 2M (O)
  │
  └─ Hypothesis 3: 오류 또는 기록 누락
      └─ Actual: 차이 0M (설명됨 ✓)

Final Adjustment:
  GL 800900 → Adjustment 결론
  ├─ 설명 가능 부분: 5M 전액 (환율 3M + 반품 2M)
  └─ Status: "Closed" (조사 완료)
```

---

## 6. IC 대사(Reconciliation)

### Monthly IC Reconciliation Process

**주기**: 월 2회 (5일, 20일)

```
Step 1: IC 거래 식별
  T-code: FBL1N (Vendor) / FBL5N (Customer)
  
  Query:
  ├─ Vendor Type: "IC Company" (회사 1000-1300)
  ├─ Period: Current Month
  └─ Report:
      ├─ CC 1000 → CC 1100 AR: 500M
      ├─ CC 1000 → CC 1200 AR: 300M
      └─ CC 1100 → CC 1000 AP: ???

Step 2: 양측 금액 비교
  CC 1000 입장 (매도자):
    ├─ Sales: 500M (1100), 300M (1200)
    └─ Total: 800M
  
  CC 1100 입장 (매수자):
    ├─ Purchases: 500M (from 1000)
    └─ Payable: 500M (ok) ✓
  
  CC 1200 입장 (매수자):
    ├─ Purchases: 300M (from 1000)
    └─ Payable: 295M (불일치! -5M) ⚠️

Step 3: 불일치 원인 분석
  T-code: MB51 (Material Movement)
  ├─ GR (Goods Receipt): 300 EA @ 1M/EA
  ├─ Return Delivery: 5 EA @ 1M/EA ← 매수자만 반영!
  ├─ Issue: "CC 1200은 반품 5 EA를 차감, CC 1000은 미차감"
  ├─ Cause: "CC 1000에서 반품 Credit Memo 미발행"
  └─ Action: "CC 1000에서 Credit Memo 생성 필요"

Step 4: 조정 (Correction)
  T-code: VA01 (반품 오더) → VF01 (Credit Memo), CC 1000
  ├─ Return Qty: 5 EA
  ├─ Credit Amount: 5M
  └─ GL Posted (CC 1000):
      ├─ DR 5M | GL 600100 (Sales Revenue)
      └─ CR 5M | GL 150100 (AR, CC 1200)
      
  Result: CC 1000 AR = 300M - 5M = 295M = CC 1200 AP ✓

Step 5: Formal Reconciliation Report (월말)
  T-code: FBICR3 (거래처 미결 항목 대사)
  
  IC Reconciliation Report:
  ┌──────────────────────────────────────┐
  │ CC Pair   │ Amount │ Status │ Action │
  ├──────────────────────────────────────┤
  │ 1000→1100 │ 500M   │  OK    │   -    │
  │ 1000→1200 │ 295M   │  OK    │   -    │
  │ 1000→1300 │  50M   │  OK    │   -    │
  │ 1100→1000 │  10M   │  Diff  │ Adjust │
  ├──────────────────────────────────────┤
  │ TOTAL     │ 855M   │ 98.8%  │ 확인중 │
  └──────────────────────────────────────┘
  
  Tolerance Level: 회사 정책 (예: 855M × 1% = 8.55M)
  Status: 1100→1000 차이 조정 후 완료
```

---

## 7. 한국 특수: 세법 요구사항

### 7.1 전자세금계산서 (e-Tax Invoice)

**요구사항**:

```
국내 IC 거래 (CC 1000 → CC 1400, 둘 다 한국 법인인 경우):
  ├─ CC 1000: 공급자 (사업자등록번호 예: 1111111111)
  ├─ CC 1400: 공급받는자 (별도 법인이므로 사업자등록번호도 별도)
  │   └─ 해외 법인(CC 1100 일본)으로의 수출은 영세율, 세금계산서 발급 대상 아님
  │
  ├─ e-Tax Invoice 발급:
  │   ├─ Invoice Number: (예: 20240410-00001)
  │   ├─ Supplier: 1111111111 (CC 1000)
  │   ├─ Recipient: 2222222222 (CC 1400)
  │   ├─ Amount: 500,000 KRW (+ 부가세 50,000)
  │   └─ Issue Date: 2024-04-10
  │
  └─ 함께 확인할 것:
      ├─ 발급 기한: 공급월의 다음 달 10일까지
      ├─ 국세청 전송: 발급일 다음 날까지
      └─ 국외특수관계인 거래: 국제거래 관련 자료 제출 (국제조세조정에 관한 법률)
```

**SAP 연동**:

```
T-code: FB70 (Invoice Entry)
├─ Document Type: DR (Customer Invoice)
├─ Tax Code: 매출세 10% 코드 (회사 설정)
├─ GL Account: 600100 (Sales Revenue)
└─ Amount: 500,000 KRW

발급·전송:
  ├─ T-code: EDOC_COCKPIT (SAP Document Compliance) 또는 회사가 쓰는 전자세금계산서 솔루션
  ├─ 상태: 국세청 전송 결과 확인
  └─ 승인번호를 SAP 전표와 연결
```

### 7.2 원천징수 (Withholding Tax)

**IC 용역료 거래 시**:

```
국내 법인 간 용역료:
  └─ 일반적으로 원천징수 대상이 아님 (세금계산서로 처리)
     3%는 개인 사업소득 지급에 쓰는 세율

해외 관계회사에 지급 (사용료, 이자, 배당, 인적용역 등):
  ├─ 원천징수 여부와 세율은 소득 구분과 조세조약에 따라 다름
  ├─ 제한세율을 적용하려면 신청서 등 증빙 필요
  └─ 신고·납부: 지급일이 속한 달의 다음 달 10일까지

SAP 처리:
  ├─ 공급사 마스터에 원천세 유형·코드 지정 (LFBW)
  ├─ T-code: FB60 / F-43 (송장), F110 (지급 시 원천세 전기)
  └─ GL Posted (지급 시): DR 공급사 / CR Bank / CR 원천세 예수금
```

### 7.3 관계회사 공시 (Disclosure)

**K-IFRS 제1024호 (특수관계자 공시)**:

```
연차 재무제표 주석에 포함:
├─ 주석: Related Party Transactions
│   │   (연결 범위 안의 거래는 연결재무제표에서 소거. 아래는 별도재무제표 공시 예시)
│   ├─ "Company Code 1000과 1100 간 IC Sales"
│   │   └─ Amount: 1,200M (YoY +15%)
│   │   └─ Transfer Price: Cost + 25% Margin
│   │   └─ Board Approval: 2024-01-15
│   │
│   ├─ "Company Code 1000의 Service Cost 배부"
│   │   └─ Amount: 500M
│   │   └─ Basis: Proportional to Revenue
│   │
│   └─ "Company Code 1100 Loan from CC 1000"
│       └─ Principal: 50,000M
│       └─ Interest Rate: 3% p.a.
│       └─ Maturity: 2027-01-01
│
└─ Related Party Balances (Period-end)
    ├─ AR (to Affiliates): 800M
    ├─ AP (to Parent): 500M
    └─ Loans Payable: 50,000M
```

---

## 8. IC 거래 모니터링 (sapstack)

### 점검 규칙 예시

운영자가 조회 결과를 가져오면 아래 기준으로 확인한다. sapstack은 SAP에 접속하지 않으며 실시간 감시나 차단도 하지 않는다.

```
Rule 1: IC Price vs Transfer Pricing Rule
  Condition: IC 청구 가격 ≠ PI01 조건 레코드 가격 ± 2%
  Action: Warning Alert → Finance Manager
  Example: "Order ABC-001: 10,500 vs Rule 10,000 (5% 초과)"

Rule 2: IC AR/AP Reconciliation
  Condition: |FBL5N AR (CC 1000) - FBL1N AP (CC 1100)| > Tolerance
  Action: Blocking Alert (월 5일, 20일 자동 확인)
  Example: "IC Mismatch CC 1000→1100: 500M AR vs 495M AP (5M 차이)"

Rule 3: IC Aging Analysis
  Condition: IC AR/AP 미결제 > 90 days
  Action: Priority Alert → CFO
  Example: "IC Aged Receivable: 300M (120일 이상), 회수 추진 필요"

Rule 4: Transfer Pricing Documentation
  Condition: PI01 조건 변경 이력 vs Documentation 최신 여부
  Action: Reminder Alert
  Example: "Transfer Pricing Rule 변경됨 (2024-03-01), 근거 문서 업데이트 대기"

Rule 5: IC Elimination Completeness
  Condition: (Post-elimination GL Balance != 0) for IC Accounts
  Action: Blocking Alert (연결 결산 전)
  Example: "GL 190000 미소거: 10M (Tolerance 100K 초과), 조사 필수"
```

### Sample Report: Weekly IC Status

```
IC Status Report (예시)
Weekly Report: 2024-04-08 ~ 2024-04-14

1. IC Volume Summary
   ├─ IC Sales (this week): 50M
   ├─ IC Purchases (this week): 50M
   └─ IC Pricing Compliance: 99.8% (1 exception)

2. Aging Analysis
   ├─ 0-30 days: 400M (80%) ✓
   ├─ 31-60 days: 80M (16%) ⚠️ (Action Plan Required)
   └─ 61+ days: 20M (4%) 🔴 (Urgent Collection)

3. Exceptions
   ├─ Exception 1: IC Price Variance
   │   └─ Material: DEF-002, Order #100120
   │   └─ Price: 11,500 (Rule 10,000, +15% exceed)
   │   └─ Owner: Finance Manager
   │   └─ Action: Comparables Review (Due: 2024-04-15)
   │
   └─ Exception 2: IC AR/AP Mismatch
       └─ CC Pair: 1000→1200
       └─ Difference: 5M (0.6%, within tolerance)
       └─ Status: Pending Credit Memo (Expected: 2024-04-10)

4. Transfer Pricing Compliance
   ├─ Documentation Status: Current ✓
   ├─ Rule Changes (YTD): 0
   └─ Next Review Date: 2024-06-30

5. Recommendations
   └─ "IC Aging 31-60일 건 중 80M은 계약 조건상 정상.
      단, 61+ 일 20M은 지급 지연.
      예상 회수: 2024-05-01"
```

---

## 결론

IC 거래는 **다중 회사코드 환경의 필수 요소**이지만, **복잡도의 근원**이기도 하다.

**sapstack의 역할**:

1. **IC Price 모니터링** → Transfer Pricing Rule 준수 여부 확인
2. **AR/AP 대사** → 양측 금액 불일치 조기 탐지
3. **Elimination 검증** → 연결 결산 전 미소거 건 식별
4. **세법 준수** → 전자세금계산서, 원천징수, 공시 요구사항 추적
5. **근거 문서** → Transfer Pricing 최신성 및 감시 대응 준비

대기업 CFO의 관점에서 IC 거래는 "투명성과 규정 준수"의 시험대다. sapstack이 그 시험을 통과하도록 돕는 도구다.
