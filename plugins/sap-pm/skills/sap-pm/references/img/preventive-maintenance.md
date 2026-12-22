# 예방보전(Preventive Maintenance) IMG 구성 가이드

## SPRO 경로

SPRO 'Plant Maintenance and Customer Service' 영역에서 아래 활동 제목을 검색합니다.

| 활동 제목 | T-code |
|----------|--------|
| Configure Maintenance Strategies | IP11 (조회 IP12, 패키지 순서 IP13) |
| Set Maintenance Plan Categories | |
| Define Number Ranges for Maintenance Plans | |
| Define Number Ranges for Equipment Task Lists | |
| Define Default Order Types for Maintenance Items | |

응용 메뉴에서 하는 작업: 작업목록 IA01(설비)·IA05(일반), 측정점 IK01, 보전계획 IP41·IP42·IP43, 스케줄링 IP10·IP30.

## 필수 선행 구성
- [ ] Equipment 및 Functional Location 마스터 생성 (IE01, IL01)
- [ ] Equipment Cost Center 할당 완료
- [ ] Maintenance Order Types 정의 완료 (OIOA)
- [ ] Number Ranges 설정 (Maintenance Plan, Task List)
- [ ] 보전팀 Work Center 정의
## 구성 단계

### 1단계: 보전패키지 정의 (IP11)

**T-code: IP11** (Change Maintenance Strategies → 전략 선택 → Packages)

보전패키지는 설비의 수명 주기 상 주요 서비스 포인트를 정의합니다. SAP에서는 별도 트랜잭션이 아니라 보전전략 안에서 정의합니다.

패키지는 **주기**만 가집니다. 작업 내용, 부품, 비용은 작업목록의 작업에 넣고, 작업을 패키지에 할당합니다.

#### 예시 1: 회전기계 (모터, 펌프) 패키지 — 전략의 스케줄링 지표는 활동(카운터)

| 패키지 번호 | 주기 | 텍스트 | 할당할 작업 (작업목록) |
|-----------|------|------|---------|
| 1 | 500 H | 500시간 점검 | 오일 교체, 필터 청소 |
| 2 | 1000 H | 1000시간 점검 | 축 정렬 확인, 베어링 점검 |
| 3 | 4000 H | 4000시간 점검 | 분해 점검 |

#### 예시 2: 프레스기계 패키지 — 스케줄링 지표는 시간

| 패키지 번호 | 주기 | 텍스트 | 할당할 작업 (작업목록) |
|-----------|------|------|---------|
| 1 | 1 WK | 주간 점검 | 유압호스 점검, 청소 |
| 2 | 1 MON | 월간 점검 | 진동 측정 |
| 3 | 12 MON | 연간 점검 | 안전 장치 시험 |

한 전략의 모든 주기는 같은 차원(시간 또는 같은 카운터 단위)이어야 합니다. 계층(hierarchy)을 주면 같은 날 겹칠 때 상위 패키지만 실행하게 할 수 있습니다.

### 2단계: 보전전략 정의 (IP11)

**T-code: IP11** (Change Maintenance Strategies, 조회: IP12)

전략은 패키지의 묶음입니다. 보전계획(IP42)이 전략을 참조합니다.

#### 전략 유형 1: Time-based (시간 기반)

스케줄링 지표: 시간(Time), 시간 - 기준일(Time - key date), 시간 - 공장 달력(Time - factory calendar)

```
Maintenance Strategy = PRESS (예시)
├── Package 1: 1 WK
├── Package 2: 1 MON
└── Package 3: 12 MON
```

- 매월 같은 날짜에 하려면 "기준일" 지표를 씁니다
- 시각(예: 08:00)은 전략에서 지정하지 않습니다

#### 전략 유형 2: Performance-based (활동 기반)

스케줄링 지표: 활동(Activity). 설비의 카운터와 연간 예상량으로 계획일을 계산합니다.

```
Maintenance Strategy = MOTOR (예시)
├── Package 1: 500 H
├── Package 2: 1000 H
└── Package 3: 4000 H
```

#### 전략 유형 3: Multiple Counter (다중 카운터 기반)

전략이 아니라 별도 계획 유형입니다 (IP43). 차원이 다른 주기를 함께 씁니다:

