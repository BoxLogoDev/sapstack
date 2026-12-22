# Materials Management (MM) IMG 구성 가이드

## SPRO 경로
`SPRO → Materials Management → [하위 영역]`

## MM IMG 트리 구조

아래는 작업 영역별로 묶은 분류이며, 노드 이름은 실제 IMG 메뉴 이름과 다를 수 있습니다.

### 1단계: 기본 설정 (Foundation)
```
Materials Management
├── Basic Data
│   ├── Material Types & Categories
│   ├── Units of Measure
│   └── Material Groups
├── Valuation & Account Assignment
│   ├── Valuation Class (OMSK)
│   ├── Account Determination (OBYC)
│   └── Price Control (V Method/S Method)
└── Purchasing Organization
    ├── Purchasing Organization (OX08), 할당 (OX01, OX17)
    ├── Purchasing Groups (OME4)
    └── Vendor Master
```

### 2단계: 재고관리 (Inventory Management)
```
Inventory Management
├── Movement Types (OMJJ)
│   ├── Purchase Movement (101, 102, 122)
│   ├── Goods Issue (201, 202, 261, 601)
│   ├── Plant-to-Plant Transfer (301, 303, 305)
│   └── Special Movements (541, 543, 561)
├── Tolerance Limits (입고 OMC0, 송장 OMR6)
└── Reservation Handling
```

### 3단계: 구매프로세스 (Procurement)
```
Procurement
├── Condition Technique
│   ├── Condition Types (M/06)
│   ├── Access Sequences (M/07)
│   ├── Calculation Schemas (M/08)
│   └── Condition Tables (M/03)
├── Purchase Order (PO) Processing
│   ├── Document Types (NB, FO, UB)
│   ├── Release Strategy (SPRO Release Procedure, 클래스 CL02, 특성 CT04)
│   └── Approval Workflows
└── Invoice Verification (MIRO)
    ├── GR/IR Clearing
    └── Price Variance Handling
```

### 4단계: 평가 & 회계연동 (Valuation & GL Integration)
```
Valuation & GL Integration
├── Valuation Method (Moving Average, Standard Price)
├── Variances
│   ├── Purchase Price Variance (PRD)
│   ├── Material Ledger (ML)
│   └── Overhead Variances
├── Period-End Closing (MMPV, MMRV)
└── Costing Integration with CO
```

### 5단계: 특수기능 (Advanced Features)
```
Advanced Features
├── Batch Management (OMCT)
├── Lot Management
├── Quality Management Integration
├── Vendor Returns (Movement Type 122, 161)
└── Rework & Scrap
```

## 필수 구성 우선순위

| 순서 | 영역 | T-code | 단계 |
|------|------|--------|------|
| 1 | 회사/플랜트 정의 | OX02, OX10, OX18 | 기본 |
| 2 | 구매조직 정의/할당 | OX08, OX01, OX17 | 기본 |
| 3 | 이동유형 | OMJJ | 필수 |
| 4 | 평가클래스 → 계정결정 | OMSK, OBYC | 필수 |
| 5 | 허용한도 | OMR6, OMC0 | 필수 |
| 6 | 구매그룹 | OME4 | 필수 |
| 7 | 조건유형/테이블 | M/06, M/07, M/08, M/03 | 조건부 |
| 8 | 배치관리 | OMCT | 선택 |

## ECC vs S/4HANA 주요 차이점

| 영역 | ECC | S/4HANA |
|------|-----|---------|
| 자재문서 | MKPF, MSEG | MATDOC |
| 이동유형 | OMJJ | OMJJ (동일) |
| 평가 | Material Ledger 선택 | Material Ledger 필수 |
| 자재번호 길이 | 18자 | 최대 40자 |
| MRP | MD01, MD02 | MD01N (MRP Live) |
| 자재이동 입력 | MIGO, MB01 등 | MIGO (MB01 등은 사용 불가) |

## 검증 체크리스트

```
[ ] 회사코드/플랜트 할당 (OX18)
[ ] 구매조직 생성 (OX08) 
[ ] 이동유형 정의 (OMJJ)
[ ] 계정결정 매핑 (OBYC) ← 가장 중요
[ ] 테스트 자재로 GR/IV 트랜잭션 실행 (MIGO, MIRO)
[ ] 전기 검증 (FB03)
[ ] MMBE로 잔량, MM03 Accounting 1 뷰로 가격 확인
```

## 주의사항

### 1. 이동유형 설정 오류
- **문제**: 새로 만든 이동유형에 계정 수정자(Account Grouping) 누락 → 자재이동 전기 실패
- **해결**: 표준 이동유형을 복사해 만들고, OMWN에서 이동유형별 계정 수정자 확인 후 OBYC(GBB)에서 같은 수정자의 계정 지정

### 2. 계정결정 매핑 불일치
- **문제**: Valuation Class가 OBYC 테이블에 없음 → 자동전기 불가
- **해결**: OMSK에서 평가클래스와 자재유형 연결 확인, MM02에서 자재에 평가클래스 할당 후 OBYC에서 매핑 확인

### 3. 허용한도 설정 누락
- **문제**: MIRO에서 송장금액과 PO 금액 차이 → 허용한도 초과 → 지급 차단
- **해결**: OMR6에서 가격(키 PP)과 수량(키 DQ, DW) 한도 설정. 차단된 송장은 MRBR에서 해제

### 4. GR/IR Clearing 지연
- **문제**: Goods Receipt 후 Invoice Verification 없으면 GR/IR 계정에 미정산 잔액 발생
- **해결**: 미도착 송장을 주기적으로 점검(MB5S)하고, 조건이 맞는 공급업체는 ERS(MRRL)로 자동 정산, 남는 수량 차이는 MR11로 정리

## 참고 자료

- **SAP 공식**: IMG Overview - Materials Management (SAP Help Portal)
- **트레이닝**: MM-FIN 통합 워크숍, 계정결정 시뮬레이션 (OMWB)
- **베스트프랙티스**: 구매조직별 독립적 조건관리 + 평가영역별 계정분리
