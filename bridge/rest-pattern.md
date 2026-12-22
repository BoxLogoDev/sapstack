# SAP REST API 통합 패턴

> SAP S/4HANA Cloud + BTP 환경의 REST API 활용 가이드

## 개요

REST는 SAP의 **현대적 통합 표준**입니다. OData도 REST 방식이며, S/4HANA 표준 API는 대부분 OData로 제공됩니다. 이 문서는 REST/JSON 연동 전반을 다룹니다.

## 주요 시나리오

### 1. S/4HANA Cloud Public Edition
- 공개(released)된 API만 사용: OData v2/v4, SOAP
- On-premise처럼 임의의 RFC/BAPI를 호출할 수 없음 (SAP가 제공하는 Communication Scenario 범위만 가능)
- SAP Business Accelerator Hub(구 API Hub): api.sap.com에서 명세 확인

### 2. SAP BTP 서비스
- Identity Authentication (IAS)
- Destination Service
- Connectivity Service (on-premise 연결)
- AI Core / Generative AI Hub

### 3. Custom 확장 (Side-by-Side)
- BTP CAP (Cloud Application Programming) 모델
- Node.js / Java REST 서비스
- SAP HANA Cloud 백엔드

## 인증 방법

### OAuth 2.0
- 가장 일반적
- Authorization Code Flow (UI 통합)
- Client Credentials (서버 간)
- Refresh Token

### Basic Auth
- 간단하지만 보안 약함
- 내부망/테스트만 권장

### X.509 Certificate
- 상호 인증 (mTLS)
- BTP-온프레미스 안전 연결

### API Key
- BTP API Management 통한 발급
- 트래픽 제한 / 사용량 추적

## sapstack 활용 시나리오

### 1. Evidence 자동 수집
- 운영자 권한으로 Read API 호출
- 결과를 Evidence Bundle로 정형화

### 2. Cloud PE 컨설팅
- API Hub에서 사용 가능한 endpoint 분석
- 확장 방식 가이드 (키 유저 확장, 개발자 확장, Side-by-Side)

## 보안 고려사항

### 한국 망분리 환경
- 외부 REST API 호출 제한
- Cloud Connector(BTP Connectivity Service) 활용. 내부망에서 BTP로의 아웃바운드 연결 허용 필요
- 정부/금융권: 별도 망분리 SAP 인스턴스 + 제한적 API 노출

### Rate Limiting
- BTP API Management로 throttling
- 클라이언트 측 retry with exponential backoff

### CORS
- 허용 Origin은 API를 제공하는 쪽에서 제어 (예: API Management의 CORS 정책)
- 브라우저 앱은 application router + BTP Destination을 거치면 같은 Origin이 되어 CORS를 피할 수 있음
- Preflight 요청 처리

## 모니터링

- Integration Suite → API Management의 분석(Analyze) 화면
- 응답 시간, 에러율, 트래픽 패턴
- 알람: PagerDuty/Slack 연동

## 예시 endpoint (S/4HANA Cloud)

```
GET /sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartner
POST /sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrder
GET /sap/opu/odata/sap/API_PURCHASEORDER_PROCESS_SRV/A_PurchaseOrder
```

POST 전에는 GET 요청에 `X-CSRF-Token: Fetch` 헤더를 넣어 토큰을 받고, 받은 토큰과 세션 쿠키를 함께 보냅니다. 토큰이 없으면 403이 납니다.

## 관련 SAP Note
번호를 확인한 Note가 아직 없습니다. SAP for Me에서 API 이름(예: `API_BUSINESS_PARTNER`)과 HTTP 오류 문구로 검색하세요.
