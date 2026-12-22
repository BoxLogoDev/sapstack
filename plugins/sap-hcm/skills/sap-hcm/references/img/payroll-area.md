# 급여 영역 (Payroll Area) IMG 구성 가이드

## SPRO 경로

```
SPRO → Personnel Management → Payroll → Basic Settings → Payroll Area
```

## 필수 선행 구성

- [ ] 인사 영역 (Personnel Area) 정의 — T-code: SPRO
- [ ] 회사 코드 (Company Code) 설정 — T-code: OX02
- [ ] 기간 수정자(Period Modifier)와 급여 기간 생성 — SPRO에서 'Generate payroll periods' 활동 검색

## 구성 단계

### 1단계: 급여 영역 정의 (Payroll Area Definition)

```
SPRO에서 'Create payroll area' 활동 검색 (V_T549A)
- 급여 영역 코드: KR (예시, 2자리)
- 급여 영역명: Payroll Korea HQ
- Period Modifier: 급여 기간 달력 (예: 월급제)
- Date Modifier: 추가 날짜 규칙 (지급일 등, 선택)
```

급여 영역은 회사코드·통화를 갖지 않습니다. 같은 날짜에 같은 주기로 급여를 돌리는 직원의 묶음이며, 직원 배정은 Infotype 0001의 급여 영역 필드(기본값은 feature ABKRS, T-code: PE03)로 합니다.

#### Payroll Area 속성

```
- 급여 주기: Period Modifier에 연결된 Period Parameter가 결정
  * 월급(Monthly) — 한국 일반적
  * 주급·격주급 등은 별도 Period Modifier 사용

- 급여 기간: 'Generate payroll periods' 활동으로 T549Q에 생성

- 급여 드라이버: PC00_M41_CALC (Country Grouping 41)
```

### 2단계: 급여 제어 레코드 (Payroll Control Record)

```
T-code: PA03 - Payroll Control Record
```

#### 제어 레코드 항목과 상태

```
항목
- Payroll Area: KR (급여 영역마다 제어 레코드 1개)
- Payroll Period: 01 2024 (기간 번호 + 연도)
- Earliest Retro Accounting Period: 소급 계산이 가능한 가장 이른 기간

상태 (PA03 버튼)
- Release Payroll: 급여 실행 허용, 해당 직원 마스터의 현재·과거 변경 잠금
- Release for Correction: 오류 수정용으로 마스터 변경 허용
- Check Payroll Results: 결과 검토 중 변경 잠금
- Exit Payroll: 기간 확정

ECC와 S/4HANA(H4S4) 모두 같은 방식이며, 급여 드라이버는 SM36으로 예약할 수 있습니다.
```

#### 급여 실행 프로세스

```
단계 1: Test Run
- T-code: PC00_M41_CALC_SIMU
- Selection: Payroll Area KR, 해당 기간
- 결과를 저장하지 않는 시뮬레이션
- 결과: 급여 로그에서 지급·공제액 검증

단계 2: Production Run
- PA03에서 Release Payroll → PC00_M41_CALC 실행 (결과 저장)
- PC_PAYRESULT로 결과 확인, 오류는 Release for Correction 후 재실행
- 이상 없으면 PA03에서 Exit Payroll

단계 3: Post-Processing
- Remuneration Statement (PC00_M41_CEDT): 급여 명세서 생성
- Payroll Journal (PC00_M41_CLJN): 급여대장
- Data Transfer to Finance (PC00_M99_CIPE): GL에 전기
```

### 3단계: 임금 유형 (Wage Type) 구성

```
SPRO에서 'Assign Processing Classes to Wage Types' 활동 검색
테이블: T511 (입력 특성), T512Z (Infotype 허용), T512W (평가·처리 클래스·누계)
```

#### 임금 유형 구성 예시 (번호는 예시)

