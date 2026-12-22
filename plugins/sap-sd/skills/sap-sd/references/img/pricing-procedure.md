# 가격결정절차(Pricing Procedure) IMG 구성 가이드

## SPRO 경로
`SPRO → Sales and Distribution → Basic Functions → Pricing → Pricing Control → Define And Assign Pricing Procedures`

Primary T-codes: **V/08** (절차 정의), **V/06** (조건유형), **V/07** (Access Sequence), **OVKK** (절차 할당)

## 필수 선행 구성
- [ ] 조건테이블 (V/03, V/04, V/05)
- [ ] Access Sequence 정의 (V/07)
- [ ] 조건유형 정의 (V/06)

## 핵심 개념: 가격결정 4계층

```
Pricing Procedure (전체 가격 결정 로직)
    ↓
Condition Type (개별 조건, 예: 기본가격, 할인)
    ↓
Access Sequence (조건검색 순서)
    ↓
Condition Table (키 조합) → Condition Record (실제 가격, VK11)
```

## 구성 단계

### 1단계: 조건유형(Condition Type) 정의 (V/06)

T-code: **V/06** (Maintain Condition Types)

주요 제어 항목:

| 항목 | 내용 |
|------|------|
| Access Sequence | 조건 레코드를 찾을 순서 |
| Condition Class | A 할인·할증, B 가격, D 세금 |
| Calculation Type | A 퍼센트, B 고정 금액, C 수량(단가 × 수량) 등 |
| Condition Category | 세금, 운임 등 특수 용도 구분 |
| Plus/Minus | 양수만, 음수만, 둘 다 |
| Manual Entries | 수동 입력과 자동 조건의 우선순위 |
| Header / Item Condition | 헤더·품목 조건 여부 |
| Scale Basis | 구간 가격의 기준 (수량, 금액 등) |

#### 표준 조건유형 예시

| Condition Type | 명칭 | Condition Class | 용도 |
|---|---|---|---|
| **PR00** | Price | B | 기본가격 (단가 × 수량) |
| **K004** | Material | A | 자재 할인 |
| **K005** | Customer/Material | A | 고객·자재 할인 |
| **K006** | Price Group/Material | A | 가격그룹·자재 할인 |
| **K007** | Customer Discount | A | 고객 할인 (%) |
| **KF00** | Freight | A | 운송비 |
| **MWST** | Output Tax | D | 부가세 |

ECC의 리베이트는 BO01~BO03 같은 리베이트 조건유형을 쓰고, S/4HANA는 Condition Contract Management로 처리합니다.

### 2단계: Access Sequence 정의 (V/07)

T-code: **V/07** (Maintain Access Sequences)

Access Sequence는 조건을 검색하는 **순서와 우선순위**를 정의합니다. 표준 PR00은 Access Sequence **PR02**를 씁니다.

```
예시: PR02
├─ 접근 1: Customer + Material
├─ 접근 2: Price List Type + Currency + Material
└─ 접근 3: Material
```

**검색 로직:**

```
오더 입력: Customer C00001 / Material MAT-001 / 100 EA

├─ 접근 1: Customer + Material 레코드 있음 → 99 EUR/EA
│  └─ Exclusive 표시가 있으면 이후 접근은 건너뜀
└─ 적용 가격: 99 EUR/EA ✓

접근 1에 레코드가 없으면
└─ 접근 2 → 접근 3 순서로 계속 검색
```

### 3단계: 조건테이블 정의 (V/03, V/04, V/05)

T-code: **V/03** (생성), **V/04** (변경), **V/05** (조회)

조건테이블은 가격 레코드의 **키 조합**을 정의합니다. 가격 자체는 VK11에서 입력합니다. 직접 만드는 테이블은 501~999 번호를 사용합니다. 유효기간은 키 필드가 아니라 레코드마다 따로 저장됩니다.

#### 예시 1: Customer + Material

```
키: Sales Org + Dist. Channel + Customer + Material

예시 레코드 (VK11):
┌─────────────┬──────────┬────────┐
│ Customer    │ Material │ Price  │
├─────────────┼──────────┼────────┤
│ C00001      │ MAT-001  │ 99.00  │
│ C00001      │ MAT-002  │ 89.50  │
│ C00002      │ MAT-001  │ 101.00 │
└─────────────┴──────────┴────────┘
```

