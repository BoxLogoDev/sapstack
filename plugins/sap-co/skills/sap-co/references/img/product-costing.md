# 제품원가(Product Costing) IMG 구성 가이드

## SPRO 경로
```
SPRO → Controlling → Product Cost Controlling
    → Product Cost Planning
```

## 필수 선행 구성

- [ ] OKKP: 관리회계영역 정의
- [ ] KS01: 원가센터 정의
- [ ] KA01·KA06/FS00: 원가요소 정의
- [ ] MM02: 자재 마스터 정의 (자재번호, 평가클래스)

## 원가추정 변형 (T-code: OKKN)

**SPRO 활동**: `Define Costing Variants` (Product Cost Planning → Material Cost Estimate with Quantity Structure)

### 구성 단계

```
T-code: OKKN 실행

Costing Variant: PPC1 (SAP 표준 제공, 필요 시 복사해 사용)
Description: 표준 원가 추정
Costing Type: 01 (표준원가)
Valuation Variant: 001 (예시)
```

**주요 필드**:

| 필드 | 설명 | 값 | 용도 |
|------|------|-----|------|
| Costing Variant | 변형명 | PPC1 등 | 고유 |
| Description | 설명 | 표준 원가 추정 | 관리 |
| Costing Type | 원가계산 유형 | 표준원가 등 | 결과를 어느 가격으로 갱신할지 결정 |
| Valuation Variant | 평가 변형 | 구성별 | 자재가격·활동가격·간접비 산정표(costing sheet) 선택 순서 |
| Date Control | 일자 관리 | 구성별 | 원가계산·수량구조·평가 기준일 |
| Quantity Structure Control | 수량구조 관리 | 구성별 | BOM·공정경로 선택 방식 |
| Transfer Control | 전송 관리 | 선택 | 기존 원가추정 재사용 규칙 |

손품율은 자재 마스터·BOM·공정경로에서, 간접비율은 costing sheet에서 관리한다.

**변형을 나누는 기준**:

```
표준 원가:
  표준원가용 변형 (예: PPC1)
    └─ Mark/Release로 표준가 갱신

그 밖의 계획 원가:
  수정 표준원가, 현행 원가, 재고평가용 변형 등
    └─ 평가 변형과 일자 관리를 다르게 지정

실제 원가:
  원가추정 변형으로 계산하지 않음
    └─ 자재원장의 실제원가 계산(CKMLCP)에서 월별로 산출
```

---

## 원가구성요소 구조 (T-code: OKTZ)

**SPRO 활동**: `Define Cost Component Structure` (Product Cost Planning → Basic Settings for Material Costing)

**목적**: 원가를 어떻게 세분화할 것인가

### 구성 단계

```
T-code: OKTZ 실행

Cost Component Structure: 01
Description: 표준 구성요소
→ 회사코드·플랜트·원가추정 변형에 할당
```

**구성요소 정의**:

```
자재비 (Materials)
  ├─ 직재료비 (Raw Materials) — 원가요소 501000
  └─ 자재 간접비 (Material Overhead) — 2차 원가요소 (범주 41)

가공비 (Labor & Overhead)
  ├─ 노무 활동 (Labor) — 2차 원가요소 (범주 43)
  ├─ 기계 활동 (Machine) — 2차 원가요소 (범주 43)
  └─ 제조 간접비 (Manufacturing OH) — 2차 원가요소 (범주 41)

관리비 (Admin OH)
  └─ 관리 간접비 — 2차 원가요소 (범주 41), 보통 제조원가(COGM)에서 제외
```

번호는 예시다. 하위 자재의 원가는 원래 구성요소를 유지한 채 상위로 롤업된다.

**필드 설명**:

| 필드 | 설명 | 값 |
|------|------|-----|
| Cost Component | 구성요소 번호 | 10, 20 등 |
| Description | 설명 | 자재비, 인건비 등 |
| Cost Element (from–to) | 구성요소에 할당한 원가요소 구간 | 501000~501999 등 |
| Variable / Fixed | 변동비만 또는 고정·변동 모두 포함 | 구성별 |
| Cost of Goods Manufactured 등 | 원가 뷰 포함 여부 | 체크 |

---

## 제품원가 계산 플로우

