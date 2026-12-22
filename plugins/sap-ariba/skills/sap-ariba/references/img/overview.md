# SAP Ariba 구성 가이드 개요

> Ariba는 클라우드 procurement — 전통 SPRO IMG 없음. 구성은 **Ariba
> Administration**(Realm), **Cloud Integration Gateway(CIG)**, 그리고
> S/4 측 **SAP Ariba Cloud Integration Gateway 애드온** SPRO 노드로 수행합니다.

## 가이드 목록

| 가이드 | 주제 | 대상 |
|---|---|---|
| `cig-integration.md` | Cloud Integration Gateway / ERP add-on / Realm / 메시지 매핑 | 통합 담당 |
| `sourcing-procurement-config.md` | Sourcing/Contract template / Approval / Catalog | 조달 관리자 |
| `supplier-network-onboarding.md` | ANID / Trading Relationship / 공급사 onboarding | 공급사 관리자 |

## 공통 선행 조건

- Ariba Realm 프로비저닝 (test/prod 분리)
- S/4: SAP Ariba Cloud Integration Gateway 애드온 설치·설정
- S/4 ↔ CIG 연결 (직접 연결 또는 Cloud Connector)
- Ariba Network buyer 계정 + 공급사 ecosystem 파악

## ECC vs S/4HANA vs Cloud

- S/4HANA: S/4HANA용 CIG 애드온 + CIG
- ECC: ECC용 CIG 애드온이 따로 있음 — 지원 시나리오는 릴리스별 문서 확인
- S/4HANA Cloud Public Edition: 애드온 없이 표준 통합 사용
- Ariba 자체는 SaaS — Realm 단위 구성

## 참조

- `../ko/quick-guide.md` — Ariba 한국어 퀵가이드
- `../../../sap-mm/skills/sap-mm/SKILL.md` — MM 연동 (PR/PO)
- `../../../sap-integration-cloud/skills/sap-integration-cloud/references/img/` — CIG/CPI 인프라