```
Multiple Counter Plan (예시)
├── Cycle 1: 500 H (운전 시간)
├── Cycle 2: 10,000 사이클
└── Cycle 3: 6 MON

연결: OR = 먼저 도달하는 주기에 실행, AND = 모두 도달해야 실행
```

### 3단계: 작업목록(Job List) 생성 (IA01/IA05)

**T-code: IA01** (Equipment Task List) 또는 **IA05** (General Task List)

작업목록은 보전전략의 세부 작업 단계를 정의합니다.

#### 예시: 모터 500시간 점검 작업목록

| 작업 | 내용 | Work Center | 작업 시간 | 패키지 |
|-----|----------------|-------------|------|------|
| 0010 | 육안 점검 | MECH | 0.5 H | 1 |
| 0020 | 오일 교체 | MECH | 1.5 H | 1 |
| 0030 | 필터 청소 | MECH | 1.0 H | 1 |
| 0040 | 베어링 점검 | MECH | 1.0 H | 2 |

**IA01 주요 항목**:

| 항목 | 설명 |
|------|----|
| Equipment | 작업목록이 속한 설비 (IA01). IA05 일반 작업목록은 그룹 번호로 관리 |
| Key date | 유효 시작일 |
| Usage / Status | 사용 용도와 상태(릴리스됨이어야 계획에서 사용) |
| Maintenance strategy | 전략 계획에 쓰려면 계획과 같은 전략 입력 |
| Operations | 제어 키, 작업장, 작업량, 기간 |
| Components | 작업별 부품과 수량 |
| Maint. packages | 작업별 패키지 할당 |

비용은 작업목록에 직접 넣지 않습니다. 작업장 단가와 부품 가격으로 계산됩니다.

### 4단계: 보전계획 생성 (IP42 — Strategy-Controlled Plan)

**T-code: IP42** (전략 기반) 또는 **IP41** (단일 주기)

Equipment 또는 Functional Location에 보전전략을 적용합니다.

#### 예시: 설비에 보전계획 적용

| 항목 | 값 (예시) | 비고 |
|------|----|------|
| Maintenance Strategy | MOTOR | IP42에서 필수 |
| Maintenance Item: Equipment | 프레스 메인 모터 | 참조 객체 |
| Maintenance Item: Order Type | PM01 | 호출 시 생성할 오더유형 |
| Maintenance Item: Task List | 3단계의 작업목록 | 계획과 같은 전략이어야 함 |
| Counter | 운전 시간 카운터 | 활동 기반 전략일 때 |
| Cycle start / Start counter reading | 시작일 / 시작 카운터 값 | IP10에서 Start 할 때 입력 |

계획을 저장해도 일정은 생기지 않습니다. IP10에서 최초 스케줄링(Start)을 해야 호출이 만들어집니다.

### 5단계: 스케줄링 파라미터 (Scheduling Parameters)

**T-code: IP02** (Change Maintenance Plan → Scheduling Parameters)

| 파라미터 | 설명 |
|---------|------|
| Call horizon (호출 기간) | 주기의 몇 %(또는 며칠)가 지난 시점에 오더를 만들지. 0%면 바로, 100%면 계획일에 호출 |
| Scheduling period (스케줄링 기간) | 앞으로 얼마 동안의 호출을 미리 계산할지. 장기 계획 조회에 사용 |
| Shift factor late / early completion | 늦게 / 일찍 완료했을 때 차이의 몇 %를 다음 계획일에 반영할지 (0~100%) |
| Tolerance (+) / (−) | 다음 일정에 영향을 주지 않는 지연 / 조기 완료 폭 (최소 주기에 대한 %) |
| Cycle modification factor | 주기 배수. 2면 주기가 두 배로 길어짐 |
| Completion requirement | 앞 호출이 완료돼야 다음 호출 생성 |

**예시** (3개월 주기, 오더를 약 3주 전에 만들고 싶을 때):
```
Call horizon          = 75 %   (약 68일째에 호출)
Scheduling period     = 365 일
Tolerance (+) / (−)   = 10 % / 10 %
Shift factor late     = 100 %  (완료일 기준으로 다음 일정 이동)
```

전략 계획에서는 IP11의 값이 제안되고 계획에서 바꿀 수 있습니다.

### 6단계: 기한 모니터링 (IP30 — Deadline Monitoring)