### Step 1: 자재 원가 계산 (T-code: CK11N)

**메뉴**: CK11N을 바로 실행한다 (애플리케이션 트랜잭션)

```
T-code: CK11N 실행

Material: HW-COMP-001 (반도체 부품)
Plant: 1001
Costing Variant: PPC1
Costing Date: 01.01.2024

결과:
  구매가: 100,000 원
  운송비: 2,000 원
  관세: 1,000 원
  ========
  총 원가: 103,000 원
```

**자재 원가 결정 요소**:

| 요소 | 설명 | 값 | 포함 여부 |
|------|------|-----|---------|
| 표준가 | 구매처 기본가 | 100,000 | O |
| 운송료 | 입고 운송비 | 2,000 | O |
| 관세 | 수입세 | 1,000 | O (수입재료) |
| 보관료 | 창고 보관비 | 500 | △ (정책) |

### Step 2: 제품 원가 일괄 계산 (Costing Run, T-code: CK40N)

**메뉴**: CK40N을 바로 실행한다 (애플리케이션 트랜잭션)

```
T-code: CK40N 실행 (한 자재만 계산할 때는 CK11N)

Costing Run: RUN2024 / 01.01.2024
Costing Variant: PPC1
Selection: Plant 1001, PROD-001 (최종제품)
단계: Selection → Struct. Explosion → Costing → Analysis → Marking → Release
```

**계산 프로세스**:

```
1. BOM 전개 (Bill of Materials)
   PROD-001 구성:
   ├─ HW-COMP-001 (반도체) × 2개 @ 103,000 = 206,000
   ├─ HW-COMP-002 (커넥터) × 1개 @ 5,000 = 5,000
   ├─ PKG-001 (패키징) × 1개 @ 10,000 = 10,000
   └─ (소재료비) = 221,000

2. 공정경로 원가 계산 (Routing)
   PROD-001 공정:
   ├─ 조립공정 (1시간) @ 50,000/hr = 50,000
   ├─ 검사공정 (0.5시간) @ 30,000/hr = 15,000
   └─ (가공비) = 65,000

3. 간접비 배분
   제조간접비 배분율: 자재비의 30%
   = 221,000 × 30% = 66,300

4. 총 제품 원가
   자재비: 221,000
   가공비: 65,000
   간접비: 66,300
   =========
   총합: 352,300 원
```

**BOM 구조** (T-code: CS01):

```
최종 제품 PROD-001
  ├─ 부품 HW-COMP-001 (반도체)
  │   ├─ 기판 STD-BASE
  │   └─ 칩셋 CHIP-SET
  ├─ 부품 HW-COMP-002 (커넥터)
  └─ 패키징 PKG-001
```

**공정경로** (T-code: CA01):

```
PROD-001 공정경로:
  ├─ 공정 10: 조립 (Cost Center 1010)
  │   └─ 시간: 1.0, 비용: 50,000
  └─ 공정 20: 검사 (Cost Center 1020)
      └─ 시간: 0.5, 비용: 15,000
```

### Step 3: 표준원가 확정과 차이 분석 (T-code: CK24, KKS1/KKS2, CKM3N)

- **CK24**: 원가 추정을 Mark한 뒤 Release하여 표준가로 확정 (CK40N의 Marking/Release 단계와 같음)
- **KKS1 / KKS2**: 생산오더 차이 계산 (일괄 / 개별)
- **CKM3N**: 자재별 표준가와 실제가(주기 단가) 조회. 투입·산출 차이 범주는 KKS1/KKS2 결과에서 본다

**목적**: 표준 원가 vs 실제 원가 비교

```
T-code: CKM3N 실행

Material: PROD-001
Plant: 1001
Period: 202401

결과 (예시):
  표준 원가: 352,300 원
  실제 원가: 358,500 원
  차이: +6,200 원 (1.76% 초과)

오더 차이 범주 (KKS2에서 확인, 예시):
  ├─ 투입 가격 차이 (Input Price): +3,000
  ├─ 투입 수량 차이 (Input Quantity): +2,000
  ├─ 자원 사용 차이 (Resource-Usage): +1,200
  └─ 합계: +6,200
```

---

## 자재원장 (Material Ledger, T-code: CKM3N)

