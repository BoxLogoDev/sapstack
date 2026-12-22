# 원가센터회계(Cost Center Accounting, CCA) IMG 구성 가이드

## SPRO 경로
```
SPRO → Controlling → Cost Center Accounting
    → Master Data → Cost Centers
```

## 필수 선행 구성

- [ ] OKKP: 관리회계영역 정의 완료
- [ ] OX19: 회사코드 할당 완료
- [ ] OB29: 회계연도 변형 정의

## 원가센터 정의 (T-code: KS01)

**SPRO 활동**: `Create Cost Centers` (Cost Center Accounting → Master Data). 일상 업무에서는 KS01을 바로 실행한다

### 구성 단계 1: 기본 정보 입력

**T-code: KS01 실행**

```
기본 데이터 섹션:
  원가센터 (Cost Center): 1001
  이름 (Name): 생산부 (제1공장)
  설명 (Description): Production Department - Plant 1
  관리회계영역: KOR0
  회사코드: 1100
  원가센터 범주 (Category): 생산
  계층 영역 (Hierarchy Area): 표준 계층 노드
```

**필드 설명**:

| 필드 | 설명 | 값 | 비고 |
|------|------|-----|------|
| Cost Center | 원가센터 코드 | 1001 | 최대 10자리, 고유 |
| Name | 센터명 | 생산부 | 간단명확 |
| Hierarchy Area | 표준 계층 노드 | PROD | 필수 (OKEON) |
| Controlling Area | 관리회계영역 | KOR0 | 필수 |
| Company Code | 회사코드 | 1100 | OX19에서 할당된 것 |
| Person Responsible | 담당자 | 생산부장 | 필수 |
| Profit Center | 이익센터 | PC1000 | S/4HANA에서 특히 중요 |
| Cost Center Category | 범주 | 생산 | 허용 활동유형, 잠금 지표 기본값 결정 |

### 구성 단계 2: 계층 정보

**표준 계층** (T-code: OKEON):

```
상위 노드 (원가센터 그룹):
  - PROD (생산)
    
하위 원가센터:
  - 1001 (1차 공정)
  - 1002 (2차 공정)
  - 1003 (3차 공정)
```

**대체 그룹** (보고·배부용):
```
T-code: KSH1
원가센터 그룹: PROD_LINE
  - 1010 (A라인)
  - 1011 (B라인)
  - 1012 (C라인)
```

원가센터 자체는 상위·하위 관계를 갖지 않는다. 계층은 그룹(노드)으로만 만든다.

---

## 원가요소 정의 (T-code: KA01·KA06 — ECC / FS00 — S/4)

### ECC: KA01 (1차) / KA06 (2차) 원가요소 마스터

**SPRO 활동**: `Create Cost Elements` (Cost Element Accounting → Master Data)

```
T-code: KA01 실행

Primary Costs (1차 원가):
  원가요소: 501000 (GL 계정과 같은 번호)
  설명: 직재료비
  유형 (Element Category): 1 (1차 원가)
```

**원가요소 유형 (Element Category)**:

| 유형 | 코드 | 설명 | 예시 | GL 계정 |
|------|------|------|------|--------|
| Primary Costs | 1 | 1차 원가 (KA01) | 자재비, 임금 | 501000~509999 |
| Internal Settlement | 21 | 내부 정산 (KA06) | 오더 정산 | 없음 (2차) |
| Overhead Rates | 41 | 간접비율 (KA06) | 제조간접비 배부 | 없음 (2차) |
| Assessment | 42 | 배부 (KA06) | 배분비 | 없음 (2차) |
| Internal Activity Allocation | 43 | 활동 배부 (KA06) | 기계시간, 노무시간 | 없음 (2차) |

### S/4HANA: FS00 (GL 계정 — 원가요소 통합)

```
T-code: FS00 실행

GL Account: 501000
Account description: 직재료비
G/L Account Type: Primary Costs or Revenue
Cost Element Category: 1 (Controlling Area 데이터)
```

---

## 원가센터 간 배부

### Assessment 주기 (T-code: KSU1)

**SPRO 활동**: `Maintain Assessment` (Cost Center Accounting → Actual Postings → Period-End Closing)

**목적**: 송신 원가센터의 1차·2차 원가를 배부 원가요소(범주 42) 하나로 묶어 수신자에게 배부 (원래 원가요소는 수신자에 남지 않음)

**구성 단계**:

```
Assessment 주기 정의:
  주기명 (Cycle Name): ASMT01 (6자리 이내)
  설명: 간접비 배분
```

**배분 규칙**:

```
Sender Cost Center: 2001 (관리부)
Assessment Cost Element: 621000 (범주 42)
Receiver Cost Center:
  - 1001 (생산부): 70%
  - 3001 (판매부): 30%

배분 기준 (둘 중 하나):
  - 고정 비율 (Fixed percentages)
  - 변동 비율 (Variable portions): 통계 지표, 실적 원가 등
```

