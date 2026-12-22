# BOM & 라우팅(Bills of Materials & Routings) IMG 구성 가이드

## SPRO 경로
`SPRO → Production → Basic Data → Bill of Material` / `SPRO → Production → Basic Data → Routing`

Primary T-codes: **CS01** (BOM 생성), **CA01** (라우팅 생성), **C223** (Production Versions)

## 필수 선행 구성
- [ ] 자재 마스터 (MM01)
- [ ] Work Center (CR01)

> 아래 자재 번호, 시간, 수량은 모두 예시입니다.

## 핵심 개념: BOM과 Routing의 역할

```
자재: TEST-PD-001 (최종제품)
├─ BOM (CS01): 무엇으로 만드는가
│  └─ TEST-RM-001 2 EA + TEST-RM-002 1 EA
│
└─ Routing (CA01): 어떻게 만드는가
   ├─ Operation 10: Cutting
   ├─ Operation 20: Assembly
   └─ Operation 30: Testing
```

## 구성 단계

### 1단계: BOM Category 및 Usage 이해

#### BOM Category (STKO/STPO-STLTY)

| 코드 | Category | 용도 |
|---|---|---|
| **M** | Material BOM | 제품·반제품 구성 (생산 기본) |
| **K** | Sales Order BOM | 특정 판매오더 전용 구성 |
| **E** | Equipment BOM | 설비 부품 |
| **T** | Functional Location BOM | 기능위치 부품 |
| **D** | Document Structure | 문서 구조 |
| **P** | WBS BOM | 프로젝트 전용 구성 |

Category는 어떤 T-code로 만들었는지에 따라 정해집니다 (CS01 → M). 구성 가능(Configurable) BOM은 별도 Category가 아니라 구성 가능 자재의 M BOM입니다.

#### BOM Usage (MAST-STLAN)

| Usage | 번호 |
|---|---|
| **Production** | 1 |
| **Engineering/Design** | 2 |
| **Universal** | 3 |
| **Plant Maintenance** | 4 |
| **Sales and Distribution** | 5 |
| **Costing** | 6 |

어떤 용도를 어떤 순서로 찾을지는 BOM Application의 우선순위로 정합니다 (SPRO 활동 "Define BOM Usages", "Define Priorities for BOM Usages"). 생산용 BOM 하나로 원가계산까지 하는 구성이 흔하므로 Usage 6은 필요할 때만 만듭니다.

### 2단계: BOM 생성 (CS01)

T-code: **CS01** (Create Material BOM)

- 초기 화면: 자재, 플랜트, BOM Usage(1), 유효 시작일 또는 변경 번호
- 헤더: 기준 수량(Base Quantity), BOM Status(SPRO 활동 "Define BOM Status")
- 항목: 품목 범주, 구성품, 수량, 단위

#### CS01 상세 설정 — 항목(Item) 레벨

| 필드 | 설명 |
|---|---|
| Item Category | L 재고품목, N 비재고품목, R 가변크기품목, D 문서품목, T 텍스트품목 |
| Component Scrap (%) | STPO-AUSCH. 5% 지정 시 소요 100 EA → 105 EA |
| Lead-time Offset | 상위 오더 기준 소요일 보정. 구성품 납기는 자재 마스터(PLIFZ/DZEIT)에서 관리 |
| Alternative Item Group | 대체 품목 그룹, 우선순위, 사용 확률 |
| Co-Product / 음수 수량 | 연산품 지시자 / 부산물은 음수 수량으로 등록 |

공급업체와 조달 납기는 BOM이 아니라 구매정보레코드와 자재 마스터에서 관리합니다 (비재고품목 N은 항목에 구매 데이터 입력).

### 3단계: 라우팅 생성 (CA01)

T-code: **CA01** (Create Routing)

- 라우팅은 자재에 배정된 작업목록(Task list type **N**)이며 배정은 MAPL, 헤더는 PLKO, 공정은 PLPO에 저장
- 헤더: 용도(Usage, 1 = Production), 상태(4 = Released general), 로트 크기 범위
- 공정: Work Center, Control Key, 기준 수량, 표준값

#### CA01 상세 설정 — Operation 레벨

**Operation 10/20: 자체 공정**

```
Control Key: PP01 (자체 생산)
표준값 (Work Center의 Standard Value Key에 따름):
├─ Setup: 5분 (로트당)
├─ Machine: 10분 / 1 EA
└─ Labor: 5분 / 1 EA
100 EA 기계 시간 = 5 + (100 × 10) = 1,005분
```

공정은 기본적으로 순차입니다. 겹쳐 진행하려면 Overlapping, 나눠 진행하려면 Splitting을 공정 데이터에 지정하고, 병렬 라인은 Parallel sequence를 씁니다. 임률은 라우팅이 아니라 원가센터·액티비티 유형의 단가(KP26)에서 옵니다.

