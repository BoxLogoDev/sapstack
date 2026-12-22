# OData 패턴: S/4HANA REST 기반 조회

## OData란?

**Open Data Protocol** — HTTP 기반 표준 데이터 접근 프로토콜

### OData vs RFC

| 항목 | OData | RFC |
|------|------|-----|
| **프로토콜** | HTTP/REST | 바이너리 (SAP 전용) |
| **표준** | OASIS 국제 표준 | SAP 독점 |
| **대상 시스템** | S/4HANA, BTP, ERP (SAP Gateway 구성 시) | ERP/S4H (온프레미스) |
| **보안** | TLS, OAuth 2.0, API 게이트웨이 | SNC 암호화 |
| **방화벽 친화성** | ⭐⭐⭐ (HTTPS 표준) | ⭐ (전용 포트) |
| **성능** | 중간 (JSON 파싱) | 빠름 (바이너리) |
| **학습곡선** | 낮음 (REST 표준) | 높음 (SAP 특화) |

**sapstack 권장**: 필요한 표준 서비스에 v4가 있으면 **OData v4**, 없으면 v2

---

## OData 아키텍처

```
┌──────────────────────────────────────────────────────┐
│ 클라이언트 (AI Tool, 브라우저, 모바일)              │
└──────────────────────────────────────────────────────┘
        ↓ HTTPS (JSON)
┌──────────────────────────────────────────────────────┐
│ API Gateway (선택)                                   │
│ - 인증 (OAuth 2.0)                                  │
│ - Rate Limiting                                      │
│ - API 모니터링                                       │
└──────────────────────────────────────────────────────┘
        ↓
┌──────────────────────────────────────────────────────┐
│ SAP Gateway / OData Service                         │
│ T코드: /IWFND/MAINT_SERVICE (v2)                    │
│ /sap/opu/odata/sap/...                             │
└──────────────────────────────────────────────────────┘
        ↓ (SAP 내부 호출)
┌──────────────────────────────────────────────────────┐
│ ABAP Runtime                                        │
│ OData Service Implementation                        │
└──────────────────────────────────────────────────────┘
        ↓
┌──────────────────────────────────────────────────────┐
│ SAP Database (HANA, Oracle 등)                      │
└──────────────────────────────────────────────────────┘
```

---

## OData 버전

### OData v2 vs OData v4

| 기능 | v2 | v4 (권장) |
|------|----------|----------|
| **표준** | Microsoft 공개 규격 | OASIS 표준 (2014) |
| **SAP 지원** | SAP Gateway (ERP/S4H) | SAP NetWeaver 7.50 SP04+ (S/4HANA 1610+) |
| **형식** | XML/JSON | JSON (권장) |
| **함수 지원** | Function Import | Function / Action, 서버 측 집계($apply) |
| **날짜 필터** | `datetime'2026-04-01T00:00:00'` | `2026-04-01` (따옴표 없음) |
| **응답 본문** | `d.results` | `value` |

인증 방식(Basic, OAuth 2.0, X.509)은 프로토콜 버전이 아니라 서버 설정으로 정해집니다.

**마이그레이션**: 신규 연동은 v4 우선 검토 (쓰려는 서비스의 v4 제공 여부는 SAP Business Accelerator Hub에서 확인)

---

## 주요 OData 서비스 (S/4HANA)

### 재무 (FI)

| 서비스 | 엔티티 | 용도 |
|--------|------|------|
| **API_OPLACCTGDOCITEMCUBE_SRV** | A_OperationalAcctgDocItemCube | 회계 전표 항목 (입력 뷰, BSEG 기준) |
| **API_JOURNALENTRYITEMBASIC_SRV** | A_JournalEntryItemBasic | 분개 항목 |
| **API_BUSINESS_PARTNER** | A_BusinessPartner, A_Customer, A_Supplier | 비즈니스 파트너 마스터 |
| **API_SALES_ORDER_SRV** | A_SalesOrder | 판매 주문 (SD) |
| **API_PURCHASEORDER_PROCESS_SRV** | A_PurchaseOrder | 구매 오더 (MM) |

릴리스마다 제공 여부와 후속 API가 다르므로 SAP Business Accelerator Hub에서 확인하세요.

### 원가 (CO)