**구성 필드**:

| 필드 | 설명 | 값 |
|------|------|-----|
| Cycle | 주기명 | ASMT01 |
| Segment | 세그먼트 | 송신자·수신자 조합별 |
| Assessment CElem | 배부 원가요소 | 621000 |
| Sender | 송신 원가센터 (원가요소 범위 지정 가능) | 2001 |
| Receiver | 수신 원가센터 | 1001, 3001 등 |
| Receiver Rule | 배분 규칙 | 고정 비율, 변동 비율 등 |

**실행** (월말):

```
T-code: KSU5 또는 배치 실행
Period: 202401 (2024년 1월)
Controlling Area: KOR0
```

### Distribution 주기 (T-code: KSV1)

**SPRO 활동**: `Define Distribution` (Cost Center Accounting → Actual Postings → Period-End Closing)

**목적**: 송신 원가센터의 1차 원가만 원래 원가요소를 유지한 채 수신자에게 배부

**구성 단계**:

```
Distribution 주기 정의:
  주기명 (Cycle Name): DIST01 (6자리 이내)
  설명: 임차료·공공요금 배부
```

**배분 규칙** (원가센터 간):

```
From Cost Center: 2001 (관리부)
To Cost Center:
  - 1001 (생산부): 60%
  - 1002 (물류부): 40%

배분 기준:
  - 고정 비율, 또는 통계 지표(예: HEADCOUNT 인원수)에 따른 변동 비율
```

**구성 필드**:

| 필드 | 설명 | 값 |
|------|------|-----|
| Cycle Name | 주기명 | DIST01 |
| From Cost Center | 출발 센터 | 2001 (관리부) |
| To Cost Center | 도착 센터 | 1001, 1002 |
| Allocation Base | 배분 기준 | HEADCOUNT, AREA 등 |
| Percentage | 배분 비율 | 60%, 40% |

---

## 통계 지표 (Statistical Key Figures, T-code: KK01)

**메뉴**: KK01을 바로 실행한다 (애플리케이션 트랜잭션)

**목적**: 배분 기준으로 사용할 수량/면적 등 정의

**자주 사용되는 지표** (코드는 예시):

| 지표명 | 코드 | 단위 | 용도 |
|--------|------|------|------|
| HEADCOUNT | 100 | 명 | 인원수 기반 배분 |
| AREA | 200 | m² | 면적 기반 배분 |
| EQUIPMENT | 300 | 대 | 장비수 기반 배분 |
| HOURS | 400 | 시간 | 운영시간 기반 배분 |
| TRANSACTIONS | 500 | 건 | 거래건수 기반 배분 |

**구성** (T-code: KK01):

```
지표 코드: 100
설명: 인원수 (HEADCOUNT)
단위: 명
범주: 1 고정값 (Fixed values, 다음 기간으로 이월) / 2 합계값 (Totals values, 입력 기간만)

등록:
  2024년 1월:
    - 1001 (생산부): 50명
    - 2001 (관리부): 30명
    - 3001 (판매부): 20명
```

**월별 입력** (T-code: KB31N):

```
T-code: KB31N (통계 지표 입력)
기간: 202401
Cost Center: 1001
Key Figure: 100 (HEADCOUNT)
Value: 50
```

---

## 원가센터 보고 (T-code: S_ALR_87013611)

**메뉴**: 보고서 T-code를 바로 실행한다

### 월별 보고 항목

**1. 실제 vs 계획 (Variance Analysis)**

```
T-code: S_ALR_87013611
Cost Center: 1001 (생산부)
Period: 202401
보고서: Actual/Plan/Variance

결과 (예시):
  계획: 100,000,000 원
  실제: 105,000,000 원
  차이: 5,000,000 원 (5% 초과)
  

분석:
  ├─ 직재료비: +3,000,000 (가격 상승)
  ├─ 인건비: +1,500,000 (초과근무)
  └─ 기타비용: +500,000 (예측 불가)
```

**2. 실제 vs 목표 (Actual vs Target)**

```
T-code: S_ALR_87013625 (Actual/Target/Variance)
전제: 활동유형 계획과 실적 활동 수량

목적:
  - 원가 효율성 측정
  - 낭비/비효율 식별
  - 개선 지점 도출
```

**3. 비교 보고**

```
기간별 비교:
  - 전월 대비: 목표 -5% → 결과 +2%
  - 전년도 동월 대비: 목표 평탄 → 결과 -3% (개선)
  
예산 수정:
  - 초기 예산: 100,000,000
  - 수정 예산: 105,000,000 (5% 인상)
  - 현재 실제: 105,500,000 (초과)
```

---

## 월별 CCA 운영 절차

