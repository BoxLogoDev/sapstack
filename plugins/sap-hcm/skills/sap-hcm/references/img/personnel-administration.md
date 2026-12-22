# 인사 관리 (Personnel Administration) IMG 구성 가이드

## SPRO 경로

```
SPRO → Personnel Management → Personnel Administration
```

## 필수 선행 구성

- [ ] 조직 관리 (Organizational Management) 완료 — T-code: PPOCE
- [ ] 급여 영역 (Payroll Area) 정의 — SPRO (V_T549A), 제어 레코드는 T-code: PA03
- [ ] Country Grouping = 41 (한국) 설정

## 구성 단계

### 1단계: 조직 데이터 (Enterprise Structure)

**SPRO → Enterprise Structure / Personnel Administration → Organizational Data**

#### 1-1. 회사코드 (Company Code) 매핑
```
SPRO에서 'Assignment of Personnel Area to Company Code' 활동 검색
- 회사코드: 0001 (본사)
- 지역: Korea, Seoul
- Currency: KRW
```

#### 1-2. 인사 영역 (Personnel Area) 정의
```
SPRO에서 'Personnel Areas' 활동 검색
- 인사영역: 1000 (예시, 4자리)
- 인사영역명: Head Office (서울 본사)
- 회사코드: 인사영역마다 회사코드 1개에 배정

인사영역과 급여영역은 별개입니다 (ECC·S/4 동일). 급여영역 기본값은 feature ABKRS(PE03)로 결정합니다.
```

#### 1-3. 인사 부영역 (Personnel Subarea) 정의
```
SPRO에서 'Personnel Subareas' 활동 검색
- 부영역: 0001 (본사 사무직) — 예시, 4자리
- 부영역: 0002 (공장 생산직)

부영역별 그룹핑으로 근무 일정, 공휴일 달력, 휴가 유형, 임금 유형 허용을 나눕니다.
정사원·계약직 구분은 아래 직원 그룹/하위 그룹으로 합니다.
```

#### 1-4. 직원 그룹/하위 그룹 (Employee Group/Subgroup)
```
SPRO에서 'Assign employee subgroup to employee group' 활동 검색
- 직원 그룹 (PERSG): 1 (재직), 2 (퇴직자) — 예시
- 직원 하위 그룹 (PERSK):
  - 10: 정사원 (Regular)
  - 11: 기술직 (Specialist)
  - 20: 계약직 (Contract)
  - 30: 퇴직자 (Pensioner)

하위 그룹별 그룹핑으로 급여 계산 규칙과 근무 일정 그룹을 연결
```

### 2단계: Infotype 구성

Infotype = 직원 정보의 논리적 그룹 (인사 마스터는 0000~0999)

#### 필수 Infotype 설정

| Infotype | 명칭 | 용도 | 필수 | 주기 |
|----------|------|------|------|------|
| **0000** | Actions | 입사/이직 | 필수 | 비주기 |
| **0001** | Organizational Assignment | 조직 배정 | 필수 | 유효 |
| **0002** | Personal Data | 개인 정보 | 필수 | 유효 |
| **0006** | Address | 주소 | 필수 | 유효 |
| **0008** | Basic Pay | 기본급 | 필수 | 유효 |
| **0014** | Recurring Payments/Deductions | 정기 지급·공제 | 조건부 | 유효 |
| **0015** | Additional Payments | 일회성 추가 지급 | 조건부 | 지급일 |
| **0009** | Bank Details | 은행계좌 | 필수 | 유효 |
| **0041** | Date Specifications | 날짜 | 필수 | 유효 |

```
T-code: PA20 (Display HR Master Data)
- 0000: 입사일, 이직일, 직급 변경 등 주요 사건 기록
- 0001: 직급, 조직단위, 직위 할당
- 0002: 성명, 생년월일, 국적 (변경 시 새 유효기간 레코드 생성)
- 0006: 주소 (집, 사무실)
- 0008: 기본급 (월급 = Salary, 시급 = Hourly)
- 0014: 매월 반복되는 지급·공제 (고정 수당, 조합비 등)
- 0015: 상여금 등 일회성 지급·공제
```

### 3단계: 사번 범위 (Personnel Number Ranges)

```
T-code: PA04 - Personnel Number Ranges
- 범위: 00000001 ~ 99999999 (사번은 숫자 8자리)
- 할당: 내부(자동) / 외부(수동), 기본 범위는 feature NUMKR로 결정
- 자동 할당 권장 (중복 방지)

예시:
- 사번 체계: YYYYNNNN (연도 4자리 + 순번 4자리)는 외부 할당 필요
- 휴직·전환배치 시에는 기존 사번 유지
```

