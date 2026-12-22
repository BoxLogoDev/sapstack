# 용량계획(Capacity Planning) IMG 구성 가이드

## SPRO 경로
`SPRO → Production → Capacity Requirements Planning` / `SPRO → Production → Basic Data → Work Center`

Primary T-codes: **CR01** (Work Center 정의), **SCAL** (공장 달력), **CM01** (부하 조회), **CM25** (Capacity Leveling)

## 필수 선행 구성
- [ ] 플랜트 (OX10)
- [ ] 원가센터(KS01)와 액티비티 유형(KL01) — CO (Controlling)
- [ ] 공장 달력 (SCAL)

> 아래 작업장, 시간, 수량은 모두 예시입니다.

## 핵심 개념: Work Center와 Capacity

```
Work Center (작업장): 공정이 수행되는 기계·사람·라인의 단위
└─ Capacity (용량): 작업장에 하나 이상 연결 (예: 001 Machine, 002 Labor)
   Available Capacity = 순 작업시간 × 개별 용량 수 × 가동률(Utilization)
   예: 480분 × 2대 × 90% = 864분/일
```

Work Center Category(예: 0001 Machine)는 작업장의 종류이고, Capacity Category(예: 001 Machine, 002 Labor)는 용량의 종류입니다. 서로 다른 필드입니다.

## 구성 단계

### 1단계: Work Center 정의 (CR01)

T-code: **CR01** (Create Work Center)

| 탭 | 주요 설정 |
|---|---|
| Basic Data | 작업장 범주, 책임자, Usage, Standard Value Key |
| Default Values | Control Key, 임금 데이터 기본값 |
| Capacities | Capacity Category, 용량 헤더(교대·대수·가동률), Setup/Processing 용량 산식 |
| Scheduling | 일정 기준 용량, Setup/Processing/Teardown 시간 산식, 대기시간(Queue) |
| Costing | 원가센터, 액티비티 유형, 원가 산식 |

용량 헤더에서 "Relevant to finite scheduling"을 켜야 유한 배정(Leveling) 때 용량 한도를 지킵니다. 허용 과부하율(Overload)도 여기서 지정합니다.

작업 단가는 작업장에 넣지 않습니다. 원가센터·액티비티 유형별 단가를 **KP26**에서 계획하고, Setup 시간은 라우팅 공정의 표준값으로 입력합니다.

#### CR01 상세 설정 — Capacity Category 002 (Labor)

```
WC-102 (수작업 조립)
├─ 개별 용량 수: 5명
├─ 1교대 480분 × 5명 = 2,400분/일
└─ 가동률 85% → 가용 2,040분/일
```

#### CR01 상세 설정 — 외부 공정

외부 공정은 외부 가공 Control Key(PP02)로 처리합니다. 공급업체·가격·계획 납기는 라우팅 공정의 외부 공정 데이터나 구매정보레코드에서 오고, 일정은 표준값 대신 계획 납기로 계산합니다. 외부 작업장에 용량을 등록할 필요는 없습니다.

### 2단계: 작업 달력(Working Calendar)과 Shift 정의 (SCAL, CR02)

- **SCAL** (Factory Calendar): 근무일과 휴일. 한국 플랜트는 음력 공휴일·대체공휴일이 해마다 바뀌므로 매년 휴일 달력 갱신
- Shift: SPRO 활동 "Define Shift Sequences"에서 교대 정의·교대 순서를 만들고, **CR02** → Capacities → 용량 헤더의 Interval에 지정

#### 달력의 Shift 계산

```
WC-102를 2교대로 운영 (교대마다 5명)
├─ 하루: 480분 × 2교대 × 5명 = 4,800분
├─ 가동률 85% → 4,080분/일
└─ 주 5일 → 20,400분/주
```

### 3단계: Capacity Planning 실행 (CM01)

T-code: **CM01** (Capacity Planning, Work Center Load)

