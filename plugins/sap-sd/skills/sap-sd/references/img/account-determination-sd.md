# SD 계정결정(Account Determination) IMG 구성 가이드

## SPRO 경로
`SPRO → Sales and Distribution → Basic Functions → Account Assignment/Costing → Revenue Account Determination → Assign G/L Accounts`

Primary T-code: **VKOA** (Assign G/L Accounts)

## 필수 선행 구성
- [ ] Chart of Accounts (회계부) → FI-GL 계정 생성
- [ ] 판매조직/유통채널 정의 (OVX5, OVXI, OVXB)
- [ ] 가격결정절차의 Account Key 지정 (V/08)
- [ ] 고객·자재의 계정지정 그룹 (KNVV-KTGRD, MVKE-KTGRM)

## 핵심 개념: SD 계정결정

```
빌링 문서 품목의 가격 조건
    ↓
Account Key (가격결정절차 V/08에서 지정)
    ├─ ERL: 매출(Revenue)
    ├─ ERS: 매출공제(Sales Deduction)
    ├─ ERF: 운송비 수익(Freight Revenue)
    └─ MWS: 매출세 → VKOA가 아니라 세금 계정 설정(OB40)에서 결정
    ↓
VKOA (계정과목표 + 판매조직 + 계정지정 그룹 + Account Key)
    ↓
GL Account (일반계정과목)
```

## 구성 단계

### 1단계: Account Key 이해

**주요 표준 Account Keys (GL 계정 번호는 예시):**

| Account Key | 명칭 | 용도 | GL Account 예 |
|---|---|---|---|
| **ERL** | Revenue | 판매수익 | 400000 (Sales Revenue) |
| **ERS** | Sales Deduction | 할인/공제 | 401000 (Sales Deductions) |
| **ERF** | Freight Revenue | 운송비 수익 | 404000 (Freight Revenue) |
| **ERB** | Rebate Sales Deduction | 리베이트 공제 | 402000 (Rebates) |
| **ERU** | Rebate Accruals | 리베이트 충당 | 충당부채 계정 |
| **MWS** | Output Tax | 매출세 (부채) | 172000, OB40에서 지정 |

### 2단계: VKOA 계정 할당

T-code: **VKOA** (Assign G/L Accounts)

VKOA는 조건 기법을 쓰며, 키 조합이 구체적인 테이블부터 일반적인 테이블 순서로 검색합니다.

```
키 필드:
├─ Application: V (Sales)
├─ Condition Type: KOFI (KOFK는 CO 계정지정이 있을 때)
├─ Chart of Accounts
├─ Sales Organization
├─ 고객 계정지정 그룹 (선택한 테이블에 따라)
├─ 자재 계정지정 그룹 (선택한 테이블에 따라)
└─ Account Key
   → GL Account + (충당 조건이면) Provision Account
```

회사코드는 VKOA의 키가 아닙니다. 판매조직에 할당된 회사코드의 계정과목표로 찾습니다. 고객 채권 계정은 고객 마스터의 통제계정에서 옵니다.

#### VKOA 예시

| Chart of Accts | Sales Org | Account Key | GL Account | 전기 방향 (송장) |
|---|---|---|---|---|
| INT | 1000 | ERL | 400000 | 대변 |
| INT | 1000 | ERS | 401000 | 차변 |
| INT | 1000 | ERF | 404000 | 대변 |

### 3단계: 조건유형(Condition Type)과 Account Key 연결

조건유형별 Account Key는 V/08의 절차 단계에서 지정합니다.

```
조건유형: PR00(기본가격)
└─ Account Key: ERL → VKOA → 400000 (Sales Revenue) ✓

조건유형: K007(고객할인)
└─ Account Key: ERS → VKOA → 401000 (Sales Deductions) ✓

조건유형: MWST(부가세)
└─ Account Key: MWS → 세금코드 계정 설정(OB40) → 172000 (Tax Payable) ✓
```

### 4단계: 판매오더 → 빌링 자동전기

**판매오더 (VA01):** 회계 전표는 생기지 않습니다.

```
Line Item:
├─ Material: MAT-001, Qty: 1 EA
├─ PR00: 100.00 EUR
├─ K007: -5.00 EUR
├─ 순액: 95.00 EUR
├─ MWST 19 %: 18.05 EUR
└─ 총액: 113.05 EUR
```

**Billing (VF01):**

```
자동 FI 전기:
├─ DR 고객 (통제계정 112100)     113.05
├─ DR 401000 (ERS, 할인)           5.00
├─ CR 400000 (ERL, 매출)         100.00
└─ CR 172000 (MWS, 매출세)        18.05
   → 차변 118.05 = 대변 118.05 ✓
```

### 5단계: 판매오더 대금 회수 (AR → Cash)