#### 예시 2: Customer + Material + Plant (사용자정의)

```
테이블: 501 (사용자정의 예시)

┌────────┬────────┬────────┬──────────┬────────┐
│ Cust.  │ Mat.   │ Plant  │ Val.From │ Price  │
├────────┼────────┼────────┼──────────┼────────┤
│ C00001 │ MAT-001│ 1000   │ 2025-01  │ 99.00  │
│ C00001 │ MAT-001│ 2000   │ 2025-01  │ 98.50  │
└────────┴────────┴────────┴──────────┴────────┘
```

#### 예시 3: Customer + Material Group (사용자정의)

```
테이블: 502 (사용자정의 예시)
├─ Key 1: Customer
└─ Key 2: Material Group

수량 구간별 가격은 키가 아니라 VK11 레코드의 Scales에 입력
```

### 4단계: Pricing Procedure 정의 (V/08)

T-code: **V/08** (Maintain Pricing Procedures)

표준 절차 **RVAA01**을 복사해 회사 절차를 만드는 것이 일반적입니다.

```
예시: 회사 절차 (단계 번호는 예시)
┌──────┬───────┬──────┬─────┬─────┬────────┐
│ Step │ CTyp  │ From │ Man │ Req │ ActKey │
├──────┼───────┼──────┼─────┼─────┼────────┤
│ 10   │ PR00  │      │     │ ✓   │ ERL    │ ← 기본가격
│ 20   │ K007  │ 10   │     │     │ ERS    │ ← 고객 할인 %
│ 30   │ K005  │      │     │     │ ERS    │ ← 고객·자재 할인
│ 40   │ KF00  │      │     │     │ ERF    │ ← 운송비
│ 50   │       │      │     │     │        │ ← 소계 (순액)
│ 60   │ MWST  │ 50   │     │ ✓   │ MWS    │ ← 세금
└──────┴───────┴──────┴─────┴─────┴────────┘
```

#### V/08 열 설명

| 열 | 의미 |
|----|------|
| Step / Counter | 처리 순서 |
| Condition Type | 조건유형 (비우면 소계 줄) |
| From / To | 퍼센트 계산의 기준 단계 또는 합계 범위 |
| Manual | 수동 입력으로만 적용 |
| Required | 필수 조건 (없으면 가격 에러) |
| Statistical | 통계용 (순액에 반영하지 않음) |
| Print | 출력 제어 |
| Subtotal | 소계를 저장할 필드 |
| Requirement | 조건을 적용할지 정하는 루틴 (VOFM) |
| Alt. Calculation Type | 대체 계산 공식 |
| Alt. Condition Base Value | 대체 계산 기준 공식 |
| Account Key | VKOA로 넘길 계정 키 |
| Accruals | 충당용 계정 키 |

**계산 예시 (100 EA)**

```
PR00: 99.00 EUR × 100 EA          =  9,900.00
K007: 9,900.00 × -5 %             =   -495.00
K005: -2.00 EUR × 100 EA          =   -200.00
KF00: 운송비                       =    +50.00
순액                               =  9,255.00
MWST: 9,255.00 × 19 %             = +1,758.45
총액                               = 11,013.45 EUR
```

### 5단계: Pricing Procedure 결정 (OVKK)

T-code: **OVKK** (Define Pricing Procedure Determination)

```
결정 키:
├─ Sales Organization
├─ Distribution Channel
├─ Division
├─ Document Pricing Procedure (판매문서 유형에서)
└─ Customer Pricing Procedure (고객 마스터, KNVV-KALKS)
   → Pricing Procedure
```

#### OVKK 할당 예시

| Sales Org | DC | Div | Doc. PP | Cust. PP | Pricing Procedure |
|---|---|---|---|---|---|
| 1000 | 10 | 00 | A | 1 | RVAA01 |
| 1000 | 20 | 00 | A | 1 | ZB2B01 (회사 절차 예시) |

## 가격결정 실행 흐름 (VA01 - Create Sales Order)

