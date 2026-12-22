# RFC 패턴: 온프레미스 SAP 실시간 통신

## RFC란?

**Remote Function Call** — SAP 시스템 간, 또는 외부 프로그램과 SAP 사이의 **함수 호출** 프로토콜 (이 문서는 동기 호출 중심)

### RFC vs HTTP REST

| 항목 | RFC | HTTP REST |
|------|-----|-----------|
| **통신 방식** | SAP 전용 바이너리 프로토콜 | 표준 HTTP |
| **속도** | 빠름 (직렬화 효율) | 상대적으로 느림 |
| **실시간성** | 동기식 (즉시 응답) | 동기식 |
| **네트워크** | VPN/직접 연결 필수 | HTTPS (방화벽 우호적) |
| **대상 시스템** | ERP/S4H (온프레미스) | S/4 Cloud PE, BTP |
| **보안** | SNC 암호화 | OAuth 2.0, TLS |

---

## RFC 아키텍처

### 호출 방식

```
┌──────────────────────────────────────────────┐
│ RFC Client (외부 프로그램)                   │
│ Python, Node.js, Java, C# 등                │
└──────────────────────────────────────────────┘
        ↓ (RFC over TCP/IP, 포트 33<인스턴스 번호>)
┌──────────────────────────────────────────────┐
│ RFC Gateway                                 │
│ (T코드: SMGW)                               │
└──────────────────────────────────────────────┘
        ↓ (SAP 내부 프로토콜)
┌──────────────────────────────────────────────┐
│ ABAP Runtime                                │
│ BAPI / FM (Function Module) 실행            │
└──────────────────────────────────────────────┘
        ↓ (DB 쿼리)
┌──────────────────────────────────────────────┐
│ SAP Database (Oracle, HANA, DB2 등)         │
│ 데이터 조회/수정                            │
└──────────────────────────────────────────────┘
```

---

## 주요 개념

### 1. BAPI (Business Application Programming Interface)

**BAPI** = 표준화된 함수 인터페이스 (예: 영업 거래, 급여 계산 등)

```
호출 예:
  BAPI: BAPI_COMPANYCODE_GETDETAIL
  입력 파라미터:
    - COMPANYCODEID: "0001" (회사 코드, 예시 값)
  
  출력 파라미터:
    - COMPANYCODE_DETAIL (회사명, 통화, 계정과목표, 회계연도 변형 등)
    - COMPANYCODE_ADDRESS (주소)
    - RETURN (에러 메시지)
```

### 2. qRFC vs tRFC vs aRFC

| 유형 | 호출 방식 | 사용 사례 |
|------|---------|---------|
| **Synchronous RFC (sRFC)** | 동기 | 실시간 조회 (예: 거래 현황) |
| **Asynchronous RFC (aRFC)** | 비동기, 실행 보장 없음 | 병렬 처리 |
| **Transactional RFC (tRFC)** | 비동기, 정확히 한 번 실행 (순서는 보장 안 함) | IDoc 전송 |
| **Queued RFC (qRFC)** | 비동기, 정확히 한 번 실행 + 큐 순서 보장 | 순서가 중요한 데이터 전송 |

**sapstack 권장**: **sRFC** (실시간 Evidence 수집용)

---

## 설정 & 구성

### Step 1: RFC Destination 생성

SAP가 다른 시스템을 호출할 때 필요합니다. PyRFC처럼 외부 프로그램이 SAP를 호출하는 경우에는 SM59 설정 없이 Step 2의 사용자와 권한만 있으면 됩니다.