| 서비스 | 엔티티 | 용도 |
|--------|------|------|
| **API_COSTCENTER_SRV** | A_CostCenter | 원가센터 마스터 |

실적 라인 아이템은 위 회계 전표·분개 서비스에서 원가센터 필드로 조회합니다.

### 인사 (HCM)

S/4HANA 재무 API처럼 직원·급여·휴가를 통째로 여는 표준 서비스는 여기서 확인하지 못했습니다. SuccessFactors를 쓰면 SuccessFactors OData API를 사용합니다.

---

## 설정 & 활성화

### Step 1: OData 서비스 활성화

```
T코드: /IWFND/MAINT_SERVICE (v2 서비스 활성화 및 유지보수)
  v4 서비스 그룹은 /IWFND/V4_ADMIN에서 게시(Publish)
  
예시: API_OPLACCTGDOCITEMCUBE_SRV 활성화
  1. "Add Service" → 시스템 별칭 선택 → 서비스 검색
  2. 서비스 선택 후 추가 (트포 필요)
  3. ICF 노드 활성 상태 확인 (T코드: SICF)
  4. 결과: /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV
```

### Step 2: API 사용자 생성

```
T코드: SU01 (사용자 관리)
  → 새로운 사용자 생성: API_USER

설정:
  - User Name: API_USER
  - User Type: Communications Data 또는 System
  - Password: 강력한 비밀번호 (예: 최소 12자)
  - 인증 방식은 사용자 필드가 아니라 서비스와 클라이언트 설정으로 정함: OAuth 2.0 (권장) 또는 Basic Auth

권한 할당 (T코드: PFCG):
  - 역할: Z_OData_READ
    - 권한:
      - S_SERVICE (활성화한 OData 서비스별 접근)
      - 서비스가 읽고 쓰는 업무 데이터의 권한 객체 (읽기 전용이면 ACTVT 03만)
```

### Step 3: OAuth 2.0 설정 (권장)

```
T코드: SOAUTH2 (OAuth 2.0 설정)
  → OAuth Client 생성

필드:
  - OAuth Client ID: SU01에 미리 만든 사용자 (예: SAPSTACK_AI)
  - Client 인증: 그 사용자의 비밀번호 또는 X.509 인증서
  - Scope: OAuth를 켠 OData 서비스에 생성된 범위를 할당
  - Redirect URI: Authorization Code 방식에서만 필요
  - Token Lifetime: 예) 3600초

Grant Type: Authorization Code, SAML 2.0 Bearer Assertion.
Client Credentials는 릴리스에 따라 다르므로 SOAUTH2 화면에 선택지가 있는지 확인.

토큰 발급 (AS ABAP 토큰 엔드포인트):
  POST /sap/bc/sec/oauth2/token
  Content-Type: application/x-www-form-urlencoded
  Authorization: Basic (Client ID와 비밀번호)
  
  grant_type=client_credentials
  &scope=할당한_범위

S/4HANA Cloud Public Edition은 SOAUTH2 대신 Communication Arrangement의
"OAuth 2.0 Details"에 표시되는 Token Service URL을 사용
```

### Step 4: API 게이트웨이 (SAP BTP, 권장)

```
SAP API Management (BTP의 일부):
  1. API 정책 생성
  2. Rate Limiting: 예) 1000 req/분
  3. IP 화이트리스트: AI Tool IP
  4. 인증: OAuth 2.0 위임
  5. 모니터링: 모든 요청 기록
```

---

## 기본 OData 쿼리

### 문법

```
GET /sap/opu/odata/sap/SERVICE_NAME/EntitySet
  ?$select=필드1,필드2
  &$filter=조건
  &$orderby=필드 asc|desc
  &$top=행수
  &$skip=시작행
  &$expand=관계
```

### 예시 1: 모든 거래 조회

```
GET /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV/A_OperationalAcctgDocItemCube
  ?$select=AccountingDocument,PostingDate,AmountInCompanyCodeCurrency,CompanyCodeCurrency
  &$filter=CompanyCode eq '0001' and PostingDate ge datetime'2026-04-01T00:00:00'
  &$orderby=PostingDate desc
  &$top=100
```

회사코드 `0001`과 금액은 이 문서 전체에서 예시입니다. OData v2의 날짜 필터는 `datetime'...'` 형식을 씁니다.

