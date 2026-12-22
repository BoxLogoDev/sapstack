# 다중 회사코드 운영 가이드

## 개요

대기업 SAP 환경에서는 단일 회사가 아닌 다중 회사코드(Company Code)를 운영한다. 이는 법인 분리, 지역별 회계 기준, 세무 보고 요구사항에 따라 필요한 구조다.

**sapstack의 역할**: 다중 회사코드 환경에서 오류를 조기 감지하고, 결산 프로세스의 병목을 식별하며, 회사코드 간 거래 일관성을 검증한다.

---

## 1. 다중 회사코드 도입 이유

### 법인 구조와 회계 분리

| 이유 | 예시 | SAP 구현 |
|------|------|---------|
| **법인 분리** | A 회사(주), B 회사(자회사) | Company Code 별 독립 결산 |
| **지역 간 세무** | 한국/일본/미국 | 각 국가별 법정 회계 규칙 적용 |
| **사업부 분리** | 제조/유통/금융 | 별도 법인이면 회사코드, 같은 법인이면 이익센터·세그먼트 |
| **관리회계** | 이익센터 분석 | Controlling Area가 N개 회사코드 포함 |

### 한국 특수성

- **법인세법**: 독립 법인 → 개별 신고, 자회사는 별도 회계연도 가능
- **연결재무제표**: K-IFRS 기준, 종속회사와의 내부거래 소거 필수
- **전자세금계산서**: 회사코드별 고유 사업자등록번호 필수
- **원천징수**: 해외 관계회사에 사용료·이자·배당 등을 지급할 때 소득 구분과 조세조약에 따라 세율이 다름

---

## 2. 회사코드 구조 설계

### 기본 마스터 데이터 구조

```
Company (OX15)
  ├─ Company Code 1000 (한국)
  │   ├─ Chart of Accounts (H1)
  │   ├─ Fiscal Year Variant (K4)
  │   ├─ Controlling Area (KOREA_CO 예시, 실제 키는 4자리)
  │   ├─ Sales Organization (한국_SO)
  │   └─ Plant (Plant 1100, 1200)
  │
  ├─ Company Code 1100 (일본)
  │   ├─ Chart of Accounts (H1)  ← 동일 CoA 권장
  │   ├─ Fiscal Year Variant (V3, 4월 시작인 경우)
  │   ├─ Controlling Area (회계연도 변형이 다르면 별도 CO 영역)
  │   └─ Sales Organization (일본_SO)
  │
  └─ Company Code 1200 (미국)
      └─ ...
```

### 핵심 설정

1. **Chart of Accounts (CoA) 공유 vs 분리**
   - 권장: 모든 회사코드가 **동일 CoA 사용** (H1)
   - 예외: 국가별 법정 계정이 다를 경우 별도 CoA (H2, H3)
   - 비용: CoA당 I18N(번역), Master Data 유지보수 증가

2. **Fiscal Year Variant**
   - 대부분 K4 (Jan-Dec, 특별기간 4개)
   - 일본: 4월 회계연도 → V3 (Apr-Mar)
   - 한 관리회계 영역에 묶는 회사코드는 회계기간 수와 기간 경계가 같아야 함

3. **결산 통화**
   - Group Currency: KRW (한국 본사)
   - Local Currency: JPY (일본), USD (미국)
   - 추가 병렬 통화가 필요하면 별도 지정 (예: EUR)

---

## 3. FI: 다중 회사코드 결산 프로세스

### 3-Step 결산 구조

```
Step 1: 개별 결산 (Individual Company Close)
├─ CC 1000 (한국): 11월 20일 ~ 12월 5일
├─ CC 1100 (일본): 11월 25일 ~ 12월 10일
└─ CC 1200 (미국): 11월 30일 ~ 12월 15일

Step 2: 내부거래 소거 (Intercompany Elimination)
├─ IC 거래 대사
├─ 소거 전표 자동/수동 입력
└─ 미결제 IC 확인

Step 3: 연결 결산 (Consolidated Closing)
├─ 연결 조정 (통합 계정)
├─ 지배권 분석 (지분율)
└─ 최종 Group 재무제표
```

