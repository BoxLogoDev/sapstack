# 복사제어(Copy Control) IMG 구성 가이드

## SPRO 경로
복사제어 활동은 SPRO에서 세 곳에 나뉘어 있습니다. 활동 이름으로 검색합니다.

- 판매문서: `Maintain Copy Control for Sales Documents` (VTAA 등)
- 납품: `Specify Copy Control for Deliveries` (VTLA)
- 빌링: `Maintain Copying Control For Billing Documents` (VTFL, VTFA, VTFF)

Primary T-codes: **VTLA** (SO→Delivery), **VTFL** (Delivery→Billing), **VTFA** (Order→Billing)

## 필수 선행 구성
- [ ] 문서유형 정의 (VOV8, OVLK, VOFA) — OR(판매오더, 독일어 화면은 TA), LF(납품), F2(송장)
- [ ] 항목카테고리 정의 (VOV7, VOV4) — TAN(표준 자재), TAD(용역) 등
- [ ] 계정결정 (VKOA)

## 핵심 개념: Copy Control이란

```
판매 프로세스:
1. 판매오더 (Sales Order, VA01)
   ↓ [VTLA 적용]
2. 납품 (Delivery, VL01N)
   ↓ [VTFL 적용]
3. 송장 (Billing, VF01)

각 단계 전환 시:
- 어떤 문서유형·항목카테고리끼리 복사할 수 있는지?
- 어떤 조건(Copying Requirement)을 만족해야 하는지?
- 어떤 루틴(Data Transfer)으로 데이터를 넘기는지?
- 수량과 가격을 어떻게 결정하는지?
```

복사제어는 필드마다 복사 여부를 고르는 화면이 아닙니다. 필드 단위 동작은 VOFM의 데이터 전송 루틴이 정합니다.

## 구성 단계

### 1단계: VTLA 설정 — 판매오더 → 납품

T-code: **VTLA** (Copying Control: Sales Document to Delivery Document)

```
Target: LF (Delivery) / Source: OR (Sales Order)
├─ Header: 오더 요건, 합치기 요건, 헤더 데이터 전송 루틴
└─ Item: TAN
   ├─ 품목 요건 / 납품일정 요건 (Requirements)
   ├─ 품목 데이터 전송 루틴 (Data transfer)
   ├─ Update document flow (문서 흐름 갱신)
   └─ Pos./neg. quantity (미결 수량을 줄이는지 여부: +)
```

- 납품 항목카테고리는 판매오더의 항목카테고리를 그대로 씁니다.
- 납품 가격은 복사 대상이 아닙니다. 가격은 빌링에서 결정합니다.

#### 부분 납품은 어디서 정하나

VTLA가 아니라 고객 마스터(KNVV-KZTLF), 고객-자재 정보, 판매오더 품목(VBAP-KZTLF)의 Partial Delivery 값으로 정합니다. 미납 수량이 남아 있으면 같은 오더로 납품을 다시 만들 수 있습니다.

### 2단계: VTFL 설정 — 납품 → 송장

T-code: **VTFL** (Copying Control: Delivery Document to Billing Document)

```
Target: F2 (Invoice) / Source: LF (Delivery)
├─ Header: 복사 요건, 참조번호/지정(Assignment) 번호 결정
└─ Item: TAN
   ├─ Copying requirements
   ├─ Data VBRK/VBRP (데이터 전송·송장 분할 루틴)
   ├─ Billing quantity (청구 수량)
   ├─ Pos./neg. quantity
   ├─ Pricing type (가격 결정 방식)
   └─ Price source (가격을 가져올 문서)
```

**Billing quantity (주요 값)**

| 값 | 의미 |
|----|------|
| A | 오더 수량 - 이미 청구한 수량 |
| B | 납품 수량 - 이미 청구한 수량 |
| C | 오더 수량 |
| D | 납품 수량 |

**Pricing type (주요 값)**

| 값 | 의미 |
|----|------|
| A | 가격 요소를 복사하고 구간(Scale)만 다시 결정 |
| B | 가격을 새로 결정 |
| C | 수동 요소는 복사하고 나머지는 다시 결정 |
| D | 가격 요소를 바꾸지 않고 복사 |
| G | 가격 요소는 그대로 복사하고 세금만 다시 결정 |

#### 예시: 부분 납품 → 부분 송장

```
1. SO 수량: 1000 EA
2. 납품 1차: 300 EA 출고
3. 납품 2차: 700 EA 출고

VTFL 적용 (Billing quantity = B):
├─ 납품 1차 → 송장 1 (300 EA)
└─ 납품 2차 → 송장 2 (700 EA)
```

납품 기준 청구는 납품마다 송장을 만들므로 별도의 부분 송장 허용 설정이 필요 없습니다. 마일스톤 청구는 이것과 다르며 Billing Plan(OVBI)으로 처리합니다.

### 3단계: VTFA 설정 — 판매오더 → 송장 (직접)

T-code: **VTFA** (Copying Control: Sales Document to Billing Document)

납품 없이 판매오더에서 바로 청구하는 경로입니다 (용역 등).

```
Target: F2 (Invoice) / Source: OR (Sales Order)
└─ Item: TAD (용역)
   ├─ Billing quantity: A (오더 수량 - 청구 수량)
   └─ Pricing type: 회사 기준에 맞게 지정
```

오더 기준인지 납품 기준인지는 항목카테고리(VOV7)의 Billing Relevance로 정합니다. TAN은 납품 기준, TAD는 오더 기준이 표준입니다.

### 4단계: 항목카테고리 결정

