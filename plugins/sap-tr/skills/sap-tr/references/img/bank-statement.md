# 은행명세서 처리 IMG 구성 가이드

## SPRO 경로
```
SPRO → Financial Accounting → Treasury
    → Electronic Bank Statement → Statement Processing
```

## 필수 선행 구성

- [ ] FI12: 하우스뱅크 정의
- [ ] FI13: 하우스뱅크 설정 확인
- [ ] FBZP: 지급 프로그램 정의

## 은행명세서의 개념

**Electronic Bank Statement (EBS)**: 은행에서 제공하는 전자 거래 명세서

**포맷**:
- MT940 (SWIFT 표준): 국제 거래
- 국내 포맷: 각 은행별 (한국)
- CAMT.053 (신 표준): 점진적 도입

**흐름**:
```
은행 (SFTP 서버)
    ↓
SAP 자동 다운로드 (또는 수동 업로드)
    ↓
FF_5 (명세서 임포트)
    ↓
자동 거래 대사 (Matching)
    ↓
GL 계정 조정
```

---

## 은행명세서 포맷 선택 (T-code: FF_5)

**SPRO 경로**: `SPRO → Financial Accounting → Treasury → Electronic Bank Statement → Make Global Settings for Electronic Bank Statement` (T-code: OT83)

### 구성 단계 1: 명세서 포맷 확인

```
T-code: FF_5 실행

Statement Format: MT940
Description: SWIFT 표준 명세서
Country: KR (한국) 또는 국제
Format Type: SWIFT
```

**주요 명세서 포맷**:

| 포맷 | 설명 | 사용 국가 | 특징 |
|------|------|---------|------|
| MT940 | SWIFT 표준 | 국제 | 거래 상세 + 잔액 |
| CAMT.053 | ISO 신표준 | EU/아시아 | XML 기반 |
| 은행 독점 | 국내 형식 | 한국 | 은행별 상이 |
| BAI (국제) | 국제 표준 | 미국/EU | 상세 정보 |

한국은 은행별로 포맷이 다르므로 거래 은행의 명세서 사양을 확인합니다.

### 구성 단계 2: 명세서 라인 정의

**MT940 표준 구조**:

```
Header (:20:)
  Reference: STATEMENT-001

Account (:25:)
  Account Number: 123456789012

Opening Balance (:60:)
  Date: 2024-01-01
  Amount: 50,000,000 KRW

Transactions (:61:)
  Date: 2024-01-15
  Amount: -5,000,000 KRW
  Type: DEBIT
  Reference: CHK-001234
  Description: Check Payment

Closing Balance (:62:)
  Date: 2024-01-31
  Amount: 45,000,000 KRW
```

**필드 분석**:

| 필드 | 설명 | 예시 | 용도 |
|------|------|------|------|
| Reference | 거래 참조 | CHK-001234 | 대사 기준 |
| Amount | 거래액 | 5,000,000 | GL 계정 매핑 |
| Type | 거래 유형 | DEBIT/CREDIT | 자동 대사 |
| Description | 설명 | Check Payment | 상대방 식별 |
| Bank Balance | 은행 잔액 | 45,000,000 | 조정용 |

---

## 자동 거래 대사 규칙 설정

### 외부 거래 유형 정의 (T-code: OT83)

**SPRO 경로**: `SPRO → Financial Accounting → Treasury → Electronic Bank Statement → Make Global Settings for Electronic Bank Statement → Assign External Transaction Types to Posting Rules`

```
T-code: OT83 실행 → Assign External Transaction Types to Posting Rules

External Trx Type: CHK (수표)
Description: Check Debit
Bank Debit/Credit: D (Debit)
Posting Rule: 
  └─ GL Account: 110000 (현금)
  └─ Partner Bank: (수표 발행 은행)

External Trx Type: DEP (입금)
Description: Deposit
Bank Debit/Credit: C (Credit)
Posting Rule:
  └─ GL Account: 110000
  └─ Partner: (입금 출처)
```

**표준 외부 거래 유형**:

