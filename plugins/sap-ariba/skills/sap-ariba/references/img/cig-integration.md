# Ariba CIG (Cloud Integration Gateway) 구성 가이드

## SPRO 경로

S/4 측 SPRO 노드 + 게이트웨이 포털. CIG의 현재 이름은 **SAP Integration Suite, managed gateway for spend management and SAP Business Network**입니다. SPRO 노드 이름은 애드온 버전에 따라 다릅니다.

```
S/4: SPRO → Integration with Other SAP Components → Ariba Cloud Integration Gateway
     (새 버전: Managed Gateway for Spend & Network)
CIG Portal: 프로젝트 → 연결(Connection) / 매핑 / 테스트
S/4: SM59 (HTTP destination) / SOAMANAGER (웹서비스) / SRT_MONI (메시지) / SLG1 (log)
```

## 필수 선행 구성

- [ ] SAP Ariba Cloud Integration Gateway 애드온 설치 (S/4 또는 ECC용)
- [ ] 연결 방식 결정 (직접 연결 또는 Cloud Connector)
- [ ] Ariba Realm + CIG 계정 (test/prod)
- [ ] Communication user / endpoint 자격증명

## 구성 단계 (Configuration Steps)

### 1. S/4 측 add-on 활성
1. SPRO의 애드온 노드 → 기본 설정(General Settings)
2. CIG endpoint URL / 인증 (SM59 destination 또는 SOAMANAGER binding)
3. 전송 문서 활성 (Material, Vendor, PR, PO, Invoice, Confirmation)

### 2. CIG Portal 구성
1. CIG 포털에서 프로젝트 생성 → S/4 시스템 연결 등록 (system ID)
2. Realm 연결 (test→test, prod→prod 엄격 분리)
3. Mapping: Material/Vendor/PR/PO 표준 → Ariba 필드 (커스텀 필요 시 transformation)

### 3. 문서 흐름 활성
1. PR → Sourcing / Procurement (방향별 메시지 유형)
2. PO 송신, Confirmation/Invoice 수신
3. Error handling: retry 정책, 알림

## 구성 검증 (Verification)

- [ ] 연결 테스트 성공 (Cloud Connector 사용 시 연결 상태 정상)
- [ ] Test 문서 1건 end-to-end (S/4 PR → Ariba → PO → S/4)
- [ ] CIG Monitor → Message status에 error 0
- [ ] S/4 SRT_MONI, SLG1에 오류 없음
- [ ] test/prod Realm 혼선 없음 (endpoint 검증)

## 한국 현장 체크

- 사업자등록번호 사용자정의 필드가 Vendor 매핑에 포함됐는지
- 한국 매입 세금코드 ↔ Ariba tax category 매핑
- 국내 공급사 이메일 폴백 전송 설정

## 자주 마주치는 이슈

| 증상 | 1차 확인 |
|---|---|
| PO 공급사 미수신 | Trading Relationship / 전송방식 / CIG 큐 |
| CIG 메시지 실패 | add-on 설정 / 연결(Cloud Connector) 상태 / Realm 혼선 / 매핑 누락 |
