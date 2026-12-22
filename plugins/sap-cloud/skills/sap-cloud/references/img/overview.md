# Cloud ALM — SAP S/4HANA Cloud PE 구성 가이드 개요

## Cloud PE와 SPRO의 근본적 차이

**ECC / On-Premise S/4HANA:**
- SPRO (Customizing) → T-code로 설정 → Transport로 배포

**Cloud PE:**
- SPRO·SM30 접근 없음
- 대신 **SAP Central Business Configuration(CBC)** 에서 범위(scope item)와 조직 구조를 정하고 구성 활동을 수행
- 표준 프로세스는 SAP Best Practices 콘텐츠로 미리 구성됨

---

## Cloud PE "IMG" 개념 재정의

Cloud PE에서는 classic IMG (SPRO) 개념이 없습니다. 대신:

### 1. **Pre-Configured Settings** (SAP가 제공, 구조 변경 불가)
- 표준 프로세스와 scope item
- 국가 버전 콘텐츠 (세금 절차 등)
- 표준 전기 로직

→ **Fit-to-Standard 워크숍에서 검토하고, 활성화할 범위를 고릅니다**.

### 2. **Customizable Settings** (고객이 구성)
- 조직 구조: 회사코드, 플랜트, 판매조직, 구매조직 (CBC)
- 세부 구성: 지급조건, 허용한도, 전표유형 등 CBC가 제공하는 구성 활동
- 앱으로 관리하는 항목: 코스트 센터, 프로핏 센터, G/L 계정, 전기 기간, 환율, 플렉시블 워크플로우, business role

→ **CBC 또는 해당 Fiori 앱에서 제공하는 활동 안에서만** 바꿀 수 있습니다.

### 3. **Non-Modifiable Items** (절대 수정 불가, Clean Core)
- 표준 테이블과 표준 코드
- 표준 필드 정의 (Custom Fields로 추가만 가능)
- classic exit (SMOD / CMOD) 없음

→ **Fit-to-Standard 재설계 또는 Tier 1/2/3 확장으로만** 대응합니다.

---

## Cloud PE 설정 흐름

### Phase 1: Pre-Go-Live (Fit-to-Standard 워크숍)

```
1. SAP 표준 프로세스 검토 (starter/trial 환경 데모)
   ↓
2. 고객 현재 프로세스와 gap 분석 (Delta Design)
   ↓
3. 결정: Fit (변경 없음) / Extend (확장) / Workaround (수동)
   ↓
4. CBC에서 scope·조직 구조·구성 활동 수행
   ↓
5. 확장이 필요한 항목만 개발 (Tier 1/2/3)
   ↓
6. 테스트 및 Go-live
```

### Phase 2: Operations (Post Go-Live)

```
메이저 릴리스 일정 확인 (연 2회: 2월, 8월)
   ↓
What's New / FSD (Feature Scope Description) 검토 (새 기능, deprecation, 변경)
   ↓
Test 시스템 업그레이드 (SAP 수행) → 회귀 테스트, 확장 점검
   ↓
Production 시스템 업그레이드 (SAP 수행, 일정은 SAP 공지 기준)
   ↓
새 기능 활성화 여부 결정
```

---

## 주요 설정 항목 (Cloud PE에서 변경 가능한 것)

아래 표는 어디서 다루는지의 요약입니다. 앱 이름과 제공 범위는 릴리스마다 다르니 SAP Fiori Apps Reference Library와 CBC에서 확인하세요.

### Financial Accounting (FI)

| 항목 | 어디서 | 설명 |
|------|----------|------|
| 회사코드 (Company Code) | CBC 조직 구조 | 구성 확정 후에는 변경이 제한됨 |
| Cost Center | Manage Cost Centers | 생성, 수정. 계층은 Manage Global Hierarchies |
| Profit Center | Manage Profit Centers | 생성, 수정 |
| GL 계정 (General Ledger) | Manage G/L Account Master Data | 신규 계정 생성, 계정 결정 연결 |
| 기간 제어 | Manage Posting Periods | 전기 기간 열기·닫기 |
| 환율 (Exchange Rate) | Currency Exchange Rates, 업로드 앱 | 수동 입력 또는 연동 |
| 부가세 (Tax Code) | CBC 세금 구성 활동 | 국가 버전 콘텐츠 기반 |
| 권한 분리 (SoD) | Maintain Business Roles | Create ≠ Approve ≠ Post로 role 설계 |

### Materials Management (MM)

| 항목 | 어디서 | 설명 |
|------|----------|------|
| 플랜트, 저장위치, 구매조직 | CBC 조직 구조 | |
| 자재 마스터 | Manage Product Master Data | 자재 유형은 제공된 구성 활동 범위 |
| 구매 승인 | Manage Workflows for Purchase Orders 등 | 플렉시블 워크플로우 |
| 송장 허용한도 | CBC 구성 활동 | |

### Sales & Distribution (SD)

| 항목 | 어디서 | 설명 |
|------|----------|------|
| 판매조직, 유통경로 | CBC 조직 구조 | |
| 가격 조건 | Manage Prices - Sales 및 조건 레코드 앱 | |
| 인코텀즈, 출하 조건 | CBC 구성 활동 | |

