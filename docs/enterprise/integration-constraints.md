# SAP 연동 현실 제약 — sapstack의 포지셔닝

## 개요

"우리 SAP와 연결해서 자동으로 데이터 가져와"라는 요청은 매력적이지만, **현실은 상당히 복잡**하다. 인증, 망분리, 감사, 변경관리 때문에 직접 API 연동은 대기업에서 거의 불가능하다.

**sapstack의 핵심 통찰**: AI가 SAP를 조작하지 않고, **운영자를 안내하는 도구**로 두면 직접 연동에 필요한 인증, 방화벽, 변경관리 작업이 없어진다.

---

## 1. SAP API 직접 연동의 현실적 제약

### 1.1 인증 (Authentication)

**SAP 보안의 복잡도**:

```
SAP User Authentication Methods:

1. Basic Authentication (User + Password)
   ├─ RFC Function Call: RFC protocol (SAP 고유)
   ├─ REST/OData API: User + Password (HTTPS 필수)
   ├─ Risk: 암호 노출 (전송 구간은 SNC/TLS로 보호)
   └─ Limitation: MFA 미지원 (legacy)

2. Certificate-based Authentication
   ├─ X.509 Client Certificate
   ├─ Setup: Digital Certificate (사내 또는 공인 CA 발급)
   ├─ Complexity: Certificate Renewal (연 1회)
   └─ Trust Manager: 서버 인증서 관리 (T-code STRUST), 사용자 매핑은 별도

3. OAuth 2.0
   ├─ Cloud(BTP)와 On-Premise(AS ABAP, T-code SOAUTH2) 모두 지원
   ├─ Token-based
   └─ Scope: HTTP/OData 서비스 (RFC 프로토콜에는 직접 쓰지 않음)

4. SAML 2.0 (Enterprise SSO)
   ├─ Identity Provider (AD, Okta, Azure)
   ├─ Setup: Metadata Exchange
   └─ Use Case: 브라우저 SSO (Fiori, Web GUI). API는 OAuth의 SAML Bearer 흐름으로 연계

자주 보는 구성:
  ├─ Basic Auth + Service User (보안상 비추천)
  ├─ Certificate/SNC + Firewall IP Whitelist
  ├─ 클라우드: OAuth (SAP Cloud)
  └─ 문제: Service User 암호 주기적 변경 → 자동화 어려움
```

**실제 사용 예시**:

```
RFC Connection Setup (T-code: SM59):

Destination: SAP_EXTERNAL_SYSTEM
├─ Connection Type: 3 (ABAP)
├─ Host: sap.company.com
├─ System Number: 00
├─ Client: 100
│
├─ Authentication:
│   ├─ User: RFC_SERVICE_USER
│   ├─ Password: ••••••••••• (변경 주기: 90일)
│   ├─ Logon Language: EN
│   └─ Timeout: 30 seconds
│
├─ Security:
│   ├─ SNC: Active (RFC 암호화. TLS는 HTTP Destination에서 사용)
│   │   └─ SNC Name: p:CN=SAP, O=Company, C=KR
│   │
│   └─ Gateway:
│       ├─ Gateway Host: gwhost.company.com
│       └─ Gateway Service: sapgw00 (포트 3300)

접속 IP 제한은 SM59가 아니라 방화벽, SAProuter, Gateway ACL(secinfo/reginfo)에서 건다.

Problem:
  └─ "외부 시스템도 90일마다 암호를 변경해야 함"
     (IT Security Policy: Service Account 90일 주기 변경)
     → 바꾸지 않으면 자동화 도구 접속이 끊김
     → 수동 개입 필수
```

### 1.2 네트워크 제약 (Firewall & Network Segmentation)

**한국 대기업 표준: 망분리**