```
T코드: SM59 (RFC 연결 정의)
  → 새로운 RFC Destination 생성 (예: EXTERNAL_SYSTEM)

필수 필드:
  - RFC Destination: EXTERNAL_SYSTEM
  - Connection Type: 
    - 3 = ABAP 시스템 연결 (SAP 간)
    - T = TCP/IP 연결 (외부 RFC 서버 프로그램)
  아래 필드는 Type 3 기준
  - Target Host: SAP 서버 호스트명 (예: sap.company.com)
  - System Number: 00 (일반적)
  - Client: 100 (회사 환경)
  - User: RFC 전용 사용자 (예: RFC_USER)
  - Password: 비밀번호 (암호화 저장)
  - Language: EN

보안 설정:
  - SNC: 암호화 활성화 (Secure Network Communication)
    - SNC Name: p:CN=sap.company.com
    - 암호화 라이브러리(서버/클라이언트 쪽 설정): sapcrypto.dll (Windows) 또는 libsapcrypto.so (Linux)

테스트:
  - "Connection Test" 버튼 클릭
  - 정상 연결 확인
```

### Step 2: RFC 사용자 생성 (권한 분리)

```
T코드: SU01 (사용자 관리)
  → 새로운 사용자 생성: RFC_USER

필수 설정:
  - User Name: RFC_USER
  - User Type: Communications Data (또는 System)
  - Password: 강력한 비밀번호
  
권한 할당 (T코드: PFCG):
  - 역할: Z_RFC_READ_ONLY
    - 권한:
      - S_TCODE (부여하지 않음: 거래 실행 불가)
      - S_RFC (필요한 함수 그룹/모듈만 RFC 실행 허용)
      - S_BTCH_JOB (배치 작업 실행, 선택)

보안 정책:
  - 비밀번호 유효기간: 예) 90일 (단, System 사용자는 비밀번호 만료 규칙이 적용되지 않음)
  - 로그온 시간 제약: 업무 시간만 (선택)
  - IP 제약: RFC 클라이언트 IP 화이트리스트 (선택)
```

### Step 3: BAPI 확인

```
T코드: SE37 (Function Module 확인)
  → 속성 탭에서 "Remote-Enabled Module"인지, 파라미터 이름이 맞는지 확인
  
자주 사용되는 BAPI:

1. BAPI_COMPANYCODE_GETDETAIL
   - 회사 정보 조회
   - 입력: COMPANYCODEID
   - 출력: 회사명, 통화, 계정과목표, 주소

2. RFC_READ_TABLE
   - 테이블 조회 (예: BKPF 전표 헤더, BSET 전표 세금 데이터)
   - 입력: QUERY_TABLE, OPTIONS(WHERE 조건), FIELDS
   - 출력: DATA (한 행 최대 512자)
   - 테이블 권한(S_TABU_DIS 또는 S_TABU_NAM) 필요

3. BAPI_EMPLOYEE_GETDATA
   - 검색 조건으로 사번 찾기 (인사 데이터, 권한 최소화 대상)

4. BAPI_COSTCENTER_GETDETAIL1
   - 원가센터 마스터 상세 (기준일 시점)
   - 입력: CONTROLLINGAREA, COSTCENTER, KEYDATE
   - 출력: 이름, 책임자, 손익센터 등 (예산은 포함하지 않음)

5. BAPI_MATERIAL_GET_DETAIL
   - 자재 상세 조회 (기본 정보, 플랜트·평가 데이터)
   - 재고 수량은 별도 조회 (예: MMBE)
```

### Step 4: 감시 권한 설정

```
T코드: PFCG (역할 관리)
  → Z_RFC_READ_ONLY 역할에 아래 권한 추가:

  - S_RFC
    - ACTVT: 16 (실행)
    - RFC_TYPE: FUNC (함수 모듈) 또는 FUGR (함수 그룹)
    - RFC_NAME: 실제로 호출하는 이름만 (예: BAPI_COMPANYCODE_GETDETAIL, RFC_READ_TABLE)
    - PyRFC가 메타데이터를 읽는 함수도 필요: 권한 추적(STAUTHTRACE)으로 확인

  - S_TABU_NAM (테이블 이름 단위 접근)
    - ACTVT: 03 (조회)
    - TABLE: BKPF, BSET (필요한 테이블만)
    - 넓게 주려면 S_TABU_DIS(테이블 권한 그룹 단위)를 쓰지만 범위가 커짐

  - S_DATASET (파일 시스템, 서버 파일을 읽을 때만)
    - ACTVT: 33 (읽기)
    - FILENAME: 필요한 경로만
```

---