### Planning & Production

| 항목 | 어디서 | 설명 |
|------|----------|------|
| MRP | Monitor Material Coverage 등 MRP 앱 | MRP Live 기반 |
| BOM | Maintain Bill of Material | 신규 생성, 수정 |
| 라우팅 (Routing) | 라우팅 관리 앱 | 작업 공정 정의 |

---

## Fit-to-Standard 워크숍에서 검토할 항목 (체크리스트)

### 1. Financial & Legal

- [ ] 회사코드 구조 (모회사 1개 vs. 자회사 여러 개)
- [ ] 회계연도 변형 (calendar vs. fiscal year)
- [ ] 통화 (단일 vs. multi-currency + parallel currency for reporting)
- [ ] 부가세 (과세 10%, 영세율, 면세, 불공제 매입세액)
- [ ] 원천세 (공급업체 지급분)
- [ ] 회계 원칙 (K-IFRS와 현지 기준 병행 시 parallel ledger)

### 2. Organizational Setup

- [ ] 회사별 Cost Center 계층 (부서→팀→개인)
- [ ] Profit Center 할당 (BU별 P&L 책임)
- [ ] 구매 조직 (중앙집중식 vs. 분산식)
- [ ] 판매 조직 (지역별 vs. 제품별)
- [ ] 제조 공장 (다중 공장 vs. 단일 공장)

### 3. Process Workflows

- [ ] PO approval (1단 vs. 다단 승인)
- [ ] Invoice approval (자동 vs. 수동)
- [ ] PR (구매요청) 필수 vs. 선택
- [ ] GR 기준 송장검증 여부
- [ ] AR/AP aging 리포트 요건

### 4. Customization Needs (문제가 될 만한 것)

- [ ] 현재 custom Z-tables (Customer-specific data model)
- [ ] 현재 custom workflows (classic SWDD)
- [ ] 현재 data validation (SMOD/CMOD exits)
- [ ] External integrations (legacy systems, EDI/IDoc)
- [ ] Special reporting (ABAP custom reports)

→ 각각에 대해 **Fit (표준으로 해결) vs. Extend (Tier 1/2/3 확장)** 결정.

---

## Cloud ALM의 역할 (생명주기 관리)

Cloud ALM은 구현(프로세스·과제·테스트 관리)과 운영(통합·잡·헬스 모니터링)을 다루는 도구입니다. 변경 자체는 시스템의 이관 도구로 움직입니다. Cloud PE 고객에게는 STMS가 없습니다.

### 구성 항목별 배포 방식

| 변경 유형 | 배포 방식 |
|---|---|
| 마스터 데이터 (cost center, GL account) | Fiori 앱에서 직접 유지보수 (이관 대상 아님) |
| 비즈니스 구성 | CBC → 개발 시스템 → 커스터마이징 트랜스포트로 Test → Production |
| Key User 확장 (Custom Fields, Logic, CDS, CBO) | Export Software Collection → 다음 시스템에서 import → Production으로 전달 |
| 개발자 확장 (Tier 3) | ADT에서 트랜스포트 요청 릴리즈 → Test import → Production |
| BTP 앱 (Tier 2) | BTP CI/CD 또는 SAP Cloud Transport Management |
| SAP 릴리스 | SAP가 일정에 따라 적용 (Test 먼저, Production 나중) |

---

## Cloud PE 멀티 테넌트 환경

### 표준 랜드스케이프 (3-system landscape)

```
Development 시스템
   ├─ customizing 테넌트 (비즈니스 구성, Key User 확장)
   └─ development 테넌트 (개발자 확장)
   ↓ 이관
Test 시스템 (기능 테스트, 릴리스 업그레이드 사전 검증)
   ↓ 이관
Production 시스템 (운영, 실데이터)
```

초기 고객 중에는 2-system landscape(Quality / Production)를 쓰는 곳도 있습니다. 개발자 확장은 3-system landscape가 전제입니다.

---

## 기간마감 자동화 (Korean Specific)

Cloud PE의 월마감은 개별 Fiori 앱과 잡으로 수행합니다. 여러 회사코드의 마감 태스크를 묶어 관리하려면 별도 솔루션인 **SAP S/4HANA Cloud for advanced financial closing**을 검토하세요.

| 마감 단계 | Cloud PE에서 하는 방법 |
|---|---|
| 부가세 신고 자료 | 국가 버전의 신고 리포트 (SAP Document and Reporting Compliance 등 scope 확인) |
| 외화평가 (FX revaluation) | Perform Foreign Currency Valuation 앱 (잡 예약 가능) |
| GR/IR 정리 | Reconcile GR/IR Accounts 앱 |
| 잔액 이월 (연 1회) | Carry Forward Balances 앱 |
| Consolidation (연결결산) | Group Reporting (scope item) |

소요시간과 마감 완료일은 회사 규모와 프로세스에 따라 다릅니다.

---

## 참고

- 자세한 Tier 1/2/3 구현: `key-user-extensibility.md`
- Fit-to-Standard 워크숍 진행: `fit-to-standard.md`
- 릴리스 관리: `../best-practices/governance.md`
