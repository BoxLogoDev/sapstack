# Production Planning (PP) IMG 구성 가이드

## SPRO 경로
`SPRO → Production → [Basic Data | Material Requirements Planning | Capacity Requirements Planning | Shop Floor Control]`

## PP IMG 트리 구조

### 1단계: 기본 설정 (Foundation)
```
Production Planning
├── Basic Data
│   ├── Work Centers (CR01)
│   │   ├── Capacity Category (예: 001 Machine, 002 Labor)
│   │   ├── Available Capacity
│   │   └── Shift/Calendar
│   ├── Bills of Materials (CS01)
│   │   ├── BOM Category (M 자재, K 판매오더, E 설비, T 기능위치, D 문서, P WBS)
│   │   ├── BOM Usage (1~6)
│   │   └── BOM Structure
│   └── Routings (CA01)
│       ├── Operations
│       ├── Standard Times
│       └── Sequence
├── Control Keys
│   ├── PP01 (In-house Production)
│   ├── PP02 (External Processing)
│   └── 그 외 키는 회사 정의 (OPJ8에서 확인)
└── Production Versions (C223)
    ├── Valid From ~ To
    └── 로트 크기 범위별 BOM·라우팅 지정
```

### 2단계: 예측 & 계획 (Forecasting & Planning)
```
Master Planning
├── Master Production Scheduling (MPS)
│   ├── Demand Planning (Forecasts)
│   ├── Safety Stock (MARC-EISBE)
│   └── Planned Independent Requirement (PIR)
├── Material Requirements Planning (MRP)
│   ├── MRP Types (PD, VB, VV, ND)
│   ├── MRP Controller (T024D)
│   └── Lot Sizing (EX, FX, WB)
├── Lot Sizing
│   ├── Lot-for-Lot (EX)
│   ├── Fixed Order Qty (FX)
│   └── Period-based (WB)
└── Scheduling
    ├── Forward Scheduling
    ├── Backward Scheduling
    └── Scheduling Margin Key (SPRO 활동: Define Scheduling Margin Key)
```

### 3단계: 생산오더 (Production Orders)
```
Production Order Management
├── Production Order Types (OPJH), Order Type-Dependent Parameters (OPL8)
│   ├── PP01 (표준 생산오더)
│   ├── 재작업 등은 복사해서 별도 유형 정의
│   └── 프로세스 오더는 별도 오더 범주 (유형 PI01, COR1)
├── Order Processing
│   ├── Order Creation (CO01)
│   ├── Order Release (CO02)
│   ├── Goods Receipt (MIGO, Movement Type 101)
│   └── Order Settlement (KO88, 일괄 CO88)
├── Confirmation (CO11N)
│   ├── Actual Times (start, finish)
│   ├── Actual Qty (good, scrap)
│   └─ Backflushing (자재자동공제)
└── Variances
    ├── Input Price / Resource-Usage Variance
    ├── Input Quantity Variance
    └── Output Price / Lot Size Variance
```

### 4단계: 용량관리 (Capacity Planning)
```
Capacity Planning & Leveling
├── Capacity Definition (CR01)
│   ├── Machine Capacity
│   ├── Labor Capacity
│   └── Bottleneck Analysis
├── Capacity Requirement
│   ├── Auto Calculation from Routing
│   ├── MRP는 무한 용량 기준, 유한 배정은 Leveling
│   └── Overload Detection
├── Capacity Leveling (CM25)
│   ├── 계획 테이블에서 공정 배정(Dispatch)
│   └── 순서·일정 조정
└── Capacity Reports
    ├── CM01 (Workload Analysis)
    └── CM05 (Overload)
```

### 5단계: 통합 모듈 (Integration)
```
Integration with Other Modules
├── MM Integration
│   ├── Raw Materials
│   ├── Work-in-Process (WIP)
│   ├── Finished Goods (FG)
│   └── Scrap/Waste
├── CO Integration
│   ├── Cost Collection
│   ├── Actual Costs
│   ├── Variance Analysis
│   └── Settlement
├── SD Integration
│   ├── Available-to-Promise (ATP)
│   ├── Make-to-Stock (MTS)
│   └── Make-to-Order (MTO)
└── QM Integration
    ├── Inspection Plans
    ├── Quality Gate
    └── Rework
```

## 필수 구성 우선순위