## Python 클라이언트 (PyRFC)

### 설치

PyRFC는 SAP가 유지보수를 종료하고 저장소를 보관(archive) 처리했으며, PyPI 배포본도 철회(yanked) 상태입니다. 신규 개발은 SAP가 지원하는 커넥터(SAP Java Connector, SAP Connector for Microsoft .NET, SAP NetWeaver RFC SDK)나 OData를 먼저 검토하세요. 아래 코드는 이미 PyRFC를 쓰는 환경의 호출 방식 참고용이며, 회사코드·계정·금액은 모두 예시입니다.

```bash
# SAP NetWeaver RFC SDK를 먼저 설치한 뒤, 철회된 배포본이라 버전을 지정
pip install pyrfc==3.3.1
```

### 기본 사용법

```python
import os
from decimal import Decimal
from pyrfc import Connection

# 1. 연결 설정
conn = Connection(
    ashost='sap.company.com',          # SAP 호스트
    sysnr='00',                        # 시스템 번호
    client='100',                      # 클라이언트
    user=os.environ['SAP_USER'],       # 사용자
    passwd=os.environ['SAP_PASSWORD'], # 비밀번호 (코드에 적지 않음)
    lang='EN',
)

# 2. 회사 정보 조회
result = conn.call('BAPI_COMPANYCODE_GETDETAIL', COMPANYCODEID='0001')
if result['RETURN']['TYPE'] in ('E', 'A'):
    raise RuntimeError(result['RETURN']['MESSAGE'])
print(f"회사명: {result['COMPANYCODE_DETAIL']['COMP_NAME']}")
print(f"통화: {result['COMPANYCODE_DETAIL']['CURRENCY']}")

# 3. 전표 헤더 조회 (BKPF)
result = conn.call(
    'RFC_READ_TABLE',
    QUERY_TABLE='BKPF',
    DELIMITER='|',
    ROWCOUNT=100,
    OPTIONS=[
        {'TEXT': "BUKRS = '0001' AND GJAHR = '2026'"},
        {'TEXT': "AND BUDAT BETWEEN '20260401' AND '20260430'"},
    ],
    FIELDS=[{'FIELDNAME': f} for f in ('BELNR', 'BLART', 'BUDAT')],
)
for row in result['DATA']:
    belnr, blart, budat = (v.strip() for v in row['WA'].split('|'))
    print(f"  문서: {belnr}, 유형: {blart}, 전기일: {budat}")

# 4. 전표 전기 시뮬레이션 (전기하지 않음)
# 실제 전기는 BAPI_ACC_DOCUMENT_POST + BAPI_TRANSACTION_COMMIT이며 사람이 승인한 뒤에만
check = conn.call(
    'BAPI_ACC_DOCUMENT_CHECK',
    DOCUMENTHEADER={
        'BUS_ACT': 'RFBU',
        'USERNAME': os.environ['SAP_USER'],
        'COMP_CODE': '0001',
        'DOC_DATE': '20260415',
        'PSTNG_DATE': '20260415',
        'DOC_TYPE': 'SA',
    },
    ACCOUNTGL=[
        {'ITEMNO_ACC': '0000000001', 'GL_ACCOUNT': '<비용 계정 10자리>', 'COSTCENTER': '<원가센터>'},
        {'ITEMNO_ACC': '0000000002', 'GL_ACCOUNT': '<상대 계정 10자리>'},
    ],
    CURRENCYAMOUNT=[
        {'ITEMNO_ACC': '0000000001', 'CURRENCY': 'KRW', 'AMT_DOCCUR': Decimal('1000')},   # 차변 +
        {'ITEMNO_ACC': '0000000002', 'CURRENCY': 'KRW', 'AMT_DOCCUR': Decimal('-1000')},  # 대변 -
    ],
)
for msg in check['RETURN']:
    print(msg['TYPE'], msg['ID'], msg['NUMBER'], msg['MESSAGE'])

# 5. 연결 종료
conn.close()
```

### Evidence 수집 예시