SPRO 활동 `Assign Item Categories`에서 지정합니다. 항목카테고리는 복사제어가 어느 규칙을 따를지 정하는 기준입니다.

```
결정 키:
├─ 판매문서 유형 (예: OR)
├─ 항목카테고리 그룹 (자재 마스터 Sales 2 뷰, MVKE-MTPOS)
├─ 항목 용도 (Item Usage)
└─ 상위 품목의 항목카테고리
   → 기본 항목카테고리 + 수동으로 바꿀 수 있는 항목카테고리

예시:
├─ OR + NORM (표준 자재)        → TAN
└─ OR + DIEN (용역·비재고 자재) → TAD
```

판매조직, 유통채널, 제품군은 이 결정의 키가 아닙니다. **VOV4**는 납품일정 카테고리(Schedule Line Category) 할당이며, 항목카테고리 + MRP 유형으로 결정합니다.

## 복사제어 흐름 예시

### 완전 프로세스: SO → Delivery → Billing

문서 번호, 계정, 금액은 예시입니다.

```
Step 1: 판매오더 생성 (VA01)
├─ Material: MAT-001 (항목카테고리 그룹: NORM)
├─ Item Category: TAN (자동 결정)
├─ Qty: 100 EA, Net Value: 100 EUR
└─ [Save]

Step 2: 납품 생성 (VL01N 또는 VL10A)
├─ SO 참조
├─ VTLA 적용: OR/TAN → LF
└─ Qty: 100 EA (확정된 납품일정 수량)

Step 3: 출고 (VL02N → Post Goods Issue)
├─ Movement Type: 601
└─ 자동전기: 차변 매출원가(GBB, 수정자 VAX 또는 VAY) / 대변 재고(BSX)

Step 4: 송장 생성 (VF01)
├─ 납품 참조
├─ VTFL 적용: LF/TAN → F2
├─ 청구 수량: 100 EA
├─ Total: 119 EUR (세금 19 % 포함)
└─ 자동 FI 전기: 차변 고객 119 / 대변 매출 100, 매출세 19

Step 5: 입금 처리 (F-28)
└─ 고객 미결 항목 119 EUR 정산
```

## 구성 검증

### 검증 1: VTLA 확인
```
T-code: VTLA
├─ Target LF / Source OR 조합이 존재 ✓
└─ Item TAN: 요건, 데이터 전송 루틴, 문서 흐름 갱신 ✓
```

### 검증 2: VTFL 확인
```
T-code: VTFL
├─ Target F2 / Source LF 조합이 존재 ✓
└─ Item TAN: Billing quantity, Pricing type ✓
```

### 검증 3: 항목카테고리 결정 확인
```
SPRO: Assign Item Categories
├─ OR + NORM → TAN ✓
└─ OR + DIEN → TAD ✓
```

### 검증 4: 엔드-투-엔드 테스트

```
1. VA01: 판매오더 생성 → 항목카테고리 확인
2. VL01N: 납품 생성 → 수량 확인
3. VL02N: 출고 전기 (Movement Type 601)
4. VF01: 송장 생성 → 청구 수량과 가격 확인
5. FB03: FI 문서 확인 → 차변/대변 합계 일치
6. VA03: Document Flow에서 오더 → 납품 → 송장 연결 확인
```

## 주의사항

### 1. Item Category 미결정 → 품목 입력 불가
**문제**: 판매문서 유형 + 항목카테고리 그룹 조합이 할당되지 않음
```
결과: VA01에서 항목카테고리를 결정하지 못해 품목 에러
```
**해결**: `Assign Item Categories`에서 조합 추가, 자재 마스터의 항목카테고리 그룹 확인

### 2. 부분 납품이 안 됨
**문제**: 고객 마스터 또는 오더 품목의 Partial Delivery 값이 전량 납품으로 설정
```
결과: 일부 수량만 있으면 납품이 생성되지 않음
```
**해결**: KNVV-KZTLF, VBAP-KZTLF 값 확인 (VTLA 설정이 아님)

### 3. 청구 수량 설정 오류 → 이중 청구 위험
**문제**: VTFL의 Billing quantity가 이미 청구한 수량을 빼지 않는 값으로 설정
```
결과: 같은 납품 수량이 다시 청구될 수 있음
```
**해결**: 표준 F2 / LF / TAN 항목과 비교해 Billing quantity와 Pos./neg. quantity 확인

### 4. 송장 가격이 오더와 다름
**문제**: VTFL의 Pricing type이 새로 결정(B)으로 설정되어 있거나, 반대로 최신 가격이 필요한데 그대로 복사(D, G)로 설정
```
결과: 오더 가격과 송장 가격 차이
```
**해결**: 업무 규칙에 맞는 Pricing type 지정, VF02의 Conditions에서 결과 확인

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 복사제어 설정 | VTLA, VTFL, VTFA | 동일 |
| 항목카테고리 결정 | Assign Item Categories | 동일 |
| 문서 상태 저장 | VBUK, VBUP | 헤더·품목 테이블(VBAK, VBAP, LIKP, LIPS 등) |

사용자 정의 복사 루틴(VOFM)이 VBUK, VBUP를 읽으면 S/4 전환 때 수정해야 합니다.

## 참고 자료

- **SAP 공식**: IMG → Sales and Distribution, Logistics Execution → Copy Control 활동
- **T-codes**: VTLA(SO→DLV), VTFL(DLV→Bill), VTFA(SO→Bill), VOV7(항목카테고리), VOV4(납품일정 카테고리)
- **Incompletion Log**: OVA2 → 필수 필드 체크