### 4단계: 급여 인포타입 연동

```
SPRO에서 'Check Wage Type Permissibility per Infotype' 활동 검색
- Infotype 0008·0014·0015에 임금 유형과 금액을 입력하면 급여 스키마가 읽어 계산
- 월간 급여 실행 전 PA20에서 급여 정보 검증

한국 특화:
- 4대보험은 Infotype 0014에 직접 넣지 않고 한국 사회보험 Infotype과 급여 스키마로 계산
- 산재보험은 전액 회사 부담 (업종별 요율)
- 요율은 [급여 영역](payroll-area.md) 4단계 참조
```

### 5단계: 고용 계약서 (Employment Terms)

```
관련 Infotype: 0016 (Contract Elements), 0007 (Planned Working Time)
- 계약 유형: 정사원 (indefinite), 계약직 (fixed-term)
- 시작일, 종료일 (계약직만)
- 근무 시간: 주 40시간 (한국 기준)
- 주휴일: 일요일 (또는 회사 정책)

정사원:
- 퇴직급여: Y (근로자퇴직급여 보장법, 계속근로 1년 이상)
- 4대보험: Y (필수)

계약직:
- 퇴직급여: 계속근로 1년 이상, 주 15시간 이상이면 Y (계약 조항으로 배제 불가)
- 4대보험: 근로형태에 따라 차등
```

### 6단계: 직급 및 급여 등급 (Salary Grades)

```
SPRO → Personnel Administration → Payroll Data → Basic Pay

급여 등급 정의 (예시 금액):
- Grade L1: Intern (인턴) — 기본급 2,500,000 KRW
- Grade L2: Junior (신입) — 3,000,000 KRW
- Grade L3: Senior (선임) — 4,500,000 KRW
- Grade L4: Lead (팀장) — 6,000,000 KRW
- Grade L5: Manager (부장) — 8,000,000 KRW

매핑:
- Pay Scale Type / Area + Employee Subgroup Grouping → Pay Scale Group / Level → Infotype 0008
- 승진 시 Pay Scale Group 변경 (Infotype 0008 새 레코드)
```

## 구성 검증

```
T-code: PA20 (Display HR Master Data)
- 특정 사원 선택 → Infotype 0001, 0002, 0008 데이터 확인
- 조직 배정, 급여 데이터가 정확하게 입력되었는지 확인

T-code: PA30 (Employee Master Data)
- 신규 직원 등록
- 입사일: 2024-01-01
- 조직: Head Office / Department / Team
- 급여: Pay Scale Group 선택 (간접 평가 임금 유형이면 금액 자동 산정)

T-code: PC00_M41_CALC_SIMU (급여 시뮬레이션)
- 월간 급여 실행 전 테스트
- Infotype 0008 변경 사항이 급여에 반영되는지 확인
```

## 주의사항

### 공통 실수

1. **조직 배정 없이 급여 실행**
   - 문제: 급여 계산 후 조직 배정 변경 시 급여 재계산 필요
   - 해결: PA 구성 완료 → OM과 동기화 (점검: OOPP) → 급여 실행

2. **Infotype 0001 (조직 배정) 중복 유효 기간**
   - 문제: 2024-01-01 ~ 12-31, 2024-01-01 ~ 03-31 두 기간 설정
   - 해결: 이전 기간을 명시적으로 종료 후 신규 기간 입력

3. **개인 정보 (Infotype 0002) 덮어쓰기**
   - 문제: 개명 등을 기존 레코드에 덮어쓰면 이력 소실
   - 해결: 변경일부터 새 레코드 생성 (Copy), 오타 정정만 Change 사용

4. **급여 등급과 Infotype 0008 불일치**
   - 예: Grade L2는 3,000,000이지만 Infotype 0008에 2,500,000 입력
   - 확인: 매달 급여 실행 전 PA20에서 검증

5. **국가별 세금 설정 누락**
   - 문제: Country = 41 (한국)이지만 세금 관련 데이터 미설정
   - 해결: SPRO의 한국 급여 노드에 있는 세금 활동과 한국 세금 Infotype 확인

### ECC 특정 주의사항

- 퇴직자 관리: Infotype 0000으로 "Termination" 기록해야 급여 중단
- Payroll Period 잠금: PA03에서 Release Payroll 하면 급여 관련 마스터 변경이 잠김

### S/4HANA 특정 주의사항

- PA 데이터 모델과 PA20/PA30/PA40은 H4S4에서도 유지
- 비즈니스 파트너 연동: 직원 BP 동기화 요건을 전환 계획에서 확인

---

**연관 문서**: [조직 관리](organizational-management.md) | [급여 영역](payroll-area.md) | [근태 관리](time-management.md)