### 개별 결산 체크리스트

**FI-CL (Financial Close)**

| 항목 | T-code | 체크 |
|------|--------|------|
| 미결항목 자동 반제 | F.13, FBL1N, FBL5N | 미결제 AP/AR 확인 |
| 환차손익 | F.05 / FAGL_FC_VAL | 월말 환율 조정 |
| 선급금 소거 | F-54, F-39 | 선급금·선수금 반제 |
| 유형자산 감가상각 | AFAB | 매월 실행 |
| 실제원가 결산 | CKMLCP | 실제원가 사용 시, 표준원가 vs 실제원가 |
| 충당금 | FB50 | 미수금충당금, 재고 평가충당금 |
| 매출 인식 (ASC606) | VF44 (ECC) | 수익 조정, S/4HANA는 RAR |

### sapstack의 활용: FI 다중 회사코드 검증

```
Evidence Loop:
1. FCLOCO 태스크 상태 → 지연 회사코드 확인
2. FBL1N (Vendor Ledger) → 회사코드별 미결제 건수
3. FBL5N (Customer Ledger) → 회사코드별 주의 대상
4. FS10N (G/L Balance) → 회사코드별 변동성 높은 계정 추출
5. F.01 (Financial Statements) → 회사코드 간 이상 구조 확인

진단:
- "CC 1100에서 미결제 AP가 전월 대비 200% 급증"
- "미결항목 반제가 누락된 회사코드 3곳 발견"
- "환차손익이 정상 범위를 벗어남 (CC 1200, USD)"
```

---

## 4. CO: 관리회계 다중 회사코드 운영

### Controlling Area와 회사코드 관계

```
Controlling Area (KOREA_CO)
  │
  ├─ Company Code 1000
  ├─ Company Code 1100 (일본, 회계연도 변형이 K4와 같은 기간 구조일 때만)
  └─ Company Code 1200 (미국)
```

**1:N 구조**: 하나의 Controlling Area가 여러 회사코드를 포함. 운영 CoA와 회계기간 구조가 같아야 한다. 위 2장 예시처럼 일본이 V3이면 별도 CO 영역이 필요하다.

### Cost Allocation & Routing

**배부 규칙 (Distribution Rules)**

| 배부 주체 | 배부 대상 | 방법 | 기준 |
|----------|----------|------|------|
| Cost Center 총무팀 (1000) | 제조(1000, 1100, 1200) | 자동 | 인원수, 매출액 |
| 공장(Plant 1100) 유틸리티 | 부서별 비용 배부 | Cycle (KSV5) | 에너지 사용량 |
| 본사 관리비 | 사업부별 배부 | Periodic | 손익 기준 |

**배부 순환 설정 (KSU1/KSV1)**

```
배부 비율 (고정 비율 규칙)
  - 1000: 50%
  - 1100: 30%
  - 1200: 20%

실행: KSU5 (Assessment) / KSV5 (Distribution)
→ Test Run → 결과 확인 → 실제 실행
```

### 검증 및 대체 (Reconciliation & Adjustment)

**FI-CO Reconciliation**

| CO 계정 | FI 계정 | 대사 T-code | 주기 |
|---------|---------|-----------|------|
| Cost Center 실적 (KSB1) | FI G/L Balance (FS10N) | 두 결과 비교 | Monthly |
| Profit Center PL | FI Segment Report | KE5Z | Monthly |

**수동 대체 (Manual Posting)**

```
KB11N: Manual Reposting to Cost Center
- Cost Center: 1000-0100-0001 (총무팀)
- Amount: 500,000 KRW
- Cost Element: 400100 (인건비)

OKP1: 마감 후 CO 기간 잠금 (관리회계 영역·연도·버전·거래별)
```

### sapstack의 역할: CO 검증

```
Evidence Loop:
1. KSB1 (Line Item Report) → 회사코드별 배부 추적
2. KS03 (Cost Center Master) → 회사코드 할당 확인
3. KE53 (Profit Center Master) → Profit Center 정의 체크
4. KSU5/KSV5 실행 결과 → 배부 성공/실패 원인

진단:
- "일본(1100) 매출 배부 시 회사코드 누락됨"
- "배부 권한이 미국(1200)에만 없음"
- "Periodic Repostings 5곳 미실행"
```