**Operation 30: 외부 공정**

```
Control Key: PP02 (외부 가공)
외부 공정 데이터: 구매정보레코드 또는 공급업체, 가격, 자재 그룹, 구매 그룹, 원가요소, 계획 납기
오더 저장/릴리스 → 구매요청(PR) 생성 → ME21N으로 발주 → MIGO 입고
```

Control Key의 속성(일정, 용량, 원가, 확정, 외부 가공, 자동 GR)은 T430에 있으며 SPRO 활동 "Define Control Keys"에서 확인합니다.

### 4단계: Production Versions (C223) — Lot-Size-Dependent BOM/Routing

T-code: **C223** (Maintain Production Versions, 테이블 MKAL)

| Version | 로트 크기 | BOM Alternative | Routing Group/Counter |
|---|---|---|---|
| 0001 | 1 ~ 500 | 1 (표준) | 그룹 A / 1 |
| 0002 | 501 이상 | 2 (자동화 라인용) | 그룹 A / 2 |

유효 기간도 함께 지정합니다. S/4HANA에서는 BOM 선택이 생산버전으로만 이루어지므로 생산버전이 없는 자체 생산 자재는 BOM이 전개되지 않습니다.

## Low-Level Code 점검 (DISCALC)

Low-Level Code(MARA-DISST)는 BOM을 저장할 때 시스템이 자동으로 갱신합니다. 대량 이관 등으로 불일치가 의심될 때 **DISCALC** (Calculation of Low-Level Codes)로 재계산합니다.

```
변경 전: TEST-PD-001 (0) → TEST-RM-001 (1), TEST-RM-002 (1)
변경: TEST-RM-001을 TEST-RM-002의 부품으로 이동
변경 후: TEST-PD-001 (0) → TEST-RM-002 (1) → TEST-RM-001 (2)
MRP 순서: 코드가 작은 자재부터 → TEST-RM-002, 그다음 TEST-RM-001
```

DISCALC는 업무 시간 외에 실행합니다.

## 구성 검증

### 검증 1: CS03에서 BOM 확인
자재·플랜트·Usage 1로 조회 → 항목, 수량, 유효일, 상태 확인. CS11/CS12로 전개 확인

### 검증 2: CA03에서 Routing 확인
공정 순서, Work Center, Control Key, 표준값, 상태 확인

### 검증 3: Low-Level Code 확인
MARA-DISST 조회 (SE16N) → 여러 BOM에 쓰이는 자재는 가장 낮은 단계의 코드가 저장됨

### 검증 4: 생산오더로 테스트 (CO01)
```
Order Type PP01, TEST-PD-001, 100 EA
├─ 구성품: TEST-RM-001 200 EA (Component Scrap 5%면 210 EA), TEST-RM-002 100 EA
├─ 공정: Op 10~30 복사
└─ 외부 공정: 구매요청 번호 생성
```

## 주의사항

### 1. BOM 없이 Routing만 존재 → 구성품 누락
**문제**: Routing만 있고 BOM이 없음 → 종속 소요량이 생기지 않아 부품 계획 불가
**해결**: BOM과 Routing을 함께 만들고 생산버전으로 연결

### 2. Component Scrap 미설정 → 자재 부족
**문제**: 실제 손실이 있는데 Component Scrap = 0%
**해결**: 실적 손실률로 설정. 완제품 불량은 Assembly Scrap(자재 마스터 MRP 1), 공정 손실은 Operation Scrap과 구분

### 3. Low-level Code 불일치 → MRP 순서 오류
**문제**: BOM 대량 이관 등으로 Low-level Code가 실제 BOM 구조와 맞지 않음
**해결**: DISCALC로 재계산한 뒤 MRP 재실행

### 4. 외부 공정 Control Key 누락
**문제**: 외부 공정에 자체 생산용 Control Key(PP01)를 지정 → 구매요청이 생성되지 않음
**해결**: 외부 가공이 켜진 Control Key(PP02)로 변경하고 외부 공정 데이터 입력

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|-------------|
| BOM 저장 | MAST + STKO + STPO | 동일 |
| Routing 저장 | MAPL + PLKO + PLPO | 동일 |
| Production Version | 선택 사항 | 조달원 결정에 필수 |
| Low-level Code | BOM 저장 시 자동 갱신 | 동일 |

## 참고 자료

- **SAP 공식**: IMG → Production → Basic Data
- **T-codes**: CS01(BOM), CA01(Routing), C223(Version), DISCALC(Low-level)
- **심화**: CK11N(원가계산), CO01(생산오더)