```
Network Architecture:

┌──────────────────────────────────────────────────────┐
│                  Internet Segment                    │
│  ├─ Public Website                                  │
│  ├─ Cloud Services (AWS, Azure, SAP BTP)           │
│  └─ EDI Partners (해외 거래처)                       │
└──────────────────────────────────────────────────────┘
                        │
                 Firewall & DMZ
                        │
┌──────────────────────────────────────────────────────┐
│            Business Network (Intranet)              │
│  ├─ SAP System (10.20.30.40:3300)                  │
│  ├─ Finance PCs (10.20.31.0/24)                    │
│  ├─ Supply Chain PCs (10.20.32.0/24)               │
│  └─ HR PCs (10.20.33.0/24)                         │
└──────────────────────────────────────────────────────┘
                        │
                Firewall (Logical Separation)
                        │
┌──────────────────────────────────────────────────────┐
│              Development Network                    │
│  ├─ Dev PCs (10.30.40.0/24)                        │
│  ├─ GIT Repository (10.30.41.0/24)                 │
│  └─ CI/CD Server (10.30.42.0/24)                   │
└──────────────────────────────────────────────────────┘

Practical Issues:

1. Direct API Call (인터넷 → SAP) 불가능
   ├─ Inbound 방향 완전 차단
   ├─ SAP는 Business Network에만 존재
   └─ 외부에서 직접 접근 불가

2. SAP → 외부 API Call 제약
   ├─ Outbound 포트 제한 (443만 열림)
   ├─ HTTP/REST만 가능, RFC 불가
   ├─ Proxy 필수 (인증서 검증)
   └─ 정책: "필요한 도메인만 Whitelist"

3. 예시: 전자세금계산서 연동
   ├─ SAP (Business Network)
   ├─ GW (Gateway, DMZ)
   ├─ 국세청 NTS (Internet)
   │
   └─ Data Flow:
       SAP → GW (Private, 안전) ✓
       GW → NTS (Internet, 암호화 필수) ✓
       
   문제: "외부 스타트업이 GW 없이 직접 SAP 접근 불가"
```

**Firewall Rule의 현실**:

```
T-code: SM59 (Destination 설정)

허용되는 연결:
├─ RFC Destination (SAP → SAP): 포트 3300
│   └─ Example: SAP S/4HANA → SAP BW (33NN, NN은 인스턴스 번호)
│
├─ HTTP/HTTPS (Outbound): 포트 443
│   └─ Example: SAP → NTS (전자세금계산서), SAP → BTP
│
├─ Database: 포트 3NN13/3NN15 (HANA SQL, NN은 인스턴스 번호)
│   └─ Example: SAP Application → HANA Database
│
└─ Printing: 포트 515 (LPD)
    └─ Example: SAP → Network Printer

허용 안 되는 연결:
├─ SSH: 포트 22 (접근 차단)
├─ Telnet: 포트 23
├─ Database Direct: 포트 3306 (MySQL)
└─ Custom Port: 8001, 9000 등 (사전 승인 필수)

결론:
└─ "외부 AI 도구가 SAP에 직접 접근할 수 없다"
   (Firewall이 모든 Inbound 차단)
```

### 1.3 감사(Audit) 요구사항

**K-SOX & J-SOX 규제**:

```
한국 기업 (코스피 상장):
  ├─ 내부회계관리제도 (K-SOX)
  │   └─ 정보기술 일반통제(ITGC)가 평가 범위에 포함
  │
  ├─ 감시항목:
  │   ├─ 누가 (User) 무엇을 (Transaction) 했는가 (Audit Log)
  │   ├─ 언제 (Timestamp) 어디서 (IP) 접근했는가
  │   ├─ 승인 (Approval) 없이 실행된 거래가 있는가
  │   └─ 접근 권한(Authorization)이 부적절한가 (SoD)
  │
  └─ 보관 요구사항:
      ├─ Audit Log: 회사 정책과 감사인 협의로 결정
      ├─ 전표: 5년 (상법 제33조)
      └─ 상업장부와 영업에 관한 중요서류: 10년 (상법 제33조)

실제 감시:
  T-code: SM19 (Audit Log 설정, 조회는 SM20)
  ├─ Activated: YES
  ├─ Filters (클라이언트, 사용자, 이벤트 클래스 단위):
  │   ├─ Logon, RFC Logon
  │   ├─ Transaction Start, Report Start, RFC Call
  │   └─ User Master Changes
  │
  └─ 필드 변경 내역은 Change Document(CDHDR/CDPOS)에서 확인:
      ├─ User ID: ADMIN
      ├─ Action: Vendor Master Change (FK02)
      ├─ Field Changed: Reconciliation Account (LFB1-AKONT)
      ├─ Old Value: 210100 → New Value: 210200
      ├─ Timestamp: 2024-04-10 14:35:21
      └─ T-code: FK02 (접속 단말은 Security Audit Log SM20에서 확인)

AI가 SAP 거래를 직접 실행하면:
  ├─ Audit Log: "User: RFC_SERVICE_USER"
  │   └─ 누가 실행했는가? 분명하지 않음 (사람 vs 시스템)
  │
  ├─ Approval: "자동 실행"
  │   └─ 누가 승인했는가? 레코드가 없음 (감사 위반)
  │
  └─ 감시인의 질문:
      "이 거래는 누가 요청했고, 누가 승인했는가?"
      → AI의 답: "I analyzed the data and decided" (감사 불가능)
      → 결론: "요청자와 승인자를 남기지 않는 자동화는 감사에서 지적될 수 있다"
```

### 1.4 변경관리 (Change Management)

**IT Governance**:

```
SAP 변경의 3가지 방법 (기간은 예시):

방법 1: Function (RFC) 추가
  ├─ Developer: ABAP 코더
  ├─ T-code: SE37 (Create Function)
  ├─ Process:
  │   1. Code 작성 (3-5일)
  │   2. Unit Test (2-3일)
  │   3. Code Review (IT Team, 1일)
  │   4. Transport to QAS (1일)
  │   5. UAT (User Test, 3-5일)
  │   6. CAB Approval (변경 자문위, 5일 대기)
  │   7. Transport to PRD (1일)
  │   8. Post-Implementation Verification (1일)
  │
  └─ 총 소요시간: 3-4주 (급해도 2주 불가)

방법 2: Configuration (Customizing) 변경
  ├─ Configuration Object 예시:
  │   ├─ OBA7 (Document Type)
  │   ├─ OBD4 (G/L Account Group)
  │   ├─ FTXP (Tax Code)
  │   └─ OMSK (Valuation Class)
  │
  ├─ Process:
  │   1. Change Request 제출 (Business Analyst)
  │   2. Design (Functional Consultant, 3-5일)
  │   3. Implementation (TechConsultant, 2-3일)
  │   4. Unit Test (Functional, 2-3일)
  │   5. CAB Approval (5-7일 대기)
  │   6. Transport (1일)
  │   └─ 총 소요시간: 2-3주
  │
  └─ Issue: "Configuration 변경은 누구나 할 수 없음"
      (권한: 특정 Consultant만 가능)

방법 3: Manual Data Entry (매월 거래)
  ├─ User: Finance Analyst
  ├─ T-code: FB50 (Manual Posting)
  ├─ Approval: Manager (임시저장 전표를 FBV0로 전기, 또는 Workflow)
  └─ Audit: 전표 헤더(BKPF)에 입력자와 시각 기록

결론:
└─ "RFC 기반 자동화는 변경관리 오버헤드가 크다"
```

---

## 2. 읽기 전용(Read-Only) 진단의 한계와 대안

### 2.1 Read-Only 접근의 장점

```
Advantages:

1. 감사(Audit) 부담 감소
   ├─ No Write Operation
   ├─ 조회 권한만 필요 (S_TCODE, S_TABU_DIS/S_TABU_NAM 등)
   └─ 거래 승인 Workflow 불필요

2. 보안 위험 최소화
   ├─ Data Corruption 불가능
   ├─ Unauthorized Change 불가능
   └─ No Backdoor Entry

3. 구현 신속성
   ├─ No RFC Function 개발 필요
   ├─ No Testing Cycle
   ├─ No Transport Management
   └─ 구현 범위가 작음

4. 유지보수 간편
   ├─ SAP에 설치한 개발물이 없음
   └─ 업그레이드 때는 T-code·화면 변경만 확인
```

