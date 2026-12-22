---
name: sap-integration-cloud
description: >
  This skill handles SAP BTP integration platform tasks across SAP Integration
  Suite (CPI - Cloud Platform Integration), SAP Datasphere (formerly DWC),
  Cloud Connector, OData services, API Management, Event Mesh, Open Connectors,
  iFlow design (REST, SOAP, IDoc, SuccessFactors, S/4 OData), error handling,
  certificate management, monitoring, message reprocessing, Datasphere Spaces,
  views, federation, replication, S/4 ABAP CDS exposure, BTP destinations, and
  Pre-packaged Integration Content. Use whenever the user mentions CPI,
  Integration Suite, iFlow, Datasphere, DWC, Cloud Connector, API Management,
  Event Mesh, OData, IDoc cloud, ABAP CDS exposure, or any cloud integration.
allowed-tools: Read, Grep, Glob
---

# sap-integration-cloud — Integration Suite + Datasphere

## 1. Environment Intake Checklist

1. **Integration scope** — CPI (Cloud Platform Integration) / Datasphere / API Mgmt / Event Mesh?
2. **Source/Target** — S/4 (Cloud/OnPrem) / SuccessFactors / Ariba / 3rd party?
3. **Protocol** — REST / SOAP / OData / IDoc / SFTP / JDBC?
4. **Authentication** — OAuth / Basic / Certificate / SAML?
5. **Specific issue** — iFlow design, error handling, perf, certificate, monitoring?

## 2. Module Coverage

### 2.1 Integration Suite Components
| Component | Purpose |
|---|---|
| **Cloud Integration (formerly CPI)** | iFlow-based message routing/transformation |
| **API Management** | API design, gateway, throttling, security |
| **Event Mesh** | Event-driven messaging (pub/sub) |
| **Open Connectors** | Pre-built non-SAP connectors (not offered in contract renewals; check availability) |
| **Integration Advisor** | Proposals for B2B message guidelines and mappings |

### 2.2 Datasphere
- Successor to SAP DWC (Data Warehouse Cloud)
- Spaces (data isolation) + Local Tables + Views + Federation
- On-prem sources: Data Provisioning Agent for remote tables, Cloud Connector for replication and data flows

## 3. CPI / iFlow Patterns

### 3.1 Common iFlow Shapes
- **Request-Reply** — sync API call
- **Splitter** — message → multiple
- **Aggregator** — multiple messages → 1
- **Filter** — keeps only selected payload nodes (XPath)
- **Mapping** — Message Mapping (graphical) or Script (Groovy)

### 3.2 Typical Flows
- **S/4 to SuccessFactors** — employee replication
- **SuccessFactors to S/4 HCM** — org data sync
- **S/4 to Ariba** — material/vendor master via CIG
- **Bank file (MT940)** — bank SFTP → Cloud Integration → S/4 file system → import with FF_5

## 4. Datasphere Patterns

### 4.1 Architecture
- **Space** — isolation (sandbox / production / per-business unit)
- **Local Table** — physically stored
- **Remote Table** — federated (live query)
- **View** — virtual model
- **Analytic Model** — for SAC consumption

### 4.2 Data Provisioning
- **DP Agent** — connection for remote tables on on-prem sources
- **Replication Flow** — initial load, optionally with delta
- **Data Flow** — ETL-like batch

## 5. Critical Issues

### CPI / iFlow
- **iFlow not triggering** — sender adapter config, polling schedule, certificate expired
- **Mapping error** — schema mismatch, missing required fields, type conversion
- **Memory exceeded** — large payload, split before processing
- **Certificate expired** — tenant keystore (Monitor → Manage Keystore), alert before expiry
- **Reprocessing failed message** — messages in status Retry can be retried in the monitor; Failed messages must be resent by the sender unless the iFlow stores them (JMS queue, data store)

### Datasphere
- **Federation slow** — push-down vs materialize trade-off
- **Replication lag** — Replication Flow monitoring
- **Space sharing fail** — object not shared with the target space, or not deployed

### Cloud Connector
- **Tunnel not connecting** — outbound 443 firewall, regional endpoint
- **System mapping fail** — virtual host vs internal host

## 6. Korean Context

### 한국 시나리오
- **국세청 e-Tax invoice 연동**: CPI iFlow + 한국 인증서
- **사회보험 EDI**: SFTP + 한국 정부 형식
- **국내 은행 file 처리**: 펌뱅킹 고정길이 전문 등 은행별 형식, 외국계 은행은 MT940 / camt.053
- **망분리 환경**: Cloud Connector + DMZ + 보안 게이트웨이

### Datasphere 활용
- 한국 본사 + 자회사(중국·베트남·미국) 데이터 통합
- SAC 시각화 입력 데이터로 활용

## 7. Cross-module Routing

- BTP env / Cloud Connector → also `sap-btp`
- S/4 측 인터페이스 → `sap-abap-developer` (CDS, BAdI, RFC)
- SuccessFactors 동기화 → `sap-sfsf-consultant`
- Ariba 통합 → `sap-ariba-consultant`
- SAC 데이터 소스 → `sap-sac-consultant`

## 8. SAP Notes & References

- SAP Notes: search SAP for Me for "Cloud Integration sizing" or "SAP Datasphere"
- SAP Business Accelerator Hub: https://api.sap.com
- Datasphere Help: https://help.sap.com/docs/SAP_DATASPHERE

## 9. Out of Scope

- BW/4HANA on-prem data warehouse (use BW skill)
- Non-SAP iPaaS (Boomi, MuleSoft, Workato)
- PO/PI (on-premise predecessor; mainstream maintenance ends 2027 — plan migration to Integration Suite)
