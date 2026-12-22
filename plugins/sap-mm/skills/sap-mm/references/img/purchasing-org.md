# 구매조직(Purchasing Organization) IMG 구성 가이드

## SPRO 경로
- 정의: `SPRO → Enterprise Structure → Definition → Materials Management → Maintain Purchasing Organization`
- 할당: `SPRO → Enterprise Structure → Assignment → Materials Management`
- 구매그룹: `SPRO → Materials Management → Purchasing → Create Purchasing Groups`
- PO 승인: `SPRO → Materials Management → Purchasing → Purchase Order → Release Procedure for Purchase Orders`

Primary T-codes: **OX08** (구매조직 정의), **OX01** (회사코드 할당), **OX17** (플랜트 할당), **OME4** (구매그룹)

## 필수 선행 구성
- [ ] 회사코드 정의 (OX02)
- [ ] 플랜트 정의 (OX10) 및 회사코드 할당 (OX18)
- [ ] 계정결정 (OBYC)

## 핵심 개념: Organizational Hierarchy

```
Client (시스템 최상위)
    └─ Company Code (회사코드, 회계 단위)
        └─ Plant (플랜트, 재고 단위)

Purchasing Organization (구매조직, 조달 단위)
    ├─ 회사코드에 할당 (OX01) — 생략하면 여러 회사코드를 대상으로 구매 가능
    └─ 플랜트에 할당 (OX17) — 한 플랜트에 여러 구매조직 할당 가능

Purchasing Group (구매그룹, 구매 담당)
    └─ 구매조직과 독립된 키. 조직 구조상 할당 관계는 없음
```

## 구성 단계

### 1단계: 구매조직 정의 (OX08)

T-code: **OX08** (Define Purchasing Organization)

| 구매조직 | 명칭 (예시) | 용도 |
|---------|------------|------|
| 1000 | 플랜트 1000 구매 | 플랜트별 구매 |
| 2000 | 플랜트 2000 구매 | 플랜트별 구매 |
| 9999 | 중앙 구매 | 여러 플랜트의 계약·단가 협상 |

여기서는 코드와 명칭만 정의합니다. 통화와 회사코드는 이 화면에서 지정하지 않습니다.

### 2단계: 구매조직에 회사코드/플랜트 할당

1. **OX01** — 회사코드에 구매조직 할당. 여러 회사코드에 걸친 구매조직이면 비워 둡니다.
2. **OX17** — 플랜트에 구매조직 할당. 이 할당이 없으면 해당 플랜트로 PO를 만들 수 없습니다.

```
구매조직 1000 → 플랜트 1000
구매조직 2000 → 플랜트 2000
구매조직 9999 → 플랜트 1000, 플랜트 2000
```

### 3단계: 구매그룹 정의 (OME4)

T-code: **OME4** (Purchasing Groups)

| 구매그룹 | 명칭 (예시) |
|---------|------------|
| 001 | 원자재 |
| 002 | 용역/서비스 |
| 003 | 자산 |

- 코드(3자리), 명칭, 연락처를 관리합니다.
- 승인 한도와 승인자는 여기가 아니라 4단계 Release Procedure에서 정합니다.

### 4단계: Release Strategy 설정 (SPRO)

경로: `SPRO → Materials Management → Purchasing → Purchase Order → Release Procedure for Purchase Orders`

1. **특성 생성 (CT04)** — PO 금액, 구매조직, 구매그룹 등. 통신 구조 CEKKO의 필드를 참조합니다.
2. **클래스 생성 (CL02)** — 클래스 유형 032에 특성을 넣습니다.
3. **SPRO에서 Release Procedure 정의**
   - Release Group
   - Release Code (승인 단계)
   - Release Indicator (승인 상태별 PO 처리 범위)
   - Release Strategy (승인 코드의 선후 관계 + 특성값)
4. **권한** — 승인자 역할에 권한 오브젝트 M_EINK_FRG 부여

승인 실행: **ME29N** (PO 개별), **ME28** (PO 일괄). 두 T-code는 구성이 아니라 승인 실행용입니다.

#### Release Strategy 결정 로직

