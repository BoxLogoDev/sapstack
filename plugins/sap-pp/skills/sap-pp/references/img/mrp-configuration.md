# MRP 구성(MRP Configuration) IMG 구성 가이드

## SPRO 경로
`SPRO → Production → Material Requirements Planning`

Primary T-codes: **MM02** (자재 마스터 MRP View, 테이블 MARC), **OMDQ** (MRP 유형), **OMDU** (MRP 활성화), **OMI8** (플랜트 파라미터), **OMIZ** (MRP Area), **MD01N/MD01** (MRP 실행)

## 필수 선행 구성
- [ ] 자재 마스터 기본정보 (MM01)
- [ ] 회사코드/플랜트 (OX10)
- [ ] 플랜트 MRP 활성화 (OMDU)
- [ ] MRP Controller 정의 (SPRO에서 "Define MRP Controllers" 검색, T024D)

> 아래 자재 번호와 수량은 모두 예시입니다.

## 핵심 개념: MRP 유형 4가지

```
MRP Type Selection (MARC-DISMM):
├─ PD: Deterministic MRP
│  ├─ 판매오더·PIR·종속 소요량 기준
│  └─ 부족분에 구매요청 또는 계획오더 생성
├─ VB: Manual Reorder Point Planning
│  └─ 가용 재고 < 재주문점(MINBE) → 보충 제안
├─ VV: Forecast-based Planning
│  └─ 자재 예측값을 소요량으로 사용
└─ ND: No Planning
   └─ MRP 대상 제외, 수동 조달
```

## 구성 단계

### 1단계: 자재 마스터에서 MRP 유형 선택 (MARC)

T-code: **MM01** 또는 **MM02** (Material Master)

| 필드 | MARC | 의미 | 뷰 |
|---|---|---|---|
| MRP Type | DISMM | 계획 방식 (PD, VB, VV, ND …) | MRP 1 |
| MRP Controller | DISPO | 담당자 코드 (번호 체계는 회사 정의) | MRP 1 |
| Lot Sizing Procedure | DISLS | EX, FX, WB, MB, HB 등 | MRP 1 |
| Reorder Point | MINBE | VB에서 사용 | MRP 1 |
| Planning Time Fence | FXHOR | 자동 변경을 막는 기간. 확정 기능이 있는 MRP 유형(P1~P4 등)에서만 적용 | MRP 1 |
| Fixed Lot Size | BSTFE | FX에서 사용 | MRP 1 |
| Safety Stock | EISBE | 안전재고 | MRP 2 |
| Safety Time | SHZET | 소요일을 앞당기는 일수 (안전시간 지시자와 함께) | MRP 2 |
| Planned Delivery Time | PLIFZ | 외부 조달 납기 (달력일) | MRP 2 |
| In-house Production Time | DZEIT | 자체 생산 시간 (작업일) | MRP 2 |

> 최적 로트 크기는 별도 키입니다: SP(part-period), WI(least unit cost), GR(Groff), DY(dynamic).

### 2단계: MRP 유형별 상세설정

#### MRP Type PD (Materials Planning) — 권장

- 로트 크기: EX는 부족분만큼, FX는 고정량, WB는 한 주 소요를 묶어 제안
- 안전재고: 수요 변동 대비분. 과다 설정은 재고 자금 부담
- 계획 납기 10일 + 구매 처리일·입고 처리일을 역산해 구매요청 릴리스일 결정
- 기간 내 계획을 고정하려면 PD 대신 P1~P4 유형과 Planning Time Fence 사용

#### MRP Type VB (Reorder Point Planning) — Steady Stock 자재용

```
자재: TEST-FM-001
├─ Safety Stock: 50 EA
├─ 일평균 소비 30 EA × 보충 리드타임 10일 = 300 EA
├─ Reorder Point (MINBE) = 50 + 300 = 350 EA
└─ Lot Size: FX, 고정 500 EA
→ 가용 재고가 350 EA 미만이 되면 다음 MRP Run에서 500 EA 제안
```

VB도 MRP Run이 있어야 제안이 생성됩니다. 자동 재주문점은 VM을 씁니다 (예측으로 재주문점·안전재고 계산).

#### MRP Type VV (Forecast-based Planning) — 계절 상품용

- 자재 마스터 Forecasting 뷰에 모델과 이력 기간 설정 → **MP30**으로 예측 실행
- 예측값이 직접 소요량이 됩니다. PIR(MD61)로 수요를 관리한다면 PD를 사용
- 기간별 로트(WB, MB)와 함께 쓰는 경우가 많음

#### MRP Type ND (No Planning) — 용역/특수

- MRP가 제안을 만들지 않으므로 필요한 시점에 수동으로 구매요청(ME51N) 생성
- 용역·비재고 품목, 단종 자재 등에 사용

### 3단계: MRP Area 설정 (선택사항)

T-code: **OMIZ** (MRP Area)