지급 임금 유형은 SAP 모델 임금 유형(M***)을 복사해 회사 번호로 만듭니다. 합계와 공제는 회사가 만드는 유형이 아니라 급여 스키마가 생성하는 기술 임금 유형(/***)입니다.

| Wage Type | 명칭 | 입력 Infotype | 비고 |
|-----------|------|----------|------|
| **1000** | 기본급 | 0008 | 매월 지급 |
| **1100** | 상여금 | 0015 | 지급 시기는 회사 규정 |
| **1200** | 연장·야간·휴일근로수당 | 2010 또는 시간 평가 결과 | 가산율은 근로기준법 기준 |
| **1300** | 고정 수당 (주택, 교통 등) | 0014 | 비과세 여부는 항목별 확인 |
| /1xx | 총액 등 누계 | — | 누계 클래스로 생성 |
| /3xx~/4xx | 사회보험·세금 | — | 한국 스키마가 계산 |
| /5xx | 순지급액, 이체액 | — | 스키마가 계산 |

한국 기술 임금 유형의 정확한 번호는 PC_PAYRESULT의 RT 테이블과 T512W에서 확인합니다.

### 4단계: 세금 및 사회보험 (Tax & Social Security)

```
SPRO의 Payroll 아래 한국 급여 노드에서 세금·사회보험 활동을 검색해 구성
요율·상한 갱신: SAP가 제공하는 HR 법정 변경(Support Package)과 고시를 대조
```

#### 한국 세금 계산 규칙

```
소득세
- 매월: 근로소득 간이세액표에 따라 원천징수 (부양가족 수 반영)
- 연말정산: 연간 총급여에서 근로소득공제·인적공제 등을 빼고 6~45% 누진세율 적용
- 근로소득공제: 총급여 구간별 차등

지방소득세
- 소득세의 10%
```

#### 4대보험 계산 규칙

아래 요율은 2026년 기준 참고값입니다. 매년 바뀌므로 해당 연도 고시로 확인하세요.

```
국민연금
- 9.5% (근로자 4.75% + 사용자 4.75%)
- 기준소득월액 상·하한 적용 (매년 7월 조정)

건강보험 + 장기요양
- 건강보험 7.19% (근로자·사용자 절반씩)
- 장기요양보험료 = 건강보험료 × 고시 비율 (절반씩)
- 보수월액에는 상여금도 포함, 다음 해 보수총액으로 정산

고용보험
- 실업급여 근로자 0.9% + 사용자 0.9%
- 고용안정·직업능력개발 사업분은 사용자만 부담 (규모별)

산재보험
- 전액 사용자 부담 (업종별 요율) — 근로자 급여에서 공제하지 않음

계산 순서:
  총지급액
  → 비과세 제외
  → 국민연금·건강보험·장기요양·고용보험 (각 기준 금액으로 산정)
  → 소득세 (간이세액표) → 지방소득세
  → 기타 공제
  → 실지급액
```

### 5단계: 급여 계산 스키마 (Payroll Schema)

```
T-code: PE01 (Payroll Schema Maintenance)
Schema: 한국 국가 스키마 (실행 T-code: PC00_M41_CALC)
```

#### 계산 흐름

```
Step 1: 총지급액 계산
  ├─ Infotype 0008 (기본급), 0014 (정기 지급), 0015 (일회성 지급)
  └─ 시간 데이터 (연장·야간·휴일근로)

Step 2: 사회보험 계산
  └─ 국민연금, 건강보험·장기요양, 고용보험 (산재보험은 회사 부담분만)

Step 3: 세금 계산
  └─ 소득세, 지방소득세

Step 4: 실지급액 계산
  └─ 총지급액 - 사회보험 - 세금 - 기타 공제

참고:
  - 상여금과 연장근로수당도 과세·보험료 부과 대상 (법정 비과세 항목만 제외)
```

### 6단계: 재무 전기 (Posting to Finance)

```
T-code: PC00_M99_CIPE (Create Posting Run, 관리: PCP0)
계정 결정: V_T52EL (임금유형 → Symbolic Account), OBYE·OBYG (Symbolic Account → G/L)
```

#### 급여 → GL 전기

```
Posting Run을 만들고 PCP0에서 릴리스·전기하면 FI 문서가 생성됩니다.

GL Account Mapping (개념):
- 지급 임금 유형 → 급여 비용 계정 (차변)
- 사회보험 근로자 공제분 → 예수금 (대변)
- 사회보험 사용자 부담분 → 비용 (차변) / 미지급금 (대변)
- 소득세·지방소득세 → 예수금 (대변)
- 실지급액 → 미지급급여 (대변)

Cost Center Assignment:
  Infotype 0001의 코스트 센터, 분할 시 Infotype 0027
```

## 구성 검증

```
T-code: PC_PAYRESULT - Payroll Results Display
- 선택: Employee (직원), Payroll Period
- 검증 사항:
  1. 총지급액 = 기본급 + 수당 + 상여
  2. 공제 합계 = 사회보험 근로자분 + 세금 + 기타 공제
  3. Net = Gross - Deduction
  4. Bank Transfer Amount = Net (집계)

T-code: PC00_M41_CEDT - Remuneration Statement
- 각 직원별 급여 명세서
- Print: 개인 수령용 + 회사 기록용

T-code: PC00_M41_CLJN - Payroll Journal
- 월간 급여 통계
  * Total Employees: 명
  * Total Gross: KRW
  * Total Tax: KRW
  * Total Pension: KRW

T-code: FS10N - G/L Account Balance
- 급여 비용 계정 검증
- 월간 급여 총액과 FI 기록이 일치하는지 확인
```

## 주의사항

### 공통 실수

1. **Bonus와 Regular Salary 혼동**
   - 문제: 기본급 임금 유형에 보너스를 포함하면 매월 과다 지급
   - 해결: 별도 임금 유형(Infotype 0015)으로 처리

2. **4대보험 Ceiling 미적용**
   - 예: 국민연금 기준소득월액 상한 미적용 시 과다 공제
   - 확인: PC_PAYRESULT에서 국민연금 기준 금액과 공제액 확인

3. **세금과 보험 납부 지연**
   - 급여 계산 → FI 전기 시간 간격으로 인한 오류
   - 해결: 급여 확정 직후 PC00_M99_CIPE를 실행하도록 마감 일정에 반영

4. **Infotype 0008 대 0014 기간 불일치**
   - 예: 0008 (기본급) 2024-01-01~12-31, 0014 (고정 수당) 2024-06-01~12-31
   - 결과: 1~5월 기본급만 계산, 수당 0
   - 확인: PA20에서 모든 급여 Infotype 유효 기간 겹침 확인

### ECC 특정 주의사항

- 급여 롤백: PU01 (Delete Current Payroll Result)로 최근 결과 삭제 (FI 전기 전에만)
- 월간 반복: Simulation → PA03 Release → 실행 → PA03 Exit
- 공제 오류 시: PA03 Release for Correction → 원인 Infotype 수정 → 재계산

### S/4HANA 특정 주의사항

- 급여 엔진: 기존 스키마·PCR·드라이버(PC00_M41_CALC) 그대로 사용
- 재무 전기: S/4HANA에서도 PC00_M99_CIPE → PCP0 절차 유지 (자동 즉시 전기 아님)

---

**연관 문서**: [인사 관리](personnel-administration.md) | [근태 관리](time-management.md) | [재무 연동](../finance-integration.md)
