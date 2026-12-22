# 근태 관리 (Time Management) IMG 구성 가이드

## SPRO 경로

```
SPRO → Personnel Management → Time Management
```

## 필수 선행 구성

- [ ] 인사 영역 (Personnel Area) 정의 — T-code: SPRO
- [ ] 직원 기본정보 (Infotype 0000~0002) 입력 — T-code: PA30
- [ ] 근무 일정 (Work Schedule Rule) 준비

## 구성 단계

### 1단계: 근무 일정 규칙 (Work Schedule Rules)

```
SPRO → Time Management → Work Schedules
```

#### 기본 근무 일정 설정 (Daily Work Schedule)

```
표준 5일제 (Monday ~ Friday)
- Daily Work Schedule: D001 (예시)
- 이름: Standard 40-Hour Week (Korea)
- 근무 시간: 월~금 08:00 ~ 17:00 (점심 1시간)
  * 실제 근무: 1일 8시간, 주 40시간 (근로기준법 기준근로시간)

설정:
- Work Days: MO, TU, WE, TH, FR
- Holiday: SA, SU (토일 휴무)
- Work Start Time: 08:00
- Work End Time: 17:00
- Break Time: 12:00 ~ 13:00 (1시간)
- Actual Work Time: 8시간
```

#### 3교대 근무 일정 (3-Shift)

```
일부 제조업, 콜센터 등 적용

근무 형태:
1. Day Shift (주간조)
   - 07:00 ~ 16:00 (break 1시간)
   - Actual: 8시간

2. Evening Shift (저녁조)
   - 16:00 ~ 01:00 (break 1시간, 자정 경과)
   - Actual: 8시간
   - 22:00 이후 3시간은 야간근로 가산

3. Night Shift (야간조)
   - 01:00 ~ 10:00 (break 1시간)
   - Actual: 8시간
   - 01:00 ~ 06:00은 야간근로 가산

설정:
- Daily Work Schedule ID: S001, S002, S003
- Period Work Schedule: 3SHF (최대 4자리, 1주 이상 주기)
  * 주기 안의 각 날짜에 S001~S003 또는 휴무(OFF) 지정
  * 주 1회 이상 휴무일 포함

가산수당 (근로기준법, 상시 5인 이상 사업장):
- 야간근로 (22:00 ~ 06:00): 통상임금의 50% 가산
- 연장근로: 50% 가산, 야간과 겹치면 각각 가산
- 휴일근로: 8시간 이내 50%, 8시간 초과분 100% 가산
- 시간당 통상임금: 월 통상임금 ÷ 209시간 (주 40시간, 유급 주휴 포함)
```

#### 기간별 근무 일정 (Period Work Schedule)

```
SPRO → Period Work Schedules 정의, T-code: PT01 (월별 근무 일정 생성)

정의:
- Period Work Schedule: KR40 (예시, 최대 4자리)
- 주기: 월~금 D001, 토·일 OFF
- Work Schedule Rule (V_T508A): Period Work Schedule + 공휴일 달력 + 기준일을 연결
- PT01: Work Schedule Rule별로 월별 근무 일정 생성

공휴일은 근무 일정에 직접 넣지 않고 공휴일 달력(SCAL)에서 관리합니다.

한국 공휴일 (2024 기준):
- 신정: 01-01
- 설날: 02-09 ~ 02-12 (02-12는 대체공휴일)
- 삼일절: 03-01
- 어린이날: 05-05 (05-06 대체공휴일)
- 부처님오신날: 05-15
- 현충일: 06-06
- 광복절: 08-15
- 추석: 09-16 ~ 09-18 (전후일 포함)
- 개천절: 10-03
- 한글날: 10-09
- 성탄절: 12-25
```

### 2단계: 휴가 및 결근 유형 (Absence Types)

```
SPRO에서 'Define Absence Types' 활동 검색 (T554S)
```

#### 휴가 유형 정의