- 플랜트 MRP Area는 플랜트마다 자동 존재. 추가로 저장위치 MRP Area, 외주처(subcontractor) MRP Area를 정의
- 자재별 배정은 자재 마스터 MRP 1 뷰의 MRP Area (테이블 MDMA)
- ECC는 "Activate MRP for MRP Areas"로 활성화하고 "Convert Planning File Entries for MRP Areas"로 전환. 활성화는 되돌릴 수 없으므로 테스트 환경에서 먼저 검증
- S/4HANA는 저장위치 MRP(저장위치 단위 제외/별도 계획) 대신 MRP Area를 사용

### 4단계: Scheduling Margin Key

SPRO 활동: **Define Floats (Scheduling Margin Key)** (테이블 T436A). 키는 자재 마스터 MRP 2 뷰(MARC-FHORI)에 지정

| 항목 | 의미 |
|---|---|
| Opening period | 계획오더를 전환하기 위한 여유 일수 |
| Float before production | 생산 시작 전 여유 |
| Float after production | 생산 종료 후 여유 |
| Release period | 오더 릴리스 여유 일수 |

### 5단계: MRP Run 실행 (MD01 또는 MD01N)

T-code: **MD01** (Classic MRP) 또는 **MD01N** (MRP Live)

| MD01 파라미터 | 값 |
|---|---|
| Processing key | NETCH 순변경(전체 기간), NETPL 순변경(계획 기간), NEUPL 재생성 |
| Create MRP list | MRP 목록(MD05/MD06) 생성 여부 |
| Planning mode | 1 계획 데이터 조정, 2 BOM 재전개, 3 삭제 후 재생성 |
| Scheduling | 기본 일자 또는 리드타임 일정계획 |

MD01N은 범위(플랜트, 자재, MRP Controller 등)와 재생성 여부 중심으로 지정하며 MRP 목록을 만들지 않습니다. 두 T-code 모두 결과를 바로 저장하므로, 시험은 테스트 시스템이나 단일 자재(MD02)로 합니다.

**결과 조회 (MD04) — 계산 예시:**

```
수요: 판매오더 100 EA + PIR 50 EA = 150 EA
현재고 40 EA, 안전재고 50 EA
순소요량 = 150 + 50 - 40 = 160 EA (EX → 160 EA 제안)
구매요청 납기 = 소요일 기준, 릴리스일 = 납기에서 계획 납기 등을 역산
공급업체 = 구매정보레코드 / Source List / 배분 규칙에서 결정
```

## 구성 검증

### 검증 1: MARC에서 MRP 설정 확인
MM03 → MRP 1~4 뷰에서 유형, 로트 크기, 납기, Scheduling Margin Key 확인

### 검증 2: Scheduling Margin 확인
SPRO "Define Floats (Scheduling Margin Key)"에서 플랜트별 키의 네 가지 여유값 확인

### 검증 3: 테스트 MRP 실행
테스트 시스템에서 단일 자재로 실행 → 처리 자재 수, 오류 메시지 확인

### 검증 4: MD04로 상세 검증
수요, 재고, 안전재고, 제안 수량과 예외 메시지가 위 계산과 맞는지 확인

## 주의사항

### 1. MRP Type 오선택 → 계획 미작동
**문제**: 반복 소비 자재를 ND(No Planning)로 설정 → MRP를 돌려도 제안 없음
**해결**: 자재 특성별 MRP Type 재검토 (PD 또는 VB)

### 2. Safety Stock 너무 낮음 → 부족(Shortage) 발생
**문제**: 수요 변동과 납기 변동에 비해 안전재고가 작음
**해결**: 변동성과 목표 서비스 수준으로 산정하고 주기적으로 재검토

### 3. Planned Delivery Time 오입력 → 일정 오류
**문제**: 공급자 납기 10일인데 PLIFZ = 3일 → 발주가 7일 늦어짐
**해결**: 실제 납기 실적을 MARC-PLIFZ에 반영 (DZEIT는 자체 생산 시간이므로 혼동 주의)

### 4. Low-level Code 불일치 → MRP 순서 오류
**문제**: BOM 대량 이관 등으로 Low-level Code가 실제 BOM 구조와 맞지 않음 → 부품이 상위 제품보다 먼저 계획
**해결**: Low-level Code는 BOM 변경 시 자동 갱신됨. 불일치가 의심되면 DISCALC로 재계산

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|-------------|
| MRP Run | MD01/MD02 | MD01N(MRP Live) 권장, Classic MRP도 가능 |
| MRP 목록 | MD05/MD06 | MRP Live는 생성 안 함 → MD04, Fiori MRP 앱 |
| 조달원 | Source List 중심 | 구매정보레코드로 자동 결정 가능, 자체 생산은 생산버전 필수 |
| 저장위치 MRP | 가능 | MRP Area로 대체 |
| 예측 | MP30 / SOP(MC87) | MP30 유지, 수요 계획은 SAP IBP 권장 방향 |

## 참고 자료

- **SAP 공식**: IMG → Production → Material Requirements Planning, S/4HANA Simplification List의 MRP 항목
- **T-codes**: MM01/MM02(자재), MD01N(계획), MD04(검증), OMIZ(MRP Area)
- **심화**: DISCALC(Low-level), MP30(Forecast), CM01(Capacity)