---

## 5. MM: 플랜트 & 회사코드 매핑

### 플랜트 구조

```
Company Code 1000 (한국)
  ├─ Plant 1100 (서울 공장)
  ├─ Plant 1200 (부산 공장)
  └─ Plant 1300 (대구 공장)

Company Code 1100 (일본)
  ├─ Plant 2100 (도쿄)
  └─ Plant 2200 (오사카)
```

**핵심**: 플랜트는 **1개 회사코드에만 속함**. 회사코드 간 재고 이동은 **STO (Stock Transfer Order)**로 처리.

### Stock Transfer Order (회사간 STO)

**프로세스**:

```
Supplying Company Code 1000
  ├─ Storage Location: 01
  └─ Material: MAT-001
     │
     (STO 생성: ME21N, 타입 NB)
     │
     ↓
Receiving Company Code 1100
  ├─ Plant 2100
  └─ Storage Location: 01
```

**설정 (SPRO: 구매관리의 재고이전오더 설정)**:

```
Supplying Plant:    1100
Receiving Plant:    2100
Delivery Time:      10 days
납품 유형(NLCC)과 회사간 청구 유형(IV): 설정 필수
```

**회계 처리**:

| 단계 | 회사코드 | T-code | GL 계정 |
|------|----------|--------|---------|
| STO 생성 | 1100 (수령) | ME21N | 전기 없음 |
| 출고 (643) | 1000 (공급) | VL02N | 매출원가 / 재고 |
| 입고 (101) | 1100 | MIGO | 재고 / GR/IR |
| 회사간 청구 (IV) | 1000 | VF01 | IC 채권 / IC 매출 |
| 송장 | 1100 | MIRO | GR/IR / IC 채무 |

**sapstack 검증**:

```
Evidence Loop:
1. MB51 (Movement History) → STO 거래 추적
2. MMBE (Stock Overview) → 회사코드별 보유 재고
3. VL10G (Outbound Delivery) → Company Code 간 배송 상태
4. MIRO (Invoice) → IC 청구서 일치율

진단:
- "미체결 STO 45건: 배송 지연 평균 12일"
- "출고(643)는 끝났지만 회사코드 1100의 입고가 없는 STO"
- "MIRO 미일치: 발주수량 ≠ 입고수량 (8건)"
```

---

## 6. SD: 회사간 판매 (Intercompany Sales)

### IC 판매 구조

```
고객
  │
  → Sales Organization (1000_SO): 주문을 받는 판매 회사
      │
      → Plant (2100, CC 1100 소속): 고객에게 배송하는 공급 회사

결과:
1. 판매 회사 (CC 1000): 고객 청구 F2로 외부 매출 인식
2. 공급 회사 (CC 1100): 회사간 청구 IV로 IC 매출 인식 (IC 가격)
3. IC 소거: 연결 결산 시 상계
```

### 회사코드별 Sales Organization 매핑

키는 설명용이다. 실제 판매조직은 4자리, 유통경로와 제품군은 2자리다.

| Company Code | Sales Organization | Division | Distribution Channel |
|--------------|-------------------|-----------|---------------------|
| 1000 | 1000_SO | 01 | 10 (Wholesale) |
| 1100 | 1100_SO | 01 | 20 (Retail) |
| 1200 | 1200_SO | 01 | 10 (Wholesale) |

### 이전가격(Transfer Pricing) 설정

**IC 조건유형 PI01** (VK11): IC 가격 결정 규칙

```
Material: MAT-001
From Plant: 1100 → To Plant: 2100

Pricing Rule:
  - Standard Cost + 10% margin
  - 또는 Market Price (Benchmark)
  - 또는 Cost+

세법 요구사항 (국제조세조정에 관한 법률, 국외특수관계인 거래):
  - "독립된 제3자 간 거래가격(Arm's Length Principle)"
  - 정상가격 산출 근거 문서 보관, 제출 기한은 세무 담당자 확인
```

**sapstack 추적**:

