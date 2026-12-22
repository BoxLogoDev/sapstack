# SAP CPI (Cloud Integration) 패턴

> SAP Integration Suite의 핵심 — Cloud Integration (구 HCI)

## 개요

CPI는 SAP의 **하이브리드 통합 플랫폼**으로, 클라우드/온프레미스 시스템 간 메시지 변환 및 라우팅을 담당합니다.

## 핵심 개념

### iFlow (Integration Flow)
- BPMN 2.0 기반 시각적 플로우 디자인
- Sender → Processing → Receiver 흐름
- Adapter, Splitter, Mapper, Router 등 구성

### Adapter
- HTTPS, SFTP, OData, IDoc, SOAP, AMQP, JMS, AS2
- ERP 연결: SAP S/4HANA OData, SOAP, IDoc, RFC(Receiver 전용)

### Mapping
- Message Mapping (그래픽 매핑, 표준/사용자 함수)
- XSLT Mapping (XSLT 스타일시트)
- Operation Mapping (SAP PI/PO에서 가져온 매핑 재사용)
- Groovy / JavaScript 사용자 정의

### Security Material
- 자격증명 저장소
- OAuth tokens, certificates, SSH keys
- Vault 형태 (암호화)

## 표준 시나리오

### 1. SuccessFactors Employee Central → S/4HANA 직원 복제
- Timer 시작 이벤트 (주기 실행)
- CompoundEmployee API 호출 (직원 변경 추출)
- Mapping (SF schema → S/4 schema)
- S/4HANA로 송신

### 2. 외부 EDI → S/4HANA 판매 오더
- AS2 Sender 어댑터로 수신
- EDI X12/EDIFACT 변환
- IDoc ORDERS05 생성
- S/4HANA로 송신

### 3. SAP Concur → S/4HANA 비용 전기
- 표준은 SAP Concur 네이티브 연동(SAP 쪽에서 전기 문서를 가져옴)이며, 아래는 커스텀 iFlow 예시
- Concur 전기 데이터 수신
- Mapping (Concur → FI document)
- BAPI 호출 (BAPI_ACC_DOCUMENT_POST + BAPI_TRANSACTION_COMMIT)

## 진단 T-codes / Tools

| Tool | 용도 |
|------|------|
| CPI Web UI > Monitor | 메시지 처리, 배포된 iFlow, Security Material 관리 |
| CPI Web UI > Design | iFlow 설계, 배포 |
| BTP Cockpit > CPI Subscription | 인스턴스 관리 |
| Cloud ALM | E2E 모니터링 |

## sapstack 활용

### iFlow 오류 자동 진단

1. **증상**: "어제부터 EDI 주문이 SAP에 도달하지 않아요"
2. **Evidence 수집**:
   - CPI Monitor에서 24시간 메시지 export
   - 실패 메시지 logs (TRACE 레벨)
   - Receiver SAP 측 IDoc 상태
3. **가설**:
   - A: CPI iFlow 매핑 오류
   - B: Receiver SAP 시스템 다운
   - C: 인증 만료 (OAuth token)
4. **Verify**:
   - A 검증: 매핑 결과 비교 (input vs output)
   - C 검증: Security Material 만료일 확인

## 공통 오류 패턴

### "Connection refused" (Receiver Adapter)
- 원인: 대상 시스템 다운 또는 방화벽
- 해결: Receiver 시스템 health check, 온프레미스 대상이면 Cloud Connector 연결 확인

### "Mapping error" (Message Mapping)
- 원인: Source XML 구조 변경, 필수 필드 누락
- 해결: Trace 활성화 → 입출력 비교

### "Authentication failed" (OAuth)
- 원인: Token 만료 또는 자격증명 변경
- 해결: Security Material 갱신

### "Throttling exceeded"
- 원인: BTP API Management rate limit 초과
- 해결: 배치 크기 축소, 호출 간격 증가

## 보안 고려사항

- TLS 1.2+ 의무
- 인증서 만료 모니터링 (자동 알림)
- Sensitive data masking in logs
- BTP 역할 컬렉션: Integration_Provisioner(기능 활성화), PI_Administrator, PI_Integration_Developer, PI_Business_Expert, PI_Read_Only

## 한국 환경

### 망분리 시
- CPI(클라우드)에서 온프레미스 SAP으로 직접 연결 불가
- 해결: Cloud Connector(SCC). 내부망에서 BTP로 나가는 터널을 열므로 아웃바운드 HTTPS 허용이 필요
- 아웃바운드도 막힌 환경: DMZ 구간 중계 서버 또는 파일 연계

### 한국 SaaS 연동
- 이카운트 (ECOUNT)
- 비즈플레이 (BizPlay) 카드비 정산
- 한국 은행 API (오픈뱅킹)
- 관세청 UNI-PASS

## 관련 SAP Note
번호를 확인한 Note가 아직 없습니다. SAP for Me에서 Message Processing Log의 오류 문구로 검색하세요.
- 컴포넌트: LOD-HCI-PI (Cloud Integration), BC-MID-SCC (Cloud Connector)