| 주 | 소요 용량 | 가용 용량 | 부하율 |
|---|---|---|---|
| W1 | 16,320분 | 20,400분 | 80% |
| W2 | 24,480분 | 20,400분 | 120% (과부하 4,080분) |

과부하 작업장만 볼 때는 **CM05**를 씁니다. 소요 용량은 오더와 (리드타임 일정계획을 수행한) 계획오더에서 옵니다. MRP에서 기본 일자만 계산하면 계획오더의 용량 소요가 만들어지지 않습니다.

### 4단계: Capacity Leveling (CM25)

T-code: **CM25** (Capacity Leveling)

CM25는 과부하를 자동으로 없애는 기능이 아닙니다. 계획자가 계획 테이블에서 공정을 배정(Dispatch)하고, 시스템은 전략 프로파일에 따라 빈 용량을 찾습니다.

1. 전체 프로파일(Overall Profile) 선택 후 작업장·기간 조회
2. 미배정 공정을 선택해 Dispatch (유한 배정이면 가용 시간대로 이동)
3. 해결되지 않으면 대체 작업장, 교대 추가, 납기 조정, 외주 검토
4. 저장하면 오더 공정 일자가 갱신됨

백그라운드 배정은 CM40을 사용합니다.

## 구성 검증

### 검증 1: CR03에서 Work Center 확인
용량 헤더의 대수·가동률·교대, 산식, 원가센터 배정 확인. 산식 테스트 기능으로 시간 계산 확인

### 검증 2: SCAL과 CR03에서 달력과 Shift 확인
공장 달력의 휴일과 용량 Interval의 교대 순서 확인

### 검증 3: CM01로 용량 분석
작업장·기간별 부하율이 수기 계산과 맞는지 확인

### 검증 4: CM25로 Leveling 실행
테스트 오더의 공정을 Dispatch하고 일자와 상태 변화를 확인

### 검증 5: 생산오더로 Capacity 영향 확인 (CO01)
```
TEST-PD-001 100 EA
├─ Op 10 (WC-101): 10분 × 100 = 1,000분 → 864분/일 기준 약 1.2일
├─ Op 20 (WC-102): 30분 × 100 = 3,000분 → 2,040분/일(1교대) 기준 약 1.5일
└─ 용량 가용성 검사는 OPJK 설정과 전체 프로파일에 따름
```

## 주의사항

### 1. Work Center 용량 과다 설정 → 비현실적 계획
**문제**: 가동률 100%로 설정 → 고장·휴식 시간이 반영되지 않음
**해결**: 실적 가동률로 설정하고 주기적으로 갱신

### 2. Shift 달력 미정의 → Scheduling 오류
**문제**: 2교대 작업장이 1교대로 계산되어 일정이 길어짐
**해결**: CR02 → Capacities → Interval에 교대 순서 지정

### 3. Setup Time 과소 평가 → 실제 용량 부족
**문제**: 라우팅 공정의 Setup 표준값 = 0
**해결**: 실측 Setup 시간을 CA02에서 입력하고, 산식이 Setup을 포함하는지 확인

### 4. Bottleneck 관리 누락 → 계획 순서 오류
**문제**: 병목 작업장을 구분하지 않고 전 작업장을 같은 기준으로 배정
**해결**: 병목 작업장을 별도 용량 계획자 그룹으로 관리하고 먼저 Leveling (PP/DS는 병목 자원 지정 가능)

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|-------------|
| Work Center | CR01 | CR01 + Fiori 앱 |
| 부하 조회 | CM01, CM05 등 | 동일 + Fiori 작업장 용량 앱 |
| Leveling | CM21, CM25 등 | 동일 + Embedded PP/DS (라이선스·활성화 확인) |
| 중장기 시뮬레이션 | Long-Term Planning | pMRP (Predictive Material and Resource Planning) |

## 참고 자료

- **SAP 공식**: IMG → Production → Capacity Requirements Planning
- **T-codes**: CR01(Work Center), SCAL(Calendar), CM01(분석), CM25(Leveling)
- **심화**: CA01(Routing에서 시간)