```
Evidence Loop:
1. VA03 (Sales Order) → 주문 회사코드 추적
2. VF03 (Billing Document) → IC 청구 가격 검증
3. VF04 (Billing) → 미청구 건 식별
4. VF05 (Billing List) → 회사코드 간 가격 이상치

진단:
- "CC 1000 → 1100 IC 판매 가격이 표준원가보다 낮음"
- "미청구 IC 주문 3개월 누적: 총액 5,000만 원"
- "회사코드 1200에서 이전가격 문서 부재"
```

---

## 7. HR: 인사 조직 vs 회사코드

### 조직 구조

```
Company Code 1000
  ├─ Personnel Area 01 (본사)
  ├─ Personnel Area 02 (공장)
  └─ Personnel Area 03 (영업)

Company Code 1100 (일본)
  └─ Personnel Area 11 (도쿄 지사)
```

**핵심 관계**:

| HR 개체 | FI 개체 | 연결 |
|---------|---------|------|
| Personnel Area | Company Code | 인사영역마다 회사코드 1개 지정 (T500P) |
| Personnel Subarea | (직접 연결 없음) | 근무지, 근무시간·임금 규칙 |
| 임금유형 | GL Account | 기호 계정을 거쳐 급여 비용으로 전기 |

### 급여(Payroll) 회사코드별 처리

**실행 (PC00_M41_CALC, 한국)**:

```
Payroll Run:
  - Country: KR (한국)
  - Company Code: 1000
  - Personnel Area: 01
  - Period: 202403
  - Run Date: 2024-03-25
  
→ 급여 전기 실행(PC00_M99_CIPE) 후 GL 400100 (Cost Center 4110)
```

**다국가 급여**:

```
JP Payroll (Company Code 1100)
  - Tax Rules: JP 소득세, 사회보험
  - Currency: JPY
  - GL Account: 별도 설정 (일본 회계 규칙)

US Payroll (Company Code 1200)
  - Tax Rules: Federal + State (NY, CA 등)
  - Currency: USD
  - GL Account: GAAP 기준
```

---

## 8. 기간마감(Period End Close) 체크리스트

### 다중 회사코드 결산 순서

```
Day 1-3: 회사코드별 거래 입력
├─ SD: 배송 및 청구서 마감
├─ MM: 재고 조사 및 평가
└─ HR: 급여 확정

Day 4-7: 개별 결산
├─ FI-CL: 회사코드 1000 마감
├─ FI-CL: 회사코드 1100 마감
└─ FI-CL: 회사코드 1200 마감

Day 8-10: 내부거래 정산
├─ IC 대사 (FBICR3)
├─ 소거 전표 입력
└─ 미결제 확인

Day 11-12: 연결 결산
├─ 연결 조정 (통합 재무제표)
├─ 지배권 분석
└─ 최종 승인
```

### 자동화 도구

**Closing Cockpit (FCLOCO)**

```
Status Dashboard:
┌─────────────────────────────────────┐
│ Company Code | Step | Status | User │
├─────────────────────────────────────┤
│ 1000        | FI   | 완료  | 김○○ │
│ 1100        | FI   | 진행중 | 이○○ │
│ 1200        | FI   | 미시작 |  -  │
└─────────────────────────────────────┘

sapstack 활용:
- 운영자가 가져온 진행 상황 정리
- 지연 회사코드 조기 경고
- 이전 개월 대비 소요시간 분석
```

**자동 검증 규칙**

| 규칙 | 조건 | 액션 |
|------|------|------|
| FI 밸런스 | Debit ≠ Credit | SAP가 전기 차단 |
| IC 대사 | 송신 ≠ 수신 | 대사표 생성 |
| 환율 | 월말 환율 미등록 | 적용 확인 |
| GL 계정 | 전기 차단 계정 사용 | SAP가 전기 거부 |

---

## 9. sapstack 다중 회사코드 진단 시나리오

### 시나리오 1: 연결 결산 지연