| 코드 | 설명 | 차/대 | 대사 방식 |
|------|------|------|---------|
| CHK | 수표 | D | 수표 번호 |
| DEP | 입금 | C | 거래처명 |
| INT | 이자 | C | 자동 (금리) |
| FEE | 수수료 | D | 자동 (은행 정책) |
| EXC | 환율 | D/C | 자동 (환율 변동) |
| TRF | 이체 | D/C | 거래처명 |
| OTH | 기타 | D/C | 수동 |

### 자동 대사 규칙 (T-code: OT83, 검색 문자열은 OTPM)

**목적**: 은행명세서 거래 → SAP GL 거래 자동 매핑

```
T-code: OT83 실행

Transaction Type: MT940 (은행 계좌에 할당)
외부 거래 코드 → 전기 규칙 + 해석 알고리즘
전기 규칙별 계정·전표유형 지정
비고란 문자열로 찾을 때: OTPM에서 검색 문자열 정의
```

**대사 규칙 예시**:

```
Rule 1: 수표 대사
  External Trx: CHK (은행명세서)
  SAP Document Type: C (배분장)
  Matching Key: Check Number
  GL Account: 110000 (현금)
  
  효과: 
    은행명세서의 CHK-001234
    ↔ SAP의 Check Number 001234
    → 자동 대사

Rule 2: 입금 대사
  External Trx: DEP (입금)
  SAP Document Type: DZ (송장)
  Matching Key: Payer Name + Amount
  GL Account: 110000
  
  효과:
    은행명세서: CUSTOMER ABC INC, 10,000,000
    ↔ SAP: Customer CUST001, Invoice INV-123
    → 자동 대사

Rule 3: 이자 입금
  External Trx: INT (이자)
  SAP Document Type: (자동 생성)
  Matching Key: Amount (금액만)
  GL Account: 450100 (이자 수익)
  
  효과:
    은행 이자: 50,000 KRW
    → SAP: 전기 자동 생성
```

---

## 월별 은행명세서 처리

### 월중: 명세서 수령 및 로드

**자동 임포트** (T-code: FEB_FILE_HANDLING, 또는 FF_5 배치 예약)

```
T-code: FEB_FILE_HANDLING

House Bank: HB-001
Account ID: 1001
Period: 202401
파일 위치: 은행에서 받은 파일이 저장되는 애플리케이션 서버 디렉터리
Result: 명세서 수령 완료
```

**수동 임포트** (T-code: FF_5)

```
T-code: FF_5

1. 은행으로부터 MT940 파일 수령
2. FF_5 → Import 클릭
3. 파일 선택: statement_2024_01.txt
4. Format 선택: MT940
5. 실행 → 명세서 로드
```

### 월말: 자동 대사 및 조정

**Step 1: 자동 대사 실행**

```
T-code: FF_5 (임포트와 함께 전기, 전기만 따로 할 때는 FEBP)

Period: 202401
전기 방식: 즉시 전기 또는 배치 입력 세션

결과:
  ├─ Matched Items: 85% (대사됨)
  └─ Unmatched Items: 15% (미대사)
```

**Step 2: 미대사 항목 조사**

```
T-code: FEBAN (미처리 항목 후처리)

미대사 사유:
  ├─ Amount Difference (금액 차이): 수수료 미반영
  ├─ Date Difference (날짜 차이): 은행 처리 지연
  ├─ Missing SAP Document (미매칭): 자동 생성 필요
  └─ Manual Review Required (수동): 특수 거래

조치:
  - 자동 대사 불가: 수동 매칭
  - 은행 오류: 은행 확인
  - SAP 오류: 거래 정정 (FB03)
```

### Step 3: 은행 조정 (T-code: FF_6, FBL3N)

**목적**: SAP GL 계정 vs 은행명세서 최종 대사

```
T-code: FF_6 (명세서 잔액), FBL3N (G/L 은행 계정) 비교

House Bank: HB-001
Account ID: 1001
Statement Period: 202401

조정 내역:
  은행 최종 잔액 (명세서): 45,000,000 KRW
  
  SAP 기록:
    Initial Balance: 50,000,000
    Debits: -5,000,000 (지급)
    Credits: 0
    SAP Ending Balance: 45,000,000
  
  차이: 0 (일치) ✓
```

**조정 필드**:

