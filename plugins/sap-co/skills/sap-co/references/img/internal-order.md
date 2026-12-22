# 내부오더(Internal Order, IO) IMG 구성 가이드

## SPRO 경로
```
SPRO → Controlling → Internal Orders
    → Order Master Data → Define Order Types
```

## 필수 선행 구성

- [ ] OKKP: 관리회계영역 정의
- [ ] OX19: 회사코드 할당
- [ ] KA01·KA06/FS00: 원가요소 정의

## 내부오더의 개념

**내부오더(Internal Order)**: 임시 원가 집계 객체
- 프로젝트, 임시 업무, 수리, 유지보수 등 추적용
- 생명주기: 생성(CRTD) → 릴리스(REL) → 기술적 완료(TECO) → 마감(CLSD) → 아카이빙

**용도 예시**:
- 설비 수리 프로젝트
- 소프트웨어 개발 프로젝트
- 정기 유지보수
- 자산 건설 (Construction in Progress)

---

## 오더 유형 정의 (T-code: KOT2_OPA)

**SPRO 활동**: `Define Order Types` (Internal Orders → Order Master Data)

### 구성 단계 1: 오더 유형 생성

```
T-code: KOT2_OPA 실행

Order Type: 1000
Description: 수리 및 유지보수 (Maintenance & Repair)
Order Category: 01 (내부오더)
Settlement Profile: 예) Z100
```

**오더 유형 예시** (코드와 계정은 샘플):

| 오더유형 | 설명 | 오더 범주 | 일반적 정산 수신자 |
|---------|------|---------|---------|
| 1000 | 수리/유지보수 | 01 | 원가센터 |
| 1100 | 자산 건설(투자 오더) | 01 | 건설중인자산 → 완성 자산 |
| 1200 | 프로젝트성 업무 | 01 | 원가센터 또는 다른 오더 |
| 1300 | 환경 비용 | 01 | 원가센터 |

**필드 설명**:

| 필드 | 설명 | 값 | 용도 |
|------|------|-----|------|
| Order Type | 오더유형 코드 | 1000 | 고유 |
| Description | 설명 | 수리/유지보수 | 관리 |
| Order Category | 오더 범주 | 01 | 내부오더는 01로 고정 (SAP 정의) |
| Settlement Profile | 정산 프로필 | Z100 (예) | 허용 수신자 등 정산 방식 |
| Budget Profile | 예산 프로필 | BP-001 (선택) | 예산 관리 |
| Number Range Interval | 번호 범위 | 그룹 할당 | 오더 번호 부여 |

---

## 정산 프로필 (T-code: OKO7)

**SPRO 활동**: `Maintain Settlement Profiles` (Internal Orders → Actual Postings → Settlement)

**목적**: 오더 비용을 어떤 수신자에게 어떤 방식으로 정산할 수 있는지 정의

### 구성 단계

```
T-code: OKO7 실행

Settlement Profile: Z100 (예시)
Description: 비용 오더 정산
```

**주요 설정**:

```
정산 프로필 Z100 → 오더유형 1000에 지정:

  - Actual Costs/Cost of Sales: 전액 정산 의무 여부 (To Be Settled in Full 등)
  - Allocation Structure: 정산 원가요소 (Maintain Allocation Structures)
  - Source Structure / PA Transfer Structure: 필요 시
  - Valid Receivers: 원가센터, G/L 계정, 고정자산, 오더, WBS 등 허용 여부
  - Indicators: 비율(%), 등가수, 금액 정산 허용
  - Document Type: FI 전표가 생기는 정산에 사용
```

**정산 규칙** (T-code: KO02 → 정산 규칙, 실행은 KO88 / KO8G):

```
T-code: KO02 → Settlement Rule

Order: 1000001
Settlement Rule:
  - Category: CTR (원가센터)
  - Settlement Receiver: 2001 (관리부)
  - Percent: 100
  - Settlement Type: PER (해당 기간 비용) 또는 FUL (전체 기간 비용)
```

**표 형식**:

| 오더유형 | 정산 수신자 | 수신자 유형 | FI 전표 |
|---------|---------|---------|--------|
| 1000 | 원가센터 | CTR | CO 내부 이동 |
| 1100 | 건설중인자산/고정자산 | FXA | 생성 |
| 1200 | 다른 오더 | ORD | CO 내부 이동 |