**응답** (v2 JSON의 날짜는 `/Date(밀리초)/` 형식):
```json
{
  "d": {
    "results": [
      {
        "AccountingDocument": "0000000001",
        "PostingDate": "/Date(1776211200000)/",
        "AmountInCompanyCodeCurrency": "1000",
        "CompanyCodeCurrency": "KRW"
      }
    ]
  }
}
```

### 예시 2: 고객 정보 조회 (관계 포함)

```
GET /sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartner
  ?$select=BusinessPartner,BusinessPartnerFullName,Customer,to_BusinessPartnerAddress
  &$expand=to_BusinessPartnerAddress
  &$filter=BusinessPartnerCategory eq '2'
  &$top=50
```

### 예시 3: 원가 센터 마스터 조회

```
GET /sap/opu/odata/sap/API_COSTCENTER_SRV/A_CostCenter
  ?$select=ControllingArea,CostCenter,ValidityEndDate,CompanyCode,ProfitCenter
  &$filter=ControllingArea eq '0001'
  &$orderby=CostCenter asc
```

---

## JavaScript 클라이언트

### 기본 사용법

```javascript
// 1. 토큰 획득 (OAuth 2.0 Client Credentials를 지원하는 환경)
// TOKEN_URL: S/4HANA Cloud는 Communication Arrangement, API Management는 발급 화면에서 확인
// 비밀값은 브라우저 코드에 넣지 말고 서버에서만 사용
const TOKEN_URL = process.env.SAP_TOKEN_URL;

async function getToken() {
  const basic = Buffer.from(
    `${process.env.SAP_CLIENT_ID}:${process.env.SAP_CLIENT_SECRET}`
  ).toString('base64');
  const response = await fetch(TOKEN_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Authorization': `Basic ${basic}`,
    },
    body: new URLSearchParams({ grant_type: 'client_credentials' }),
  });

  const data = await response.json();
  return data.access_token;
}

// 2. OData 조회
async function queryOData(service, entitySet, filters) {
  const token = await getToken();
  
  const url = new URL(`https://sap.company.com/sap/opu/odata/sap/${service}/${entitySet}`);
  
  // 필터링
  if (filters) {
    url.searchParams.append('$filter', filters);
  }
  
  url.searchParams.append('$format', 'json');
  url.searchParams.append('$top', 1000);
  
  const response = await fetch(url.toString(), {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Accept': 'application/json',
    },
  });

  if (!response.ok) {
    throw new Error(`OData Error: ${response.statusText}`);
  }

  const data = await response.json();
  return data.d.results;
}

// 3. 사용 예시: VAT 거래 조회
async function getVATTransactions(companyCode, periodStart, periodEnd) {
  const filter = `CompanyCode eq '${companyCode}' and PostingDate ge datetime'${periodStart}T00:00:00' and PostingDate le datetime'${periodEnd}T00:00:00' and TaxCode ne ''`;
  
  const transactions = await queryOData(
    'API_OPLACCTGDOCITEMCUBE_SRV',
    'A_OperationalAcctgDocItemCube',
    filter
  );
  
  console.log(`Found ${transactions.length} VAT transactions`);
  transactions.forEach(txn => {
    console.log(`- Doc: ${txn.AccountingDocument}, Tax Code: ${txn.TaxCode}, Amount: ${txn.AmountInCompanyCodeCurrency}`);
  });
  
  return transactions;
}

// 실행
getVATTransactions('0001', '2026-04-01', '2026-04-30')
  .catch(err => console.error('Error:', err));
```

### Evidence 수집

```javascript
async function collectVATEvidence(companyCode, period) {
  const [periodStart, periodEnd] = period.split('~');
  
  // 거래 수집
  const transactions = await queryOData(
    'API_OPLACCTGDOCITEMCUBE_SRV',
    'A_OperationalAcctgDocItemCube',
    `CompanyCode eq '${companyCode}' and PostingDate ge datetime'${periodStart}T00:00:00' and PostingDate le datetime'${periodEnd}T00:00:00'`
  );
  
  // VAT 코드별 집계
  const vatSummary = transactions.reduce((acc, txn) => {
    const taxCode = txn.TaxCode || 'NOTAX';
    if (!acc[taxCode]) {
      acc[taxCode] = { count: 0, amount: 0 };
    }
    acc[taxCode].count += 1;
    acc[taxCode].amount += parseFloat(txn.AmountInCompanyCodeCurrency);
    return acc;
  }, {});
  
  // Evidence Bundle 생성
  const evidence = {
    collectedAt: new Date().toISOString(),
    companyCode,
    period,
    transactionCount: transactions.length,
    vatSummary,
    samples: transactions.slice(0, 10),
  };
  
  // 로컬 저장 또는 서버 전송
  saveEvidence(evidence);
  
  return evidence;
}