```
입금 (FI 영역, F-28):
├─ DR 110000 (Bank)              113.05
└─ CR 고객 (통제계정 112100)     113.05
   → 미결 항목 정산완료
```

## 특수 계정결정: 환불/반품 (Returns)

### 반품 (Movement Type 651, 653)

```
반품 입고 (반품 납품, VL02N):
├─ 651: 반품 재고(비평가)로 입고 → 회계 전기 없음
└─ 653: 자유사용재고로 입고 → DR 재고(BSX) / CR 매출원가(GBB)

반품 빌링 (VF01, 위 예시 1 EA 전량):
├─ DR 400000 (ERL)               100.00
├─ DR 172000 (MWS)                18.05
├─ CR 401000 (ERS)                 5.00
└─ CR 고객 (통제계정 112100)     113.05
   → 차변 118.05 = 대변 118.05 ✓
```

## 구성 검증

### 검증 1: VKOA에서 할당 확인
```
T-code: VKOA → 테이블 선택
├─ V / KOFI / INT / 1000 / ERL → 400000 ✓
├─ V / KOFI / INT / 1000 / ERS → 401000 ✓
└─ V / KOFI / INT / 1000 / ERF → 404000 ✓
```

### 검증 2: 조건유형 → Account Key 매핑 (V/08)
```
T-code: V/08 → 가격결정절차 선택 → Control Data (Account Key 열)
├─ PR00 → ERL ✓
├─ K007 → ERS ✓
└─ MWST → MWS ✓
```

### 검증 3: 빌링 자동전기 검증
```
VA01 → VL01N → VL02N(출고) → VF01
VF03 → Accounting 버튼으로 FI 문서 확인
└─ 4단계 예시와 같이 차변/대변 합계 일치 ✓
```

### 검증 4: 계정결정 분석
```
VF02 또는 VF03 → Environment → Account Determination Analysis → Revenue Accounts
└─ 어떤 테이블에서 계정을 찾았는지, 어느 키가 비었는지 확인
```

## 다중 판매조직 설정 (Multi-Org)

### 같은 회사코드, 다른 판매조직

```
회사코드: 1000 (계정과목표 INT)
├─ 판매조직 1000 (국내)
│  └─ VKOA: ERL → 400000 (Domestic Sales)
│
└─ 판매조직 2000 (수출)
   └─ VKOA:
      ├─ ERL → 400100 (Export Sales) ← 다른 계정
      └─ ERF → 404100 (Export Freight)
```

세금 계정은 판매조직이 아니라 세금코드별로 나뉩니다.

## 주의사항

### 1. VKOA 할당 불완전 → 회계 전기 실패
**문제**: VKOA에서 ERL은 설정했으나 ERS 또는 ERF 누락
```
결과: 빌링 문서는 저장되지만 회계 전표가 생성되지 않음 (VFX3에 표시)
```
**해결**: 절차에 쓰인 모든 Account Key를 VKOA에 등록, 세금 키(MWS)는 OB40 확인 후 VF02에서 회계로 다시 전송

### 2. GL Account 오류 → 잘못된 계정 전기
**문제**: ERL의 GL 계정을 비용 계정으로 잘못 설정
```
결과: 매출이 수익 계정이 아닌 비용 계정으로 전기
```
**해결**: VKOA 재확인 + FB03로 전기 검증

### 3. 판매조직별 계정 미분리 → 보고 정확도 감소
**문제**: 판매조직 1000과 2000 모두 Account Key ERL → 400000(동일)
```
결과: GL 계정만으로는 국내/수출 매출을 구분할 수 없음
```
**해결**: VKOA → 판매조직 또는 고객 계정지정 그룹별로 다른 GL 계정 할당

### 4. 외화 판매의 환차 손익
**문제**: 외화 송장의 환차 손익 계정을 VKOA에서 찾으려 함
```
결과: 환차 손익 처리 불명확
```
**해결**: 환차 손익은 입금 정산과 외화 평가 때 FI에서 전기. 계정은 VKOA가 아니라 OBA1에서 지정

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| VKOA 구조 | 조건 기법 | 동일 |
| Account Key | ERL, ERS, ERF 등 | 동일 |
| 자동전기 시점 | 빌링 | 동일 |
| Revenue Recognition | SD Revenue Recognition (VF44) | SAP Revenue Accounting and Reporting (RAR) |
| 회계 저장 | BKPF/BSEG, CO 별도 | ACDOCA (Universal Journal) |

## 참고 자료

- **SAP 공식**: IMG → Sales and Distribution → Basic Functions → Account Assignment/Costing
- **T-codes**: VKOA(계정), V/08(절차의 Account Key), VF01(Billing), FB03(검증)
- **심화**: RAR (Revenue Accounting and Reporting)
