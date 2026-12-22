# 생산오더유형(Production Order Type) IMG 구성 가이드

## SPRO 경로
`SPRO → Production → Shop Floor Control → Master Data → Order`

Primary T-codes: **OPJH** (생산오더유형 정의), **OPL8** (오더유형별 파라미터), **CO82** (번호범위), **OPK4** (확정 파라미터)

## 필수 선행 구성
- [ ] 오더 번호범위 (CO82)
- [ ] 이동유형 (OMJJ) — 생산 GR(101), 오더 출고(261)
- [ ] Work Center (CR01)
- [ ] 원가계산 변형, WIP·차이 설정 (CO)

> 아래 오더 번호와 수량은 모두 예시입니다.

## 핵심 개념: 오더유형과 오더 범주

```
Order Category (AUTYP, SAP 고정)
├─ 10: Production Order → 유형 예: PP01 (CO01)
└─ 40: Process Order   → 유형 예: PI01 (COR1, 유형 정의는 CORN)
```

오더유형은 회사가 표준을 복사해 추가합니다. 재작업 오더는 별도 유형(예: ZP02)으로 만드는 경우가 많습니다. 코드의 의미는 시스템마다 다를 수 있으므로 OPJH에서 확인합니다.

## 구성 단계

### 1단계: Production Order Type 정의 (OPJH, OPL8)

- **OPJH** (Order Types): 유형 코드, 설명, 정산 프로파일, 상태 프로파일, 번호범위 그룹
- **OPL8** (Order Type-Dependent Parameters): 플랜트 + 오더유형별 파라미터

#### OPL8 상세 설정 — PP01 (표준 생산)

| 영역 | 주요 설정 |
|---|---|
| Master data | 생산버전·라우팅 선택 방법, 라우팅 용도 |
| Controlling | 계획/실제 원가계산 변형, 기본 정산 규칙, 원가 분석 |
| Planning/Implementation | 구매요청 생성 시점, 상태 변경 기록, 문서 |

자동 처리는 OPL8이 아니라 다른 곳에서 정합니다.

| 기능 | 설정 위치 |
|---|---|
| 자동 릴리스, 릴리스 시 인쇄 등 | Production Scheduling Profile (SPRO 활동 "Define production scheduling profile") |
| 자동 입고(101) | Control Key의 자동 GR(T430-AUTWE) 또는 Production Scheduling Profile |
| Backflush(261) | 자재 마스터 MRP 2(MARC-RGEKZ), Work Center, 라우팅 구성품 배정 |
| 입고 재고 유형 | 오더 Goods Receipt 탭, 자재 마스터 QM 뷰 |
| 계정 결정 | OBYC: 재고 BSX, 오더 출고 GBB-VBR, 오더 입고 GBB-AUF, 가격차이 PRD |

#### 재작업 오더유형 (예: ZP02)

- PP01을 복사해 만들고 번호범위와 정산 규칙을 분리
- BOM·라우팅 없이 만들거나 재작업용 라우팅을 지정
- 정산 수신처(원 자재, 원가센터 등)를 CO와 합의
- 원 오더 안에서 처리할 때는 라우팅의 재작업 공정 또는 Trigger Point 사용

#### 프로세스 오더 (예: PI01)

- 유형은 CORN, 파라미터는 COR4에서 관리하고 **COR1**로 생성
- 라우팅 대신 Master Recipe(C201)와 Resource 사용
- 연산품(Co-product)은 배분 구조로 원가를 나누고, 부산물(By-product)은 BOM 음수 수량과 이동유형 531로 입고

### 2단계: 번호범위 정의 (CO82)

T-code: **CO82** (Number Ranges for Orders, 번호범위 오브젝트 AUFTRAG)

1. 번호 구간 생성 (예: 1000000 ~ 1999999, 내부 채번)
2. 그룹 생성 후 구간 배정
3. 오더유형을 그룹에 배정

PP, PM, CO 내부오더가 같은 번호범위 오브젝트를 씁니다. 구간이 겹치지 않도록 합니다.