| 순서 | 영역 | T-code | 단계 | 필요성 |
|------|------|--------|------|--------|
| 1 | Work Center 정의 | CR01 | 기본 | 필수 |
| 2 | 작업달력 | SCAL | 기본 | 필수 |
| 3 | 이동유형 확인 (101, 261) | OMJJ | 기본 | 필수 |
| 4 | BOM 정의 | CS01 | 필수 | 필수 |
| 5 | 라우팅 정의 | CA01 | 필수 | 필수 |
| 6 | MRP 유형 설정 | OMDQ, MM02(MRP 1) | 필수 | 필수 |
| 7 | 로트크기정책 | MM02(MRP 1) | 필수 | 필수 |
| 8 | 생산오더유형 | OPJH, OPL8 | 필수 | 필수 |
| 9 | 확인 파라미터 | OPK4 | 필수 | 필수 |
| 10 | Low-level Code 점검 | DISCALC | 필수 | 불일치 시 |

## ECC vs S/4HANA 주요 차이점

| 영역 | ECC | S/4HANA 2020+ |
|------|-----|-------------|
| BOM 구조 | MAST + STKO + STPO | 동일 |
| 라우팅 | MAPL + PLKO + PLPO | 동일 |
| BOM/라우팅 선택 | 선택 방법 지정 (MRP 4) | 생산버전(MKAL) 필수 |
| MRP 실행 | MD01, MD02 | MD01N(MRP Live), Classic MRP도 가능 |
| 용량계획 | CM01~CM07, CM25 등 | 동일 + Embedded PP/DS(라이선스·활성화 확인) |
| Backflushing | 자재·작업장·라우팅 지정 시 확정과 함께 자동 | 동일 |
| Low-level Code | BOM 변경 시 자동 갱신 | 동일 |

## 검증 체크리스트

```
[ ] Work Center 정의 (CR01)
[ ] 작업달력 설정 (SCAL)
[ ] BOM 생성 (CS01)
[ ] 라우팅 생성 (CA01)
[ ] 로우레벨코드 점검 (DISCALC)
[ ] MRP 유형 설정 (MARC-DISMM, MRP 1)
[ ] 로트크기 설정 (MARC-DISLS)
[ ] 생산오더유형 정의 (OPJH, OPL8)
[ ] 확인 파라미터 (OPK4)
[ ] Test 생산오더 생성 (CO01)
[ ] Test Confirmation (CO11N)
[ ] Test GR (MIGO, Movement Type 101)
[ ] Test 원가계산 (CK11N)
```

## 주의사항

### 1. 라우팅 누락 → 일정·원가 부정확
**문제**: CS01에서 BOM 정의했으나 CA01 라우팅 미작성
```
결과: 소요량은 BOM으로 계산되지만 리드타임 일정계획·용량 부하·표준원가의 가공비가 빠짐
```
**해결**: BOM + Routing 쌍으로 작성, C223로 버전 관리

### 2. Low-level Code 불일치 → MRP 순서 오류
**문제**: BOM 대량 이관 등으로 Low-level Code가 실제 BOM 구조와 맞지 않음
```
결과: MD01 실행 시 부품이 상위 자재보다 먼저 계획 → 종속 소요량 누락
```
**해결**: Low-level Code는 BOM 변경 시 자동 갱신됨. 불일치가 의심되면 DISCALC로 재계산 후 MRP 재실행

### 3. Work Center 용량 오설정 → 계획 비현실적
**문제**: CR01에서 8시간 = 480분 설정, 실제는 3 shifts (24시간)
```
결과: 용량계획 CM25 → 잘못된 부하계산 → 일정 실현 불가능
```
**해결**: CR01 → 작업달력(SCAL) + Shift 올바르게 설정

### 4. MRP Run 후 계획 검증 누락 → 현장 혼란
**문제**: MD01 실행만 하고 MD04(재고/소요량 목록) 검토 안 함
```
결과: 잘못된 구매요청/계획오더가 그대로 전환 → 재작업
```
**해결**: MD01 후 MD04(재고/소요량 목록) 확인 (Classic MRP는 MD05(MRP 목록)도 가능, MRP Live는 MRP 목록을 만들지 않음)

## 참고 자료

- **SAP 공식**: IMG Overview - Production Planning (SAP Help Portal)
- **트레이닝**: PP 마스터 워크숍, MRP 시뮬레이션 (MD01)
- **베스트프랙티스**: 생산/공정별 독립적 Work Center + BOM/Routing 표준화