**T-code: IP30** (스케줄링 실행), **IP19** (Maintenance Scheduling Overview, 목록은 IP24)

IP30이 도래한 호출을 스케줄링해 오더를 생성하고, IP19/IP24로 계획 현황을 봅니다.

#### IP24 스케줄링 현황

- 선택: 계획 플랜트, 설비/기능위치, 계획일 범위
- 결과: 계획별 계획일, 호출일, 완료일, 호출 상태

조치 (운영 기준 예시):
- 호출일 도래: IP30 정기 실행으로 오더 생성
- 계획일 경과·미완료: 원인 확인 후 오더 우선순위 상향
- 더 이상 필요 없는 호출: IP10에서 Skip

**오더 자동 생성 규칙**:
```
Maintenance Item (IP04/IP05) + 스케줄링 파라미터:
├── Order Type: 보전품목에 지정
├── Basic Start Date: 계획일 기준
└── 즉시 릴리스: 오더유형 설정(OIOA)에서 관리
   └─→ 검토가 필요하면 끄고 수동 릴리스
```

## 구성 검증

**T-code: IP24** (Scheduling Overview List)

```
검증 체크리스트:

1. IP03: 계획의 전략, 보전품목(설비, 오더유형, 작업목록) 확인
2. IP10: Start → 저장 → Scheduled Calls 탭에서 계획일과 호출일 확인
3. IP30: 해당 계획으로 실행 → 호출일이 지난 건의 오더 생성 확인
4. IW33: 생성된 오더에 해당 패키지의 작업만 들어왔는지 확인
```

## 주의사항

### 1. Call Horizon을 기간(일)으로 오해
- 보통 주기에 대한 **비율**로 입력합니다. 주기 1년 계획에 90%면 약 36일 전에 호출됩니다
✅ **권장**: 부품 조달과 외주 계약에 걸리는 기간에서 거꾸로 계산

### 2. 보전전략 변경 시 기존 계획 미 업데이트
❌ **하지 말 것**: IP11만 수정하고 기존 계획의 일정은 그대로 두기
✅ **권장**: 변경 후 IP10에서 재스케줄링하고 IP24에서 새 일정 확인

### 3. Tolerance와 완료 기한 혼동
Tolerance는 "완료를 인정하는 기간"이 아니라 **다음 계획일을 이동시키지 않는 편차**입니다. 법정 검사 기한 관리에는 쓰지 말고 통보·오더의 희망 종료일로 관리합니다

### 4. Counter-based 카운터 미 등록
❌ **하지 말 것**: Counter-based 계획(IP41/IP43)만 만들고 Counter 값 미입력
✅ **권장**: 정기적으로 T-code: IK11 (Measurement Document)로 카운터 값 업데이트

**설정**:
```
IK01 → 설비에 측정점을 카운터로 생성 (단위 H, 연간 예상량 입력)
IK11 → 카운터 값 입력 (예: 12450 H, 주 1회)
IP30 → 새 값으로 계획일 재계산
```

### 5. 연간 예상량 오류 (3교대 운영)
교대 수에 따른 조정은 Shift factor가 아니라 카운터의 **연간 예상량(estimated annual performance)** 으로 합니다.

**계산 예**:
- 1일 8시간 × 250일 = 2,000 H/년
- 1일 24시간 × 250일 = 6,000 H/년

### 6. 한국 현장: 예비부품 미 연계
✅ **권장**: 작업목록의 작업에 부품을 할당

- 재고 부품: 오더 생성 시 예약 → 자재 마스터의 MRP 설정에 따라 보충
- 비재고 부품: 오더에서 구매요청 자동 생성 (시점은 오더유형 설정)

## S/4 HANA 신기능

- IP10, IP30, IP41~IP43은 S/4HANA on-premise에서도 그대로 사용
- 예측 보전과 상태 모니터링: 별도 제품 (SAP Asset Performance Management)
- 모바일 작업 실행: SAP Service and Asset Manager (별도 라이선스)

## 다음 단계
- 통보 카탈로그 정의 — `notification-catalog.md` 참조
- 외주 보전 관리 (Contractor Orders) — Advanced Topic
- 보전 이력 분석 및 RCA (Root Cause Analysis) — 고급 실무