### 월초 (1주)
```
1. 예산 공고
   - S_ALR_87013611 리포트 배포
   - 센터장 검토 및 피드백

2. 배분 주기 확인
   - KSU1, KSV1 실행 일정 공지
   - 통계 지표 업데이트 확인
```

### 월중 (2~3주)
```
1. 거래 자동 기록
   - FI → CO 자동 연계
   - 원가센터별 누적 추적

2. 중간 검증
   - S_ALR_87013611 조회 (조기 경보)
   - 이상 거래 확인
```

### 월말 (4주)
```
1. 배분 실행
   - T-code: KSV5 (Distribution 실행)
   - T-code: KSU5 (Assessment 실행)
   - 순서는 사이클 설계에 따라 결정 (주의사항 1 참조)
   
2. 원가 집계
   - 모든 센터 원가 최종 확정
   
3. 성과 분석
   - S_ALR_87013611 최종 리포트
   - 차이 분석 (Variance Analysis)
   - 센터별 KPI 평가
   
4. 보고
   - 경영진 리포트 생성
   - 개선 사항 도출
```

---

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4 |
|------|-----|-----|
| **원가센터** | KS01 (독립) | KS01 (동일) |
| **원가요소** | KA01/KA06 (별도) | FS00 (GL 통합) |
| **Assessment** | KSU1/KSU5 | KSU1/KSU5 (동일) |
| **Distribution** | KSV1/KSV5 | KSV1/KSV5 (동일) |
| **실적 저장** | COEP/COSP/COSS | ACDOCA |
| **통계 지표** | KK01/KB31N | KK01/KB31N (동일) |

---

## 주의사항

1. **Assessment와 Distribution의 실행 순서**
   - SAP가 정한 고정 순서는 없음. 사이클 설계에 따라 회사가 정하고 매월 같은 순서로 실행
   - Distribution은 1차 원가만 옮기므로, Assessment로 들어온 2차 원가는 다시 Distribution할 수 없음
   - 1차 원가를 먼저 나눈 뒤 남은 비용을 Assessment하는 설계라면 KSV5 → KSU5

2. **배분 기준 일관성**
   - 송신자·수신자와 기준 지표가 현재 조직과 맞는지 확인
   - 기준 지표가 비어 있으면 변동 비율 배부가 실패함

3. **통계 지표 업데이트**
   - 월별 KB31N으로 최신 지표 입력
   - 고정값 지표도 변동이 생기면 해당 월에 새 값 입력

4. **원가센터 코드 관리**
   - 최대 10자리. 회사 안에서 자릿수 통일
   - 의미 있는 범위 할당 (4자리 예시):
     - 1000~1999: 생산 (1100~1199: 1차공정, 1200~1299: 2차공정)
     - 2000~2999: 관리
     - 3000~3999: 판매

5. **월말 마감 순서**
   ```
   1. 모든 거래 FI 전기 완료
   2. KB31N (통계 지표) 입력
   3. KSV5 / KSU5 실행 (회사가 정한 순서)
   4. S_ALR_87013611 리포트 생성
   5. 차이 분석 및 조사
   6. 부서장 승인
   7. 기간 잠금 (CO: OKP1, FI: OB52)
   ```

---

## 관련 T-codes 정리

| T-code | 기능 | 사용 시기 |
|--------|------|---------|
| **KS01** | 원가센터 생성 | 초기 설정, 조직개편 시 |
| **KS02** | 원가센터 변경 | 필요시 |
| **KS03** | 원가센터 마스터 조회 | 필요시 |
| **S_ALR_87013611** | 원가센터 실제/계획/차이 | 월말 분석 |
| **S_ALR_87013625** | 원가센터 실제/목표/차이 | 월말 분석 |
| **KA01 / KA06** | 1차 / 2차 원가요소 생성 (ECC) | 초기 설정 |
| **FS00** | GL 계정 (S/4) | 초기 설정 |
| **KK01** | 통계 지표 정의 | 초기 설정 |
| **KB31N** | 통계 지표 입력 | 월초 또는 월말 |
| **KSU1** | Assessment 주기 정의 | 초기 설정 |
| **KSU5** | Assessment 주기 실행 | 월말 배치 |
| **KSV1** | Distribution 주기 정의 | 초기 설정 |
| **KSV5** | Distribution 주기 실행 | 월말 배치 |

## 체크리스트

- [ ] KS01: 주요 원가센터 생성 (생산, 관리, 판매)
- [ ] KA01·KA06/FS00: 원가요소 정의
- [ ] KK01: 통계 지표 정의 (HEADCOUNT, AREA 등)
- [ ] KSU1: Assessment 주기 설정
- [ ] KSV1: Distribution 주기 설정
- [ ] KB31N: 월별 통계 지표 입력 자동화
- [ ] S_ALR_87013611: 월말 보고 프로세스 수립
- [ ] 테스트: 샘플 거래 생성 후 Assessment/Distribution 검증