```
PO 생성 (ME21N)
    ↓
PO 값(금액, 구매조직, 구매그룹 등)을 클래스 특성값과 비교
    ├─ 일치 → Release Strategy 할당 → 승인 전까지 출력 등 차단
    └─ 불일치 → 승인 대상 아님
```

### 5단계: 조직별 구매 내역 조회

- **ME2N** — PO 번호별 조회 (구매조직·구매그룹으로 선택)
- **ME2L** — 공급업체별 조회 (구매조직·구매그룹으로 선택)

## 실제 구매 프로세스에서의 역할

### 프로세스 흐름

```
1. 구매요청 (ME51N): 플랜트, 자재, 수량
2. 구매그룹: 자재 마스터 Purchasing 뷰의 값이 기본으로 제안됨
3. 공급원 결정 → PO 생성 (ME21N): 구매조직, 구매그룹, 회사코드 입력
4. Release Strategy 할당 시 승인 (ME29N / ME28)
5. 입고 (MIGO)
6. 송장 검증 (MIRO): 허용한도 검사 (OMR6)
```

## 구성 검증

### 검증 1: 조직 구조 확인
- [ ] OX08: 구매조직 존재
- [ ] OX01 / OX17: 회사코드·플랜트 할당

### 검증 2: 구매그룹 확인
- [ ] OME4: 구매그룹 존재

### 검증 3: Release Strategy 확인
- [ ] SPRO Release Procedure의 Release Strategy에서 Release Simulation 실행
- [ ] CL30N: 클래스 유형 032에서 PO 특성값으로 검색 → 전략 1건만 조회

### 검증 4: 실제 PO 생성으로 테스트 (ME21N)
- [ ] 승인 기준에 맞는 PO → 헤더에 Release strategy 탭 표시
- [ ] 승인 기준 밖 PO → 탭 없음

### 검증 5: 승인 실행 (ME29N)
- [ ] 승인자 사용자로 승인 → Release 상태 변경
- [ ] 권한 없는 사용자 → 승인 불가

## 중앙 구매조직(Central Purchasing Org) 운영 예시

### 시나리오: 다중 플랜트 Framework Agreement

```
구매조직 9999 (OX17로 플랜트 1000, 2000에 할당)
├─ 기본계약 생성 (ME31K): 단가와 유효기간 합의
└─ 플랜트별 PO (ME21N)가 기본계약을 참조
```

## 주의사항

### 1. 한 플랜트에 여러 구매조직 할당 → 선택 오류
**문제**: 플랜트 1000에 구매조직 1000과 9999가 모두 할당됨
**해결**: 할당 자체는 표준 기능입니다. 어떤 품목을 어느 구매조직이 사는지 기준을 정하고, 권한 오브젝트 M_BEST_EKO로 사용자별 구매조직을 제한합니다.

### 2. Release Strategy 누락 → PO가 승인 없이 처리됨
**문제**: 조건에 맞는 전략이 없으면 PO는 승인 대상이 아닌 것으로 처리됨
**해결**: 금액 구간에 빈 곳이 없는지 특성값을 확인하고 Release Simulation으로 점검

### 3. Release Strategy 특성값 중복 → 전략 결정 불가
**문제**: 같은 PO 값에 전략 2개 이상이 맞음
**해결**: CL30N으로 중복을 찾아 특성값 범위를 나눔

### 4. 금액 구간 설정 오류 → 비용통제 실패
**문제**: 1차 승인만 필요한 금액 구간을 너무 높게 설정
**해결**: 회사 위임전결 규정의 금액 구간과 일치시킴

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 구매조직 정의·할당 | OX08, OX01, OX17 | 동일 |
| 구매그룹 | OME4 | 동일 |
| PO 승인 | Release Strategy (클래스 기반) | Release Strategy 또는 Flexible Workflow |

## 참고 자료

- **T-codes**: OX08(구매조직), OX01/OX17(할당), OME4(구매그룹), CT04/CL02(특성/클래스), ME28/ME29N(승인 실행)
- **조회**: ME2N, ME2L, ME80FN(구매 리포팅)