### 2.2 Read-Only 진단 도구

**T-code 기반 정보 추출**:

```
1. Performance Trace (T-code: ST05)
   ├─ 목적: SQL Query Performance 분석
   ├─ 활성화:
   │   1. ST05 실행
   │   2. Activate Trace (활성화 후 비즈니스 프로세스 실행)
   │   3. Deactivate Trace
   │
   ├─ 결과:
   │   ├─ SQL Statements Executed
   │   ├─ Database Time (ms)
   │   ├─ Fetch Counts
   │   └─ Enqueue Trace (Lock 요청, 선택 시)
   │
   ├─ Export: TXT, CSV로 다운로드
   └─ 예시:
       "SELECT * FROM VBAK WHERE ERDAT = '2024-04-10'"
       Rows Returned: 1,000
       Time: 523ms ← 느림 (Index 부족?)

2. System Log (T-code: SM21)
   ├─ 목적: System-wide Event Logging
   ├─ 정보:
   │   ├─ 시스템 기동·정지
   │   ├─ Runtime Error (상세는 ST22)
   │   ├─ Update 중단 (상세는 SM13)
   │   ├─ Database Errors
   │   └─ Work Process 이상 종료
   │
   ├─ Export: SM21 → Analysis Tools
   │   ├─ Log Download (일일)
   │   ├─ Filter by Date/User/Message Type
   │   └─ Analysis
   │
   └─ 예시:
       "Run-time error TIME_OUT occurred"
       (권한 실패는 SM21이 아니라 SU53, SM20에서 확인)

3. Batch Job Log (T-code: SM37)
   ├─ 목적: Background Job Status
   ├─ 정보:
   │   ├─ Job Name, Job Number
   │   ├─ Created By, Run Date/Time
   │   ├─ Status (Scheduled, Released, Ready, Active, Finished, Canceled)
   │   ├─ Job Log
   │   └─ Spool Output
   │
   ├─ Analysis:
   │   ├─ Job Duration (기대값 vs 실제)
   │   ├─ Failure Trends
   │   └─ 실행 시간이 겹치는 Job
   │
   └─ 예시:
       Job: SAPF190 (FI 대사, F.03)
       Duration: 120 minutes (정상)
       Status: Finished ✓

4. Data Browser (T-code: SE16N)
   ├─ 목적: Table Data Read
   ├─ Scope:
   │   ├─ All Tables (LFA1, KNA1, MARA, VBAK 등)
   │   ├─ Filter & Sort
   │   └─ Export to Excel
   │
   ├─ 제약:
   │   ├─ 조회 권한만 부여 (변경 권한이 있으면 일부 테이블은 수정 가능)
   │   ├─ Performance: Large Tables 조회 느림
   │   └─ Sensitive Data: 정책상 접근 제한 가능
   │
   └─ 예시:
       Table: VBAK (Sales Order Header)
       Filter: ERDAT >= 2024-04-01
       Result: 50,000 records exported to Excel

5. GL Account Analysis (T-code: FS10N)
   ├─ 목적: General Ledger Balance
   ├─ 정보:
   │   ├─ Account Number
   │   ├─ Company Code
   │   ├─ Period Balances
   │   ├─ Year-to-Date Balance
   │   └─ Document Details (Line Items)
   │
   ├─ Export:
   │   ├─ ALV to Excel
   │   ├─ PDF
   │   └─ SAP List Viewer (SALV)
   │
   └─ 예시:
       GL Account: 400100 (Salary Expense)
       CC 1000: 500M (April YTD)
       CC 1100: 250M (April YTD)
       Total: 750M
```

### 2.3 sapstack의 Evidence Loop 방법론