| Absence Code | 명칭 | 근로기준법 | 급여 | 비고 |
|--------------|------|----------|------|------|
| **0100** | Annual Leave (연차) | 유급 | 100% | 1년간 80% 이상 출근 시 15일 |
| **0110** | Half-Day Leave (반차) | 유급 | 100% | 오전/오후 선택 |
| **0120** | Sick Leave (병가) | 규정 없음 | 회사 규정 | 업무상 재해는 산재보험 휴업급여 대상 |
| **0130** | Emergency Leave (긴급휴가) | 규정 없음 | 회사 규정 | 화재, 재해 등 |
| **0300** | Family Event (경조사) | 규정 없음 | 회사 규정 | 일수는 취업규칙 |
| **0400** | Maternity (출산전후휴가) | 의무 | 최초 60일 유급 | 90일 (출산 후 45일 이상), 다태아 120일 |
| **0410** | Parental Leave (육아휴직) | 의무 (남녀고용평등법) | 무급 | 1년 (요건 충족 시 1년 6개월), 고용보험 급여 |
| **0420** | Paternity (배우자 출산휴가) | 의무 (남녀고용평등법) | 유급 | 20일 |
| **0500** | Unpaid Leave (무급휴가) | 규정 없음 | 0% | 회사 허가 필요 |
| **0600** | Training (교육) | 규정 없음 | 100% | 회사 공식 교육은 근무(Attendance)로 처리하기도 함 |
| **0700** | Absent (결근) | 무급 | 0% | 정당한 사유 없음 |

코드는 예시(4자리)입니다. 법정 일수는 개정되므로 적용 시점의 법령을 확인하세요.

#### Absence Type 설정 예시

```
Absence Type 0100 (Annual Leave)
- 최소/최대 기간, 반일 허용 여부
- 근무일 계산 규칙 (Counting Rule)과 Absence Quota 차감 연결
- 급여 평가 규칙: 유급 100%

- 근로기준법 연차 규칙:
  * 1년 미만: 1개월 개근 시 1일 (최대 11일)
  * 1년간 80% 이상 출근: 15일
  * 발생 후 1년간 사용하지 않으면 소멸, 미사용분은 수당 지급
    (적법한 연차 사용 촉진을 한 경우 지급 의무 면제)
```

### 3단계: 근무 시간 할당 (Time Quota)

```
SPRO에서 'Define Absence Quota Types' 활동 검색
```

#### 연차 발생 규칙 (Annual Leave Accrual)

```
근로기준법 기준:
- 1년 미만: 1개월 개근마다 1일 (최대 11일)
- 1년 이상: 15일 (전년 80% 이상 출근)
- 3년 이상: 최초 1년을 초과하는 매 2년마다 +1일 (최대 25일)

SAP Absence Quota Type:
- Code: 숫자 2자리 (예: 10 연차)
- Time Unit: Day (일)
- 생성 방식: RPTQTA00 (PT_QTA00), 시간 평가(PT60) 또는 수동 입력
- 기본 권리(Base Entitlement): 근속 구간별 일수
- 차감 기간(Deduction From / To): 발생 후 1년

예시 (2024-01-01 입사, 개근):
- 2024년: 매월 1일씩 최대 11일 발생
- 2025-01-01: 15일 발생
- 2026-01-01: 15일 발생
- 2027-01-01: 16일 발생 (만 3년)
- 각 발생분은 차감 기간이 끝나면 소멸, 미사용수당은 별도 정산

이월:
- 법정 이월 제도는 없음. 노사 합의나 회사 규정으로 이월하면 차감 기간을 연장
```

#### 휴가 풀 관리

```
T-code: PT50 - Quota Overview (시간 할당 잔액)
- 직원 선택 → Quota Type → 잔액 조회
- 표시:
  * Entitlement: 발생량
  * Used: 사용량 (연차 신청)
  * Available: 사용 가능량 (잔액)
  * Deduction Period: 사용 가능 기간
```

### 4단계: 근태 모니터링 (Attendance Monitoring)

```
T-code: PT60 (Time Evaluation) 또는 PA51 (Display Time Data)
```

#### 근로시간 추적