| 항목 | 값 | 설명 |
|------|-----|------|
| Bank Statement Balance | 45,000,000 | 은행 최종 잔액 |
| Outstanding Payments | 0 | 미도착 지급 |
| Outstanding Receipts | 0 | 미도착 입금 |
| Bank Fees | 0 | 은행 수수료 |
| Interest | 0 | 이자 |
| Calculated SAP Balance | 45,000,000 | SAP 계산 잔액 |
| Difference | 0 | 차이 |

### Step 4: GL 확인 (T-code: FBL3N)

```
T-code: FBL3N (GL 항목 조회)

GL Account: 110000 (현금)
Period: 202401
Balance: 45,000,000 KRW ✓

거래 명세:
  Opening Balance: 50,000,000
  Checks: -5,000,000
  Closing Balance: 45,000,000
```

---

## 국내외 은행명세서 처리 차이

### 국제 (MT940 SWIFT)

```
장점:
  - 표준화: 모든 국가 동일
  - 상세: 거래 정보 완전
  - 자동화: 대사 용이
  
포맷 예시:
  :20:STATEMENT-001
  :25:(계좌번호)
  :60:D240101,KRW50000000,
  :61:2401150101D5000000NDEBT001CHK001234,
  :86:Check Payment to Vendor ABC
  :62:D240131,KRW45000000,
```

### 국내 (은행별 포맷)

거래 은행에 확인할 항목:

- 포맷: 고정폭 txt, 은행 고유 포맷, 국제 표준 호환 여부
- 전송 방식: SFTP / FTP
- 인증 방식
- 수수료

---

## ECC vs S/4HANA

| 항목 | ECC | S/4 |
|------|-----|-----|
| **명세서 로드** | FF_5 | FF_5, FEB_FILE_HANDLING (자동) |
| **자동 대사** | OT83 규칙 | OT83 규칙 (동일) |
| **은행 연결** | 수동 (FTP) | 자동 (API) |
| **미대사 항목** | FEBAN | FEBAN 또는 Fiori 앱 |
| **MT940 지원** | 기본 | 완전 |
| **CAMT.053** | 미지원 | 지원 |

---

## 주의사항

1. **명세서 포맷 일관성**
   - 은행과 SAP 포맷 매칭 필수
   - 포맷 변경 시 규칙 재설정

2. **자동 대사 한계**
   - 정확도 85~95% (산업 기준)
   - 미대사 항목은 수동 처리 필수

3. **시간차 거래 관리**
   - 은행 처리: 1~3일 소요
   - FEBAN 후처리와 FF_6·FBL3N 대사 필수

4. **월말 마감 순서**
   ```
   1. F110: 지급 배치 완료
   2. 은행 명세서 수령 (다음 영업일)
   3. FF_5: 자동 대사 실행
   4. FEBAN: 미처리 항목 조정
   5. 차이 조사
   6. OB52: 기간 잠금
   ```

5. **환율 손실 반영**
   - 외화 계좌: 환율 차이 발생
   - FAGL_FC_VAL (ECC: F.05): 외화평가 실행 (계정은 OBA1)
   - GL 조정 필수

---

## 관련 T-codes

| T-code | 기능 | 사용 시기 |
|--------|------|---------|
| **OT83** | 거래 유형·외부 거래 코드·전기 규칙 | 초기 설정 |
| **OTPM** | 검색 문자열 정의 | 초기 설정 |
| **FF_5** | 명세서 임포트 | 일상 |
| **FEB_FILE_HANDLING** | 명세서 자동 임포트 | 일상 |
| **FEBAN** | 미대사 항목 후처리 | 월말 |
| **FF_6** | 명세서 조회 | 월말 |
| **FBL3N** | GL 항목 조회 | 검증 |
| **OB08** | 환율 정의 | 월말 |

## 체크리스트

- [ ] FF_5: 명세서 포맷 확인 (MT940 또는 국내)
- [ ] OT83: 외부 거래 유형·전기 규칙 정의
- [ ] OTPM: 검색 문자열 설정 (필요 시)
- [ ] 은행 연결: SFTP/FTP 자동 다운로드 테스트
- [ ] 테스트: 샘플 명세서 자동 대사 검증
- [ ] 월말 프로세스: FF_5 → FEBAN → FBL3N 검증