```python
import json
import os
from datetime import datetime
from pyrfc import Connection


def read_table(conn, table, where, fields):
    """RFC_READ_TABLE 래퍼. where는 72자 이하 조각의 목록"""
    result = conn.call(
        'RFC_READ_TABLE',
        QUERY_TABLE=table,
        DELIMITER='|',
        OPTIONS=[{'TEXT': w} for w in where],
        FIELDS=[{'FIELDNAME': f} for f in fields],
    )
    return [
        dict(zip(fields, (v.strip() for v in row['WA'].split('|'))))
        for row in result['DATA']
    ]


def collect_vat_evidence(company_code, fiscal_year, date_from, date_to):
    """부가세 신고용 Evidence 수집 (BKPF 헤더 + BSET 세금 데이터)"""
    conn = Connection(
        ashost='sap.company.com',
        sysnr='00',
        client='100',
        user=os.environ['SAP_USER'],
        passwd=os.environ['SAP_PASSWORD'],
    )
    try:
        key = f"BUKRS = '{company_code}' AND GJAHR = '{fiscal_year}'"
        headers = read_table(
            conn, 'BKPF',
            [key, f"AND BUDAT BETWEEN '{date_from}' AND '{date_to}'"],
            ['BELNR', 'BUDAT'],
        )
        posting_date = {h['BELNR']: h['BUDAT'] for h in headers}

        # BSET에는 전기일이 없으므로 BKPF와 전표번호로 연결
        tax_lines = read_table(
            conn, 'BSET', [key],
            ['BELNR', 'BUZEI', 'MWSKZ', 'SHKZG', 'HWBAS', 'HWSTE'],
        )
    finally:
        conn.close()

    evidence = {
        'collected_at': datetime.now().isoformat(),
        'company_code': company_code,
        'period': f"{date_from}~{date_to}",
        # 금액(HWBAS, HWSTE)은 SAP 내부 형식: KRW처럼 소수점 없는 통화는 100을 곱해야 실제 금액
        'tax_lines': [
            {**line, 'BUDAT': posting_date[line['BELNR']]}
            for line in tax_lines if line['BELNR'] in posting_date
        ],
    }
    with open(f'evidence_{company_code}_{date_from}.json', 'w') as f:
        json.dump(evidence, f, indent=2)
    return evidence


# 실행
if __name__ == '__main__':
    evidence = collect_vat_evidence('0001', '2026', '20260401', '20260430')
    print(f"세금 라인 {len(evidence['tax_lines'])}건")
```

---

## 에러 처리

### 공통 에러 코드

RFC는 HTTP 상태 코드를 쓰지 않습니다. PyRFC는 오류 그룹별로 예외 클래스가 다릅니다.

| PyRFC 예외 | 원인 | 해결방법 |
|----------|------|---------|
| **CommunicationError** | 네트워크·Gateway 연결 실패 | 호스트명, 포트(33<인스턴스 번호>), 방화벽 확인 |
| **LogonError** | 사용자·비밀번호·클라이언트 오류, 잠긴 사용자 | SU01에서 사용자 상태 확인 |
| **ABAPApplicationError** | 함수 모듈이 예외를 발생시킴 (예: `FU_NOT_FOUND` = 함수 없음, `NOT_AUTHORIZED`) | 예외 이름 확인, SE37에서 함수 이름과 예외 확인 |
| **ABAPRuntimeError** | ABAP 런타임 오류(덤프), S_RFC 권한 부족 | ST22, SU53, STAUTHTRACE 확인 |

BAPI의 업무 오류는 예외가 아니라 `RETURN` 파라미터로 옵니다. TYPE이 E 또는 A인지 매번 확인하세요.

### Python 에러 처리

```python
from pyrfc import (
    Connection, ABAPApplicationError, ABAPRuntimeError,
    CommunicationError, LogonError,
)

conn = None
try:
    conn = Connection(**params)
    result = conn.call('BAPI_COMPANYCODE_GETDETAIL', COMPANYCODEID='0001')

except CommunicationError as err:
    print(f"연결 오류: {err.message}")

except LogonError as err:
    print(f"로그온 오류: {err.message}")

except ABAPApplicationError as err:
    print(f"ABAP 예외: {err.key}")    # 예: FU_NOT_FOUND
    print(f"메시지: {err.message}")

except ABAPRuntimeError as err:
    print(f"ABAP 런타임 오류: {err.key} {err.message}")

finally:
    if conn:
        conn.close()
```