**Read-Only 정보 조합으로 근본원인 분석**:

```
Scenario: "월말 결산이 10일 지연되고 있다"

Traditional Approach (근본원인 분석 실패):
  1. "왜 지연되나요?"
  2. "모르겠어요" (데이터 분석 없음)
  3. "대충 추측: 시스템이 느린 것 같은데..."
  4. 결과: 문제 해결 못 함

sapstack Evidence Loop (근본원인 파악):

1단계: SU53 (권한 검사 실패) 확인
  ├─ Issue: "결산 태스크 실행 권한 오류"
  ├─ User FINANCE_MANAGER:
  │   └─ "FCLOCO (Closing Cockpit) 권한 부재"
  │
  └─ Finding: 권한 문제가 근본 원인일 가능성 ✓

2단계: FCLOCO (Closing Cockpit) 확인
  ├─ Status:
  │   ├─ CC 1000: COMPLETED ✓
  │   ├─ CC 1100: PENDING (7일 지연)
  │   └─ CC 1200: NOT_STARTED
  │
  └─ Finding: CC 1100이 병목 ✓

3단계: FBICR3 (회사간 미결 항목 대사, CC 1100)
  ├─ 결과: "CC 1000 ↔ CC 1100 금액 불일치"
  │   └─ Due-to/Due-from 미결제
  │
  └─ Finding: IC 거래 미소거 ✓

4단계: FBL5N (CC 1100 미수금 조회)
  ├─ IC Receivable (from CC 1000):
  │   ├─ Expected: 0 (결제 완료)
  │   ├─ Actual: 50M (미정산)
  │   └─ Variance: 50M (= SL 미소거 금액)
  │
  └─ Finding: IC 대사 미진행 ✓

5단계: FS10N (IC 계정 분석)
  ├─ IC 계정 잔액:
  │   ├─ CC 1000 (채무): -45M
  │   ├─ CC 1100 (채권): +50M
  │   └─ Mismatch: 5M (차이 원인 불명)
  │
  └─ Finding: 5M 차이의 원인 조사 필요 ✓

sapstack Diagnosis (종합):

"결산 지연 원인 분석 완료:

Primary Issue: CC 1100의 IC 거래 미소거 (50M)
  ├─ 원인: IC 대사(FBICR3)와 반제(F.13) 미실행
  ├─ 발견 근거:
  │   ├─ FBICR3: 회사간 금액 불일치
  │   ├─ FBL5N: CC 1100 미수금 50M
  │   ├─ FS10N: IC 계정 양측 불일치
  │   └─ FCLOCO: CC 1100 Period Close Pending
  │
  └─ Impact: 회사간 대사 태스크 미완료로 결산 지연 (각 회사 장부의 차대는 맞음)

Secondary Issue: 5M 차이 미설명
  ├─ 가능성:
  │   ├─ 환율 변동 (JPY/KRW) → 3M 추정
  │   ├─ 반품 미기록 → 2M 추정
  │   └─ 기타 → 부족
  │
  └─ Recommendation: Manual Reconciliation 필요

Remediation Steps:
  Step 1: IC 대사 후 반제 (T-code: FBICR3 → F.13)
          → 정산 대상 50M 확인
          → 결과: 정산된 항목 반제 ✓
  
  Step 2: 5M 차이 분석
          → Finance Manager가 송금 기록 재검토
          → 3M 환율조정, 2M 반품 확인
          → GL adjustment: +5M 입력
  
  Step 3: GL 재검증
          → FS10N 다시 실행
          → 양측 IC 잔액 일치 ✓
  
  Step 4: FCLOCO 상태 다시 확인
          → CC 1100 Period Close: COMPLETED ✓

Expected Outcome:
  └─ 대사 태스크 완료 후 Period Close 진행

This is how Read-Only diagnostics enable human-driven remediation
WITHOUT requiring write access or RFC development."
```

---

## 3. sapstack의 포지셔닝: "AI는 안내자, 인간은 실행자"