**용도**: 자재별 가격 변동 추적 (S/4HANA에서 자재원장은 필수, 실제원가 계산은 플랜트별 선택)

```
T-code: CKM3N 실행

Material: HW-COMP-001
Plant: 1001
Period: 202401

월별 주기 단가 (예시):
  1월: 103,000 원
  2월: 105,000 원 (가격 상승)
  3월: 104,500 원 (조정)
  
평가 조정:
  2월 말 재고: 1,000개, 표준가 103,000 → 주기 단가 105,000
  재고 몫 차이: 1,000개 × 2,000 = 2,000,000
  마감 전기(CKMLCP): 재고 계정 차변 / 가격차이 계정 대변 (계정은 OBYC 설정에 따름)
```

---

## S/4HANA 신 원가 계산

### 자재원장 활성화 (T-code: OMX1, 평가 영역별)

```
기존 (ECC):
  - CK11N: 자재 원가 독립 계산
  - CK40N: 제품 원가 독립 계산
  - CKM3N: 자재원장을 켠 경우에만 사용

신 (S/4):
  - 자재원장 필수
  - 재고 평가 데이터는 ACDOCA에 저장
  - 실제원가 계산은 선택: 플랜트별 'Activate Actual Costing' 후 월별 CKMLCP 실행
```

---

## 월별 원가 운영 절차

### 월초
```
1. 표준 원가 확인
   - 새 표준원가 추정 확인 (CK13N / CK40N)
   - BOM/Routing 검토
   
2. 표준원가 갱신 여부 결정
   - 갱신 시 CK40N → Mark → Release (주기는 회사 정책)
```

### 월말
```
1. 실제 거래 수집
   - 자재 입고 (MIGO)
   - 가공비 귀속 (CO 거래)
   
2. 원가 계산
   - 생산오더 차이 계산 (KKS1 / KKS2)
   - 오더 정산 (KO88 / CO88)
   
3. 평가 조정
   - 실제원가 계산을 쓰면 CKMLCP 실행 (마감 전기 포함)
   - CKM3N으로 결과 확인
   
4. 보고
   - 제품별 원가 분석
   - 차이 원인 보고
```

---

## 주의사항

1. **BOM/Routing 정확성**
   - 원가 계산의 기초
   - 월별 BOM 변경이 반영되는가 확인
   - 수량 단위 일관성 검토

2. **간접비 배분 기준**
   - 자재비 % vs 가공시간 % 선택
   - 일관성 유지 필수
   - 변경 시 전기와의 비교 가능성 저하

3. **손품율 설정**
   - 산업별 차이가 크므로 실측값 사용
   - 과다 설정 시 원가 왜곡

4. **자재원장 활성화 (S/4HANA)**
   - 전환 시 자재원장 마이그레이션이 필수 단계
   - 실제원가 계산을 쓰지 않아도 자재원장은 활성화됨

---

## 관련 T-codes

| T-code | 기능 | 사용 시기 |
|--------|------|---------|
| **OKKN** | 원가변형 정의 | 초기 설정 |
| **OKTZ** | 원가구성 정의 | 초기 설정 |
| **CK11N** | 자재 원가 계산 | 신규 자재, 표준원가 갱신 시 |
| **CK40N** | 제품 원가 일괄 계산 | 표준원가 갱신 시 |
| **CK24** | 표준원가 확정 (Mark/Release) | 표준원가 갱신 시 |
| **KKS1 / KKS2** | 생산오더 차이 계산 (일괄/개별) | 월말 |
| **CKM3N** | 자재 가격 분석 (자재원장) | 월말, 검증 |
| **CS01** | BOM 생성 | 제품개발 |
| **CA01** | 공정경로 | 제품개발 |

## 체크리스트

- [ ] OKKN: 원가변형 정의
- [ ] OKTZ: 원가구성요소 정의
- [ ] MM02: 자재 원가 필드 입력
- [ ] CS01: 주요 제품 BOM 정의
- [ ] CA01: 공정경로 정의
- [ ] CK11N: 자재 원가 테스트
- [ ] CK40N: 제품 원가 테스트
- [ ] CK24: 표준원가 Mark/Release 승인 절차 수립
- [ ] KKS1·CKM3N: 차이 분석 프로세스 수립