function saveEvidence(evidence) {
  const filename = `evidence_${evidence.companyCode}_${evidence.period.replace(/~/g, '_')}.json`;
  require('fs').writeFileSync(filename, JSON.stringify(evidence, null, 2));
}
```

---

## Python 클라이언트

### requests 라이브러리 사용

```python
import requests
import json
from datetime import datetime

class ODataClient:
    def __init__(self, host, token_url, client_id, client_secret):
        self.host = host
        self.token_url = token_url
        self.client_id = client_id
        self.client_secret = client_secret
        self.token = None
        self.token_expiry = None
    
    def get_token(self):
        """OAuth 2.0 토큰 획득"""
        response = requests.post(
            self.token_url,
            data={'grant_type': 'client_credentials'},
            auth=(self.client_id, self.client_secret),
        )
        
        if response.status_code == 200:
            result = response.json()
            self.token = result['access_token']
            self.token_expiry = datetime.now().timestamp() + result.get('expires_in', 3600)
            return self.token
        else:
            raise Exception(f"Failed to get token: {response.text}")
    
    def query(self, service, entity_set, filters=None, select=None, top=1000):
        """OData 쿼리"""
        if not self.token or datetime.now().timestamp() > self.token_expiry:
            self.get_token()
        
        url = f"https://{self.host}/sap/opu/odata/sap/{service}/{entity_set}"
        
        params = {
            '$format': 'json',
            '$top': top,
        }
        
        if filters:
            params['$filter'] = filters
        if select:
            params['$select'] = ','.join(select)
        
        headers = {
            'Authorization': f'Bearer {self.token}',
            'Accept': 'application/json',
        }
        
        response = requests.get(url, params=params, headers=headers)
        
        if response.status_code == 200:
            data = response.json()
            return data['d']['results']
        else:
            raise Exception(f"OData Error ({response.status_code}): {response.text}")

# 사용 예시
client = ODataClient(
    host='sap.company.com',
    token_url='YOUR_TOKEN_URL',
    client_id='sapstack-ai-tool',
    client_secret='YOUR_SECRET'
)

# VAT 거래 조회
vat_transactions = client.query(
    service='API_OPLACCTGDOCITEMCUBE_SRV',
    entity_set='A_OperationalAcctgDocItemCube',
    filters="CompanyCode eq '0001' and PostingDate ge datetime'2026-04-01T00:00:00' and TaxCode ne ''",
    select=['AccountingDocument', 'PostingDate', 'TaxCode', 'AmountInCompanyCodeCurrency']
)

for txn in vat_transactions:
    print(f"Doc: {txn['AccountingDocument']}, Tax: {txn['TaxCode']}, Amount: {txn['AmountInCompanyCodeCurrency']}")
```

---

## 에러 처리

### 공통 OData 에러

| 상태 코드 | 원인 | 해결방법 |
|---------|------|--------|
| **400** | 잘못된 쿼리 | 필터 문법 확인, OData spec 참조 |
| **401** | 인증 실패 | OAuth 토큰 갱신, 비밀번호 확인 |
| **403** | 권한 부족, 서비스 미등록·ICF 노드 비활성, 쓰기 요청에 CSRF 토큰 없음 | S_SERVICE 권한(PFCG, SU53), /IWFND/MAINT_SERVICE와 SICF 상태 확인, `X-CSRF-Token: Fetch`로 토큰 재발급 |
| **404** | 경로 또는 엔티티·키 없음 | URL, 엔티티명($metadata), 키 값 확인 |
| **500** | 서버 에러 | /IWFND/ERROR_LOG와 ST22 확인 |
| **503** | 서비스 불가 | 시스템 기동·과부하 상태 확인 후 재시도 |

### 에러 응답 분석

`code`는 HTTP 상태가 아니라 SAP 메시지 클래스/번호이거나 예외 ID입니다. `transactionid`로 /IWFND/ERROR_LOG에서 같은 요청을 찾습니다. (구조 예시)

```json
{
  "error": {
    "code": "/IWFND/MED/170",
    "message": {
      "lang": "en",
      "value": "No service found for namespace '', name 'SERVICE_NAME', version '0001'"
    },
    "innererror": {
      "transactionid": "xxx",
      "timestamp": "20260415050000.0000000"
    }
  }
}
```

---

## 성능 최적화

### 1. $select로 필드 제한

```
# ❌ 느림: 모든 필드 조회
GET /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV/A_OperationalAcctgDocItemCube?$top=10000