### 3.1 핵심 아이디어

```
Traditional AI-SAP Integration (문제):
  ┌─────────────────────────────────┐
  │ External AI System              │
  │ (스타트업 도구, Claude API)    │
  └────────┬────────────────────────┘
           │ RFC Call
           ↓
  ┌─────────────────────────────────┐
  │ SAP System (ERP)                │
  │ (온프레미스, 망분리 환경)      │
  └────────┬────────────────────────┘
           │ Write Operation
           ↓
  
  문제점:
  1. Firewall/Network 차단
  2. Authentication Complexity
  3. Audit Trail 불명확
  4. Change Management 오버헤드
  5. → 결국 작동 불가능

sapstack: Evidence Loop 모델 (해결책):
  
  ┌──────────────────────────────────────┐
  │ sapstack (Claude-powered AI)        │
  │ ├─ ST05 (SQL Trace) 결과 해석       │
  │ ├─ SM21 (System Log) 결과 해석       │
  │ ├─ FBL3N (G/L 라인) 결과 해석       │
  │ └─ FS10N (G/L 잔액) 결과 해석    │
  │ → 조회는 운영자가 실행 ✓            │
  └──────────────────────────────────────┘
           │ (운영자가 조회 결과를 전달)
           ↓
  ┌──────────────────────────────────────┐
  │ SAP System (데이터 소스로만 사용)   │
  │ ├─ No Write Operation                │
  │ ├─ No RFC Function                   │
  │ ├─ No Authentication Risk            │
  │ └─ Audit-Compliant ✓                │
  └──────────────────────────────────────┘
           │ (정보 출력)
           ↓
  ┌──────────────────────────────────────┐
  │ Finance Manager (인간 의사결정)     │
  │ ├─ "근본원인이 무엇인가?"            │
  │ ├─ "다음 액션은?"                   │
  │ └─ "승인하시겠습니까?"               │
  └──────────────────────────────────────┘
           │ (이제 Manager가 T-code 실행)
           ↓
  ┌──────────────────────────────────────┐
  │ SAP System (인간이 조작)            │
  │ ├─ Manager: FBV0 (임시저장 전표 전기)│
  │ ├─ F.13 (Automatic Clearing)        │
  │ ├─ FB50 (Manual Posting)           │
  │ └─ Audit Log: "User: FINANCE_MGR" ✓│
  └──────────────────────────────────────┘

Why This Works:
  ✓ No Network/Firewall Barriers
  ✓ Audit Trail Clear (Manager가 실행, Log에 기록)
  ✓ Authorization Verified (Manager 권한으로 실행)
  ✓ 새 RFC 개발 불필요
```

### 3.2 이 방식의 한계

- sapstack은 SAP에 접속하지 않습니다. 운영자가 조회 결과를 가져와야 진단이 진행됩니다.
- 망분리 환경에서는 화면이나 로그를 반출하는 절차부터 확인하세요. 회사마다 규정이 다릅니다.
- 감사 요건을 만족하는지는 회사의 내부통제 담당자가 판단합니다. sapstack이 보증하지 않습니다.
- 절감 시간이나 진단 정확도는 측정하지 않았습니다.

### 3.3 조회할 때 주의할 T-code

이름만 보고 조회용으로 착각하기 쉽지만 데이터를 바꿀 수 있는 T-code가 있습니다. 운영에서는 조회 전용 T-code와 조회 권한을 쓰세요.

| 하려는 일 | 조회 | 데이터를 바꿀 수 있음 |
|---|---|---|
| 전표 보기 | FB03 | FB02, FB09 |
| 송장 보기 | MIR4 | MIRO |
| 판매오더 보기 | VA03 | VA01, VA02 |
| 롤 보기 | SUIM | PFCG |

ST05 추적은 데이터를 바꾸지 않지만 시스템에 부하를 줍니다. 운영에서 켜기 전에 Basis 담당자와 정하고, 끝나면 끕니다.
