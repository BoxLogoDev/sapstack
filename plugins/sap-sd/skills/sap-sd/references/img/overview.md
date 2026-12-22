# Sales and Distribution (SD) IMG 구성 가이드

## SPRO 경로
`SPRO → Sales and Distribution → [하위 영역]`

## SD IMG 트리 구조

아래는 작업 영역별로 묶은 분류이며, 노드 이름은 실제 IMG 메뉴 이름과 다를 수 있습니다.

### 1단계: 기본 설정 (Foundational Setup)
```
Sales and Distribution
├── Organization & Assignment
│   ├── Org. Unit (OVX5, OVXI, OVXB)
│   │   ├── Sales Org
│   │   ├── Distribution Channel
│   │   └── Division
│   ├── Sales Area Assignment (OVXG)
│   └── Plant Assignment to Sales Org (OVX6)
├── Basic Functions
│   ├── Document Types (VOV8)
│   │   ├── Quotation (QT, 독일어 AG)
│   │   ├── Sales Order (OR, 독일어 TA)
│   │   └── Quantity Contract (CQ, 독일어 KM)
│   ├── Number Range (VN01)
│   └── Item Categories (VOV7, VOV4)
└── Partner Functions (VOPA)
    ├── Sold-to Party (SP)
    ├── Ship-to Party (SH)
    ├── Bill-to Party (BP)
    └── Payer (PY)
```

### 2단계: 가격결정 & 조건 (Pricing & Conditions)
```
Pricing and Conditions
├── Pricing Procedure (V/08)
│   ├── Procedure Definition
│   ├── Condition Types (V/06)
│   └── Access Sequences (V/07)
├── Condition Tables (V/03, V/04, V/05)
│   ├── Standard Pricing Table
│   ├── Customer-specific Table
│   └── Material-specific Table
└── Pricing Procedure Assignment (OVKK)
    ├── Sales Org + Dist Channel + Division
    ├── Document Pricing Procedure + Customer Pricing Procedure
    └─ Pricing Procedure Selection
```

### 3단계: 계정결정 (Account Determination)
```
Account Determination & GL Integration
├── Account Determination (VKOA)
│   ├── Account Key (ERL, ERS, ERF)
│   └─ GL Account Assignment
├── Revenue Account (ERL)
├── Revenue Deduction (ERS)
│   ├── Discount
│   └── Surcharge / Deduction
├── Freight (ERF)
└── Tax (MWS — VKOA가 아니라 세금코드 계정 설정 OB40)
```

### 4단계: 복사제어 (Copy Control)
```
Copy Control & Document Flow
├── Sales Order → Delivery (VTLA)
├── Delivery → Billing (VTFL)
├── Order → Billing (VTFA)
├── Order → Order (VTAA)
├── Item Category Determination (Assign Item Categories)
│   └─ Sales Document Type + Item Category Group + Usage + Higher-level Item
└── Schedule Line Category Assignment (VOV4)
```

### 5단계: 여신관리 (Credit Management)
```
Credit Management & Risk
├── ECC: FD32 (Classic Credit Management)
├── S/4: UKM_BP (SAP Credit Management)
├── Credit Check (OVA8)
│   ├── Static Check
│   ├── Dynamic Check
│   └── SAP Credit Management Check (S/4)
└── Risk Categories (OB01, ECC) / Risk Classes (S/4)
```

### 6단계: 배송 & 물류 (Delivery & Logistics)
```
Delivery & Shipping
├── Shipping Points (OVXD, 플랜트 할당 OVXC)
├── Loading Groups (SPRO: Logistics Execution → Shipping)
├── Routes (0VTC)
├── Picking 관련 항목 카테고리 (OVLP)
└── GR/GI Posting
    ├── Goods Issue (Movement Type 601)
    └── Stock Reservation
```

### 7단계: 빌링 (Billing)
```
Billing
├── Billing Document Types (VOFA)
├── Billing Plan (OVBI)
├── Condition Type for Billing
├── Output Control (NACE)
│   ├── Invoice Output (RD00 Print)
│   └─ EDI Output
└── Dunning (F150) — FI 영역에서 설정
```

## 필수 구성 우선순위