```
1. 헤더 입력:
   └─ 주문유형, Sales Org, Dist. Channel, Division, Customer

2. 절차 자동 결정:
   └─ OVKK: 판매영역 + 문서 절차 + 고객 절차 → Pricing Procedure

3. 항목 입력:
   └─ Material MAT-001, Qty 100 EA

4. 조건유형별 자동 조회:
   ├─ 절차의 단계 순서대로 조건유형 처리
   ├─ Requirement 루틴 확인
   └─ Access Sequence 순서로 유효한 조건 레코드 검색

5. 가격 계산:
   └─ 위 계산 예시와 같이 단계별 금액, 순액, 세금 계산
```

## 구성 검증

### 검증 1: V/06에서 조건유형 확인
```
T-code: V/06
├─ PR00: Class B, Access Sequence PR02 ✓
├─ K007: Class A, Calculation Type A ✓
└─ MWST: Class D ✓
```

### 검증 2: V/07에서 Access Sequence 확인
```
T-code: V/07 → PR02
└─ 구체적인 키(Customer + Material)가 먼저, 일반 키(Material)가 나중 ✓
```

### 검증 3: V/08에서 Pricing Procedure 확인
```
T-code: V/08 → 절차 선택 → Control Data
├─ PR00, MWST: Required ✓
├─ 퍼센트 조건의 From 단계 ✓
└─ Account Key: ERL, ERS, ERF, MWS ✓
```

### 검증 4: OVKK에서 할당 확인
```
T-code: OVKK
└─ 사용하는 판매영역 + 문서 절차 + 고객 절차 조합이 모두 존재 ✓
```

### 검증 5: 실제 판매오더로 테스트 (VA01)
```
T-code: VA01
├─ Sales Org 1000 / DC 10 / Div 00 / Customer C00001
├─ Material MAT-001, Qty 100 EA
└─ Conditions 탭
   ├─ 순액: 9,255.00 EUR ✓
   ├─ 세금: 1,758.45 EUR ✓
   └─ Analysis: 조건유형별 검색 결과 확인 ✓
```

## 주의사항

### 1. 가격 조건 중복 → 앞 가격 비활성
**문제**: 절차 안에 기본가격 성격(Class B) 조건유형을 두 개 넣음
```
결과: 뒤에 결정된 가격이 앞의 가격을 비활성화 → 의도와 다른 가격
```
**해결**: V/08에서 가격 조건유형과 Requirement 루틴 점검

### 2. Access Sequence 순서 오류 → 잘못된 가격 조회
**문제**: V/07에서 Material을 먼저, Customer + Material을 나중에 설정 (역순)
```
결과: 고객전용가 무시, 자재 기본가 우선 조회
```
**해결**: V/07 → 구체적 조건(Customer + Material) → 일반 조건(Material) 순서 유지

### 3. 조건 레코드 누락 → 가격 미조회
**문제**: Customer + Material 조합의 조건 레코드가 없음
```
결과: VA01에서 고객별 가격 미조회 → 다음 접근의 가격 사용, 모두 없으면 가격 에러
```
**해결**: 조건 레코드를 VK11로 입력, 기존 값은 VK13으로 조회

### 4. OVKK 할당 미설정 → 절차 미결정
**문제**: 판매영역 + 문서 절차 + 고객 절차 조합이 OVKK에 없음
```
결과: VA01에서 절차 결정 불가 → 가격결정이 되지 않음
```
**해결**: OVKK에 조합 추가, 고객 마스터의 Customer Pricing Procedure 확인

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 조건 기법 (V/06, V/07, V/08) | 사용 | 동일 |
| 조건 레코드 입력 | VK11 / VK12 | VK11 / VK12, Fiori 앱 |
| 문서 조건 저장 | KONV | PRCD_ELEMENTS |
| 리베이트 | VBO1 등 | Condition Contract Management |

## 참고 자료

- **SAP 공식**: IMG → Sales and Distribution → Basic Functions → Pricing → Pricing Control
- **T-codes**: V/06(유형), V/07(Seq), V/08(절차), OVKK(할당)
- **심화**: VK13(가격조회), VA01 가격 분석(절차 결과 확인)