### 3단계: 확정 파라미터 정의 (OPK4)

T-code: **OPK4** (Confirmation Parameters) — 플랜트 + 오더유형별

| 설정 | 내용 |
|---|---|
| 확정 유형 기본값 | 부분 / 최종 확정, 잔여 예약 정리 |
| 검사 | 공정 순서, 미달·초과 수량, 일자 |
| 자동 처리 오류 | 자재이동·원가 오류 시 저장 여부와 오류 로그 |
| 처리 시점 | 자동 GI/GR과 실제 원가의 즉시 또는 배치 처리 |

### 4단계: 제어키(Control Key) 설정 (라우팅과 연계)

SPRO 활동 "Define Control Keys"에서 정의하고 **CA01** 공정에 지정합니다.

```
PP01: 자체 생산 (일정·용량·원가·확정)
PP02: 외부 가공 (구매요청 생성)
그 외 키는 표준 제공 또는 회사 정의 → T430에서 속성 확인
```

## 구성 검증

### 검증 1: OPJH/OPL8에서 Order Type 확인
오더 범주, 정산 프로파일, 플랜트별 원가계산 변형 확인

### 검증 2: CO82 번호범위 확인
오더유형이 그룹에 배정됐는지, 현재 번호와 잔여 구간 확인

### 검증 3: OPK4 확정 파라미터 확인
플랜트 + 오더유형 엔트리 존재, 초과 수량·오류 처리 설정 확인

### 검증 4: 실제 생산오더 생성 (CO01)
```
PP01, TEST-PD-001, 100 EA → 저장 시 번호 채번
상태 CRTD → Release 후 REL → 출고(261)·확정 가능
```

### 검증 5: 확정 작업 (CO11N)
```
양품 95 EA, 스크랩 5 EA, 작업시간 420분 (계획 350분)
├─ 상태: 부분 확정 PCNF / 최종 확정 CNF
├─ 작업시간 → 액티비티 단가로 오더에 실제 원가 전기
├─ 자동 GR 설정 시: 95 EA 입고(101), 상태 PDLV 또는 DLV
└─ 시간 초과분은 KKS1 차이 계산에서 투입 수량 차이로 표시
```

## 주의사항

### 1. 확정 파라미터 미설정 → CO11N 오류
**문제**: 새 오더유형을 만들고 OPK4에 플랜트 엔트리를 추가하지 않음
**해결**: 표준 유형의 OPK4 엔트리를 복사해 추가

### 2. 번호범위 소진 → 오더 생성 불가
**문제**: 구간 상한에 도달
**해결**: CO82에서 상한을 늘리거나 새 구간을 그룹에 배정. 다른 구간과 겹치지 않게 확인

### 3. 자동 GR 미설정 → 수동 입고 누락
**문제**: 확정만 하고 MIGO 101 입고를 하지 않아 재고 미반영
**해결**: 자동 GR을 쓸지, MIGO 입고를 쓸지 정하고 COOIS로 확정 수량과 입고 수량 비교

### 4. Backflushing 오사용 → 자재 이중공제
**문제**: Backflush 대상 구성품을 MIGO 261로도 출고
**해결**: 구성품별로 한 방식만 사용. 이중 출고분은 262로 취소하고, 자동 이동 오류는 COGI에서 처리

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|-------------|
| Order Type | OPJH/OPL8 | 동일 |
| Confirmation | CO11N, CO15 | 동일 + Fiori 확정 앱 |
| Backflush | 자재·작업장·라우팅 지정 | 동일 |
| Process Order | COR1 | 동일 |
| 생산버전 | 선택 사항 | BOM·라우팅 결정에 필수 |

## 참고 자료

- **SAP 공식**: IMG → Production → Shop Floor Control
- **T-codes**: OPJH(유형), OPL8(유형별 파라미터), CO82(번호범위), OPK4(확정 파라미터), CO01(생성), CO11N(확정)
- **심화**: CA01(라우팅), CS01(BOM), CM01(용량계획)