---

## 내부오더 생성 및 운영

### 오더 마스터 생성 (T-code: KO01)

```
T-code: KO01 실행

Order Type: 1000 (수리/유지보수)
Order Number: 1000001 (내부 채번이면 저장 시 부여)
Description: 설비 A 수리
Controlling Area: KOR0
Company Code: 1100
Person Responsible: 설비팀장
Work Start: 01.01.2024
Work End: 31.01.2024

예산 50,000,000원은 KO22로 별도 입력
```

**필드 설명**:

| 필드 | 설명 | 값 | 비고 |
|------|------|-----|------|
| Order Number | 오더 번호 | 1000001 | 자동/수동 |
| Description | 설명 | 설비 A 수리 | 명확하게 |
| Order Type | 오더유형 | 1000 | KOT2_OPA에서 정의 |
| Controlling Area | 관리회계영역 | KOR0 | 필수 |
| Budget | 예산액 | 50,000,000 | 선택 (KO22) |
| Start Date | 시작일 | 01.01.2024 | 선택 |
| Finish Date | 종료일 | 31.01.2024 | 선택 |

### 오더 생명주기

```
1단계: 생성 (Created)
  - KO01로 오더 생성
  - 상태: CRTD
  - 실적 전기 불가 (계획은 가능)

2단계: 릴리스 (Released)
  - KO02에서 상태 변경
  - 상태: REL
  - 실적 전기 가능

3단계: 기술적 완료 (TECO)
  - KO02에서 TECO 처리
  - 작업은 끝났지만 후속 비용(송장 등) 전기와 정산은 계속 가능

4단계: 마감 (CLSD)
  - 잔액이 0이 된 뒤 KO02에서 수동으로 설정
  - 상태: CLSD
  - 전기 불가, 조회만 가능

5단계: 아카이빙
  - 삭제 표시 후 SARA로 오더 아카이빙
  - 데이터베이스 정리
  - 감사 기록 유지
```

---

## 정산(Settlement) 프로세스

### 월말 정산 절차

**1. 완료된 오더의 TECO 처리 (T-code: KO02, 진행 중 오더는 REL 상태로 정산 가능)**

```
T-code: KO02 실행

Order Number: 1000001
Current Status: REL
New Status: TECO

결과:
  - 작업 완료 표시
  - 후속 비용 전기와 정산은 가능 (전기를 막으려면 CLSD 또는 사용자 상태 사용)
```

**2. 정산 배치 실행 (T-code: KO8G 또는 배치)**

```
T-code: KO8G (일괄 정산, 먼저 Test Run)

정산 기간: 001 / 회계연도: 2024
선택 변형: 오더 유형 1000 (수리)
처리 유형: Automatic

실행 결과:
  오더 1000001의 비용
  → Cost Center 2001로 정산
```

**정산 전기 예시**:

```
오더 1000001: 재료비 30,000,000 + 외주비 15,000,000 + 간접비 5,000,000 = 50,000,000

정산 (원가센터 수신자, 정산 원가요소 범주 21 사용 시):
Debit  원가센터 2001 (관리부) 50,000,000
Credit 오더 1000001 50,000,000

결과:
  - 오더 잔액: 0
  - 오더 상태는 자동으로 바뀌지 않음 (완료 오더는 CLSD를 별도로 설정)
```

### 정산 규칙 예시 (오더유형별)

```
Type 1000 (수리/유지보수):
  Settlement Method: To Cost Center
  Distribution Rule: 100%
  Target: 2001 (관리부)
  
  결과: 오더 비용 → 관리부 원가센터 (이후 배부 사이클 대상이 될 수 있음)

Type 1100 (자산 건설, CIP):
  Settlement Method: 매월 건설중인자산(AuC), 완공 시 완성 자산(FXA)
  전제: 오더에 투자 프로필(Investment Profile, OITA) 지정
  
  결과: 오더 비용 → 자산 취득가
```

---

## 내부오더 보고 (T-code: S_ALR_87012993)

### 월별 보고 항목

```
T-code: S_ALR_87012993 (실적/계획/차이), 예산 비교는 S_ALR_87013019

Order Report:
  기간: 202401
  오더 범위: 1000001~1000999
  
결과표:
  Order | Description | Actual | Plan | Variance
  ====================================================
  1000001 | 설비A 수리 | 50M | 50M | 0
  1000002 | 설비B 점검 | 35M | 40M | -5M
  1000003 | 환경 비용 | 25M | 20M | +5M
```