| 순서 | 영역 | T-code | 단계 | 필요성 |
|------|------|--------|------|--------|
| 1 | 조직단위 정의 | OVX5, OVXI, OVXB | 기본 | 필수 |
| 2 | 판매조직 할당 | OVX3, OVXG, OVX6 | 기본 | 필수 |
| 3 | 문서유형 | VOV8 | 기본 | 필수 |
| 4 | 번호범위 | VN01 | 기본 | 필수 |
| 5 | 가격절차 | V/08 | 필수 | 필수 |
| 6 | 조건유형 | V/06 | 필수 | 필수 |
| 7 | 계정결정 | VKOA | 필수 | 필수 |
| 8 | 복사제어 | VTLA, VTFL, VTFA | 필수 | 필수 |
| 9 | 여신관리 | OVA8, OB01 | 조건부 | 권장 |
| 10 | 배송점 | OVXD, OVXC | 조건부 | 필요시 |

## ECC vs S/4HANA 주요 차이점

| 영역 | ECC | S/4HANA |
|------|-----|---------|
| 가격절차 | V/08 | V/08 (동일), 문서 조건은 PRCD_ELEMENTS에 저장 |
| 계정결정 | VKOA | VKOA (동일) |
| 여신관리 | FD32 | UKM_BP (SAP Credit Management) |
| Revenue Recognition | SD Revenue Recognition (VF44) | RAR (Revenue Accounting and Reporting) |
| 리베이트 | VBO1 등 | Condition Contract Management |
| 출력 | NACE | SAP S/4HANA Output Management (NACE도 사용 가능) |

## 검증 체크리스트

```
[ ] 판매조직 정의 (OVX5)
[ ] 유통채널 정의 (OVXI)
[ ] 제품군(Division) 정의 (OVXB)
[ ] 판매조직 할당 (OVX3, OVXG, OVX6) ← 필수!
[ ] 문서유형 정의 (VOV8) — OR(판매오더)
[ ] 번호범위 정의 (VN01)
[ ] 항목카테고리 정의 (VOV7)
[ ] 가격절차 정의 (V/08)
[ ] 조건유형 정의 (V/06) — PR00, K004, MWST 등
[ ] 조건테이블 정의 (V/03, V/04)
[ ] 계정결정 매핑 (VKOA) ← 매우 중요
[ ] 복사제어 (VTLA, VTFL, VTFA)
[ ] 테스트 판매오더 생성 (VA01) 및 전기 검증
```

## 주의사항

### 1. 판매조직 미할당 → 판매오더 생성 불가
**문제**: OVX5에서 판매조직 정의 후 OVX3에서 회사코드 할당 누락
```
결과: VA01에서 판매조직 선택 불가 → 오더 생성 실패
```
**해결**: OVX3(회사코드), OVXG(판매영역), OVX6(플랜트) 할당 필수

### 2. 계정결정 불완전 → GL 전기 실패
**문제**: VKOA에서 매출계정(ERL)은 설정했으나 할인계정(ERS) 미설정
```
결과: 할인조건 있는 송장 → 회계 전표 미생성
```
**해결**: VKOA → 절차에 쓰인 모든 Account Key(ERL, ERS, ERF 등) 입력. 세금 키(MWS)는 OB40

### 3. 복사제어 누락 → 오더→납품 미연동
**문제**: VTLA(SO→Delivery)에서 항목복사 규칙 미설정
```
결과: VL01N 또는 VL10A에서 해당 품목의 납품을 생성할 수 없음
```
**해결**: VTLA → 항목카테고리별 복사 규칙 정의

### 4. 여신관리 미작동 → 신용불량 고객도 오더 허용
**문제**: OVA8에서 Credit Check 비활성화
```
결과: 채무초과 고객도 판매오더 생성 가능 → 외상 위험
```
**해결**: OVAK에서 오더 유형에 자동 검사 지정, OVA8에서 검사 설정, 고객 한도는 FD32(ECC) / UKM_BP(S/4)

## 참고 자료

- **SAP 공식**: IMG Overview - Sales and Distribution (SAP Help Portal)
- **트레이닝**: SD 통합 워크숍, VA01 가격 분석(Conditions 탭 → Analysis)
- **베스트프랙티스**: 판매영역별 독립적 조건관리 + 계정결정 일원화