```
증상:
- Group Consolidation 예정일 3일 전
- Company Code 1100 (일본)에서 신호 없음

Evidence Loop:
1. FCLOCO → "Company Code 1100: 외화평가 태스크 미완료"
2. FBL5N → "Customer 1000-JS-001의 미수금 5,000만 엔 미대사"
3. FS10N → "GL 150100 (미수금): 이상 증가"
4. 외화평가 실행 이력 → "FAGL_FC_VAL 미실행" (12월 31일)

진단:
"일본 회사코드 환율 조정 미완료로 인한 결산 지연.
이전 개월 평균 소요시간 대비 2일 초과."

추천:
- FAGL_FC_VAL 실행 (ECC는 F.05, 환차손익 자동 전기)
- 남은 결산 태스크 진행
- 예상 완료: 2024-01-04
```

### 시나리오 2: IC 거래 소거 오류

```
증상:
- 연결 재무제표 총자산이 전월 대비 이상 높음 (± 3%)

Evidence Loop:
1. 연결 시스템 → "IC 소거 전 합산 총자산: 1,000억"
2. 연결 시스템 → "IC 소거 후 총자산: 925억 (기대: 920억)"
3. FBICR3 → "Due-to/Due-from 계정 대사 불일치"
4. FBL5N (CC 1000) → "Company 1100 미수금: 80억"
5. FBL1N (CC 1100) → "Company 1000 미지급금: 75억 (불일치!)"

진단:
"IC 미수금-미지급금 5억 원 불일치.
예상원인: 1100에서 송금 건이 미기록되었거나,
1000에서 수령 기록 시점 차이."

추천:
- 누락된 송금·수령을 해당 회사코드에 전기
- F.13 (Automatic Clearing) 실행
- 연결 시스템에서 IC 소거 다시 실행
```

### 시나리오 3: 다중 회사코드 권한 이슈

```
증상:
- Company Code 1200 (미국)의 사용자가 결산 스텝 진행 불가

Evidence Loop:
1. SU53 → "F_BKPF_BUK: 회사코드 1200, Activity 01 권한 부재"
2. SU01 → "사용자에게 한국용 결산 롤만 할당됨"
3. SUIM → "회사코드 1200을 포함한 롤을 조회"

진단:
"회사코드 1200에 대한 FI 전기 권한 부재."

추천:
- 회사코드 1200용 파생 롤을 PFCG에서 만들어 할당 (승인 후)
- 사용자 비교(User Comparison) 실행
- 권한 테스트: FCLOCO 재접속
```

---

## 10. 모범 사례 및 주의사항

### Best Practices

1. **Master Data 동기화**
   - CoA 변경 시 모든 회사코드에 즉시 반영
   - GL Account 신설은 변경관리 승인 후 배포

2. **정기 Reconciliation**
   - FI 보조원장-총계정원장 월 1회 (F.03)
   - IC 거래 월 2회 (FBICR3)
   - GL Balance 주 1회 (FS10N)

3. **감사 추적**
   - 모든 수동 대체는 Change Document 보관 (전표 변경 이력: FB04)
   - STO 거래는 MB51 자재문서로 추적
   - 권한 변경은 SUIM 변경 문서로 추적

### 주의사항

| 항목 | 주의 | 대책 |
|------|------|------|
| **CoA 변경** | 회사코드별 Chart 다르면 Consolidation 복잡 | 표준 CoA 유지, 예외 최소화 |
| **환율 조정** | 미실행 시 외화 잔액이 월말 환율로 평가되지 않음 | 월말 FAGL_FC_VAL 배치 예약 |
| **IC 소거** | 송신-수신 시차 발생 | 월말 3일 이상 여유 |
| **권한 분리** | CFO ≠ Controller 권한 동일 시 부패 위험 | 역할 분리 강화 (SoD) |

---

## 결론

다중 회사코드 운영은 **구조화된 프로세스**, **정기적 검증**, **감시 도구**의 조합이다.

**sapstack은 이 세 가지를 돕는다**:

1. **구조 이해** (Evidence Loop로 현재 상태 파악)
2. **이상 탐지** (임계값 벗어난 거래 식별)
3. **근본원인 분석** (T-code 로그 + Master Data 연결)

대기업 CFO가 원하는 것은 **"결산 완료까지 남은 일자"**가 아니라 **"다음에 터질 문제가 무엇인가"**이다. sapstack이 그 질문에 답하는 도구다.