### 오더별 상세 보고 (T-code: KOB1)

```
T-code: KOB1 실행 (실제 라인 아이템, 오더 상태와 정산 규칙은 KO03)

Order Number: 1000001
Posting Date: 01.01.2024 ~ 31.01.2024

상세 내역:
  - 재료비: 30,000,000
  - 외주비: 15,000,000
  - 간접비: 5,000,000
  - 총액: 50,000,000

정산 상태 (KO03):
  - Status: TECO
  - 정산대상: Cost Center 2001
```

---

## 자산 건설 오더 (CIP — Construction In Progress)

### 용도: 고정자산 내부 구축

```
예: 공장 건설, 설비 개조 등

오더 생성 (KO01):
  Order Number: 1100001
  Description: 신 공장 건설
  Order Type: 1100 (자산 건설)
  Investment Profile 지정 → 릴리스 시 건설중인자산(AuC) 생성
  Budget: 100,000,000 (KO22)

월중 비용 전기:
  Debit  비용 계정 10,000,000 [계정 지정: 오더 1100001]
  Credit 200000 (채무)

월말 정산 (KO88 / KO8G):
  오더 1100001 비용 → 건설중인자산(AuC)

자산 완공 시:
  1. AS01로 완성 자산 마스터 생성
  2. 오더 정산 규칙에 완성 자산(FXA) 지정, 오더 TECO
  3. 최종 정산(Full Settlement): AuC → 완성 자산
```

---

## ECC vs S/4HANA

| 항목 | ECC | S/4 |
|------|-----|-----|
| **내부오더** | KO01/KO02/KO03 (동일) | KO01/KO02/KO03 (동일) |
| **정산 프로필** | OKO7 (동일) | OKO7 (동일) |
| **정산 배치** | KO8G (일괄) | KO8G (동일) |
| **자산 건설** | 투자 오더 → AuC → 완성 자산 정산 | 동일 |

---

## 주의사항

1. **TECO 전 검증**
   - KOB1로 최종 비용 확인
   - 미결 구매오더·약정 확인
   - 예산 초과 여부 점검

2. **정산 방법 명확화**
   - 비용 IO: Cost Center로 정산
   - 자산 IO: Asset으로 정산
   - 혼동 시 비용과 자산이 잘못 분류됨

3. **오더 번호 관리**
   - 오더 유형별 번호 범위를 KONK에서 그룹에 할당
   - 생산오더 등 다른 오더 범주와 번호 범위가 겹치지 않게 분리

4. **월말 정산 순서**
   ```
   1. 모든 거래 전기 완료
   2. KO02: 완료된 오더만 TECO 처리
   3. KO8G: 일괄 정산
   4. S_ALR_87012993 / KOB1: 정산 검증
   5. 차이 분석 (초과 비용 원인)
   6. 기간 잠금 (CO: OKP1, FI: OB52)
   ```

---

## 관련 T-codes

| T-code | 기능 | 사용 시기 |
|--------|------|---------|
| **KOT2_OPA** | 오더유형 정의 | 초기 설정 |
| **OKO7** | 정산 프로필 | 초기 설정 |
| **KO01** | 오더 생성 | 프로젝트 시작 |
| **KO02** | 오더 변경, 정산 규칙 입력, TECO 처리 | 필요시, 프로젝트 종료 |
| **KO03** | 오더 마스터 조회 | 검증 |
| **KO88** | 개별 정산 | 월말 |
| **KO8G** | 일괄 정산 | 월말 |
| **S_ALR_87012993** | 오더 실적/계획/차이 보고 | 월말 |
| **KOB1** | 오더 실제 라인 아이템 | 월말 |
| **SARA** | 오더 아카이빙 | 보관 시 |

## 체크리스트

- [ ] KOT2_OPA: 오더유형 정의
- [ ] OKO7: 정산 프로필 정의
- [ ] KO01: 테스트 오더 생성
- [ ] KO02: 정산 규칙 입력
- [ ] 월말 프로세스: KO8G Test Run → KO8G → S_ALR_87012993 검증 순서 수립