```
- Arrival Time: 실제 출근 시간 (RFID, 지문 인식 등)
- Departure Time: 실제 퇴근 시간
- Actual Hours: 실제 근무 시간
- Expected Hours: 예정 근무 시간 (근무 일정)
- Variance: 차이 (양수 = 초과근무, 음수 = 부족)

초과근무 추적:
- 경고 기준은 회사가 정함 (예: 주 연장 10시간)
- 주 연장근로 12시간이 법정 한도

52시간 제한 모니터링 (근로기준법 개정):
- 주 근무시간: 40시간 (통상) + 12시간 (초과근무) = 52시간 상한
- 월 합계가 아니라 주 단위로 판정 (유연근무제는 별도 기준)
- 초과 시 경고 및 관리자 승인

T-code: PT_BAL00 (Cumulated Time Evaluation Results) → 초과근무 분석
  또는 회사가 개발한 리포트
```

### 5단계: CATS (Cross-Application Time Sheet)

```
T-code: CAT2 - Integrated Time Recording
```

#### CATS 용도

```
- 프로젝트/비용 센터별 시간 기록
- 간접비 배분 (예: HR 부서 직원의 프로젝트별 근무시간)
- 다중 비용센터 근무 직원의 시간 할당

예시:
2024-01-15:
  ├─ Project A: 4시간 (CC: 2000, Project: 1001)
  ├─ Project B: 2시간 (CC: 2000, Project: 1002)
  ├─ HR Administration: 2시간 (CC: 3000)
  └─ Total: 8시간

CO 전기 (CAT7, 액티비티 배분):
  ├─ 수신: Project A 4시간, Project B 2시간, CC 3000 2시간
  └─ 송신: 직원의 소속 코스트 센터 (시간 × 액티비티 단가)
```

#### CATS 구성

```
SPRO에서 'Set Up Data Entry Profiles' 활동 검색
- Data Entry Profile별 설정: 입력 기간, 승인 필요 여부, 입력 필드
- 전송: CAT7 (CO), CAT6 (HR), CAT5 (PS), CAT9 (PM/CS), CATA (전체)
```

## 구성 검증

```
T-code: PA51 (Display Time Data)
- 직원 선택 → Infotype 2001 (Absences), 2002 (Attendances), 2011 (Time Events)
- 출퇴근 시간, 근무시간 정확성 확인

T-code: PT50 (Quota Overview)
- 전체 직원의 연차 잔액 조회
- 연차 사용 촉진 일정에 맞춰 미사용 잔액 점검

T-code: PT_BAL00 (Cumulated Time Evaluation Results)
- 월간 초과근무 시간 집계
- 시간 유형별 누계 확인

T-code: CAT2 (Time Sheet)
- 프로젝트별 시간 입력 현황
- 직원별 입력 시간과 예정 근무 시간 비교
```

## 주의사항

### 공통 실수

1. **Period Work Schedule과 Daily Work Schedule 불일치**
   - 예: Period에서 금요일을 휴무로 정했는데 근무용 Daily Work Schedule을 지정
   - 결과: 급여 계산 시 혼동
   - 해결: SPRO의 Period Work Schedule에서 Daily 참조일 수정 후 PT01로 재생성

2. **연차 발생 규칙 미적용**
   - 예: 입사 1년 미만 직원의 월 1일 발생이 누락됨
   - 해결: Absence Quota의 기본 권리(Base Entitlement) 규칙에서 근속 구간과 입사일 기준 설정

3. **초과근무와 야근수당 이중 계산**
   - 예: 시간 평가에서 가산율을 반영한 뒤 임금 유형 평가(T512W)에서 또 적용
   - 결과: 수당 과다 지급
   - 확인: 연장근로 임금 유형의 평가 규칙에서 중복 제거

4. **52시간 제한 모니터링 누락**
   - 문제: 주간 52시간 초과 직원 파악 못 함
   - 해결: 시간 평가 PCR의 경고 메시지 또는 주간 집계 리포트를 별도 개발

### ECC 특정 주의사항

- 근태 입력 → PA 저장: 휴가는 Infotype 2001, 근무는 2002에 저장 (수동 확인)
- 근태 기록 수정 후 급여 재계산 필요

### S/4HANA 특정 주의사항

- 근무 일정·시간 평가(PT60)·CATS 구성은 H4S4에서도 유지
- 직원 셀프서비스는 Fiori 앱(휴가 신청 등)으로 제공, 사용 가능한 앱은 릴리스별로 Fiori Apps Library에서 확인

---

**연관 문서**: [인사 관리](personnel-administration.md) | [급여 영역](payroll-area.md) | [조직 관리](organizational-management.md)