# ✅ 빠름: 필요한 필드만
GET /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV/A_OperationalAcctgDocItemCube
  ?$select=AccountingDocument,PostingDate,AmountInCompanyCodeCurrency
  &$top=10000
```

### 2. $filter로 사전 필터링

```
# ❌ 느림: 모든 거래 조회 후 클라이언트에서 필터
GET /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV/A_OperationalAcctgDocItemCube?$top=100000

# ✅ 빠름: 서버에서 필터
GET /sap/opu/odata/sap/API_OPLACCTGDOCITEMCUBE_SRV/A_OperationalAcctgDocItemCube
  ?$filter=CompanyCode eq '0001' and PostingDate ge datetime'2026-04-01T00:00:00'
  &$top=1000
```

### 3. 페이징 ($top + $skip)

```
# 1000개씩 여러 번 조회 (순서가 바뀌지 않도록 $orderby를 함께 지정)
for page in range(0, 100000, 1000):
    url = f"...?$orderby=AccountingDocument,AccountingDocumentItem&$top=1000&$skip={page}&$format=json"
    results.extend(requests.get(url).json()['d']['results'])
```

### 4. 배치 요청 (Batch Request)

$batch는 서비스마다 따로 있으므로 한 배치에 다른 서비스를 섞을 수 없습니다. POST라서 CSRF 토큰이 필요합니다.

```
POST /sap/opu/odata/sap/API_COSTCENTER_SRV/$batch
X-CSRF-Token: 발급받은_토큰
Content-Type: multipart/mixed; boundary=BATCH_BOUNDARY

--BATCH_BOUNDARY
Content-Type: application/http
Content-Transfer-Encoding: binary

GET A_CostCenter?$filter=ControllingArea%20eq%20'0001' HTTP/1.1
Accept: application/json

--BATCH_BOUNDARY
Content-Type: application/http
Content-Transfer-Encoding: binary

GET A_CostCenter?$filter=ControllingArea%20eq%20'0002' HTTP/1.1
Accept: application/json

--BATCH_BOUNDARY--
```

---

## 망분리 환경에서의 OData

### 문제
- S/4HANA (내부망) → 외부 AI Tool (공개망) 직접 연결 불가

### 해결책: API Gateway (DMZ)

```
┌─────────────────────────────────────┐
│ SAP S/4HANA (내부망)               │
│ /sap/opu/odata/...                 │
└─────────────────────────────────────┘
        ↓ (내부 VPN)
┌─────────────────────────────────────┐
│ API Gateway (DMZ)                   │
│ - OAuth 2.0 검증                    │
│ - Rate Limiting                     │
│ - PII 마스킹                        │
│ - CORS 설정                         │
└─────────────────────────────────────┘
        ↓ (HTTPS, 공개망)
┌─────────────────────────────────────┐
│ AI Tool (외부)                      │
└─────────────────────────────────────┘
```

**구현**: SAP BTP API Management 또는 Apigee

---

## 주요 SAP Note

번호와 제목을 확인한 Note가 아직 없습니다. SAP for Me에서 아래 검색어로 찾으세요.

| 검색어 | 컴포넌트 |
|----------|------|
| `Gateway OData performance` | OPU-GW |
| `/IWFND/ERROR_LOG`의 오류 문구 | OPU-GW |
| `OAuth 2.0 SOAUTH2` | BC-SEC-LGN |

---

## 참고 자료

- [OData 공식 스펙](https://www.odata.org/)
- [SAP Business Accelerator Hub (구 API Hub)](https://api.sap.com/)
- [SAP S/4HANA 도움말](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE)

---

**마지막 업데이트**: 2026-04-15 | **버전**: v2.1.0