---

## 보안 체크리스트

- [ ] **SNC 암호화** 활성화 (서버: snc/* 프로파일 파라미터, SAP발 호출: SM59)
  - Secure Network Communication 설정
  - 라이선스 조건은 사용 방식에 따라 확인

- [ ] **RFC 사용자 격리**
  - 전용 Communication User 생성
  - 일반 사용자와 분리
  - 비밀번호 정책: 예) 최소 12자, 90일 유효

- [ ] **권한 최소화**
  - 필요한 BAPI만 허용
  - READ 권한 (쓰기 불가)
  - IP 화이트리스트 설정

- [ ] **감시 추적 (Audit Trail)**
  - T코드: SM20 (보안 감사 로그)에서 RFC 로그온·호출 기록 확인 (감사 필터 활성화 필요)
  - 주기적 감사 (월간)
  - 이상 거래 알림 설정

- [ ] **망분리 환경 (한국/금융)**
  - RFC 직접 호출 불가
  - 파일 기반 배치만 허용
  - DMZ 게이트웨이 구축 필요

---

## 성능 최적화

### 대량 데이터 조회 시

```python
# ❌ 나쁜 예: 자재마다 개별 호출
for matnr in material_numbers:
    result = conn.call('BAPI_MATERIAL_GET_DETAIL', MATERIAL=matnr)
    # 자재 수만큼 네트워크 왕복

# ✅ 좋은 예: 목록 BAPI에 선택 조건을 한 번에 전달
result = conn.call(
    'BAPI_MATERIAL_GETLIST',
    MATNRSELECTION=[
        {'SIGN': 'I', 'OPTION': 'EQ', 'MATNR_LOW': m} for m in material_numbers
    ],
)
materials = result['MATNRLIST']  # 자재번호와 내역
```

### RFC 연결 풀 (Connection Pooling)

```python
import os
from pyrfc import Connection

class RFCPool:
    def __init__(self, size=5):
        self.pool = []
        self.size = size
        for _ in range(size):
            conn = Connection(
                ashost='sap.company.com',
                sysnr='00',
                client='100',
                user=os.environ['SAP_USER'],
                passwd=os.environ['SAP_PASSWORD'],
            )
            self.pool.append(conn)
    
    def get_connection(self):
        if self.pool:
            return self.pool.pop()
        raise RuntimeError("연결 풀 부족")
    
    def return_connection(self, conn):
        self.pool.append(conn)
    
    def close_all(self):
        for conn in self.pool:
            conn.close()

# 사용
pool = RFCPool(size=10)
conn = pool.get_connection()
try:
    result = conn.call('BAPI_COMPANYCODE_GETDETAIL', COMPANYCODEID='0001')
finally:
    pool.return_connection(conn)
```

---

## 주요 SAP Note

번호와 제목을 확인한 Note가 아직 없습니다. SAP for Me에서 아래 검색어로 찾으세요.

| 검색어 | 컴포넌트 |
|----------|------|
| `RFC_ERROR_COMMUNICATION`, `RFC_ERROR_SYSTEM_FAILURE` | BC-MID-RFC |
| `S_RFC authorization` | BC-MID-RFC |
| PyRFC, NW RFC SDK의 오류 문구 | BC-MID-RFC-SDK |

---

## 참고 자료

- [PyRFC (유지보수 종료, 보관됨)](https://github.com/SAP-archive/PyRFC)
- [SAP NetWeaver RFC SDK](https://support.sap.com/en/product/connectors/nwrfcsdk.html)
- 파라미터 확인: SE37, BAPI 목록: BAPI Explorer (T코드: BAPI)
- SAP Note 검색: SMGW, SM59, SU01 (RFC 연결/사용자/권한)

---

**마지막 업데이트**: 2026-04-15 | **버전**: v2.1.0
