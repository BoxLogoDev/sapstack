# Fit-to-Standard 방법론 — Cloud PE 구현 워크숍 절차

## Fit-to-Standard의 핵심 목표

"아무것도 커스터마이징하지 말고, 프로세스를 SAP 표준에 맞춰라"

- **최소 확장**: 꼭 필요한 것만 Tier 1/2/3 추가
- **장기 유지보수성**: 확장이 적을수록 릴리스 업그레이드 영향도 낮음
- **빠른 구현**: 표준 프로세스는 pre-configured → 설정만 하면 됨
- **낮은 비용**: 커스텀 개발 최소화

---

## Fit-to-Standard 워크숍 구조 (3일)

일정과 시간은 예시입니다. SAP Activate에서는 Explore 단계에서 scope item별로 진행합니다.

### **Day 1: Current State Assessment (현재 상태 분석)**

#### Phase 1.1: 고객 프로세스 맵핑 (2시간)

**목표:** 현재 프로세스를 도식화 (swimlane diagram)

**참여자:**
- Business Owner (finance/procurement/supply chain director)
- Process Owner (team lead)
- SAP 컨설턴트 (facilitator)
- IT (technical feasibility check)

**방법:**
1. "Purchase-to-Pay (P2P)" 프로세스 그리기
2. 각 단계의 책임자 표시 (department / role)
3. 시스템 호출 (ERP, legacy system, manual, email)
4. 현재 pain points 기록

**예 (Korean PO Process):**
```
구매팀 → 구매요청 입력 (PR)
   ↓
예산팀 → 예산 확인 & 승인 (manual email or workflow?)
   ↓
구매팀 → PO 생성 (SAP or legacy MAPICS?)
   ↓
공급자 → Invoice 제출 (EDI, email, web portal?)
   ↓
창고/검수 담당 → 인수/검품 (GR)
   ↓
회계팀 → Invoice match
   ↓
회계팀 → Payment (F110 자동 또는 manual?)
   ↓
경영진 → Monthly Close (cash flow report 필요?)
```

#### Phase 1.2: 커스터마이징 목록화 (2시간)

**목표:** 현재 사용 중인 모든 커스텀 항목 리스트업

**체크리스트:**

| 영역 | 확인 항목 | 예시 |
|------|---------|------|
| **Custom Tables** | Z-table 존재? | ZEMPLOYEE_CUSTOM, ZPROJECT_COST, ... |
| **Custom Fields** | 표준 테이블에 추가 필드? | 예: ZSUPPLIER_ID in EKKO (PO header) |
| **ABAP Programs** | Custom reports / interfaces? | ZMM_PO_ANALYSIS (monthly report) |
| **Function Exits (SMOD/CMOD)** | Standard function 후킹? | MM06E005 (PO customer fields/checks) |
| **Workflows (SWDD)** | Custom workflow? | 3단 승인 (draft→manager→cfo) |
| **Interfaces/Integrations** | External system calls? | Legacy MAPICS → SAP via EDI/IDoc |
| **Data Validation** | Custom checks? | "PO qty <= contract qty" |
| **Reports** | Custom Fiori apps? | "Monthly spend by cost center" |

**Output:** Spreadsheet

```
Priority | Component      | Current Tech  | Cloud PE Possible? | Gap (Fit/Extend/WA)
---------|------------------|---------------|-------------------|------------------
High    | 3-Tier PO Approval | SWDD workflow | YES (std workflow) | FIT
High    | GR from PO auto  | Custom exit   | 확인 필요          | 표준 구성 확인
Medium  | Vendor scorecard | ABAP report   | YES (CDS analytics)| Extend (Tier 1 CDS)
Low     | Email to vendor  | custom Z-func | YES (output mgmt)  | FIT
```

#### Phase 1.3: 현재 상태 요약 문서 작성 (1시간)

**작성 (가상 고객 예시):**

```
CURRENT STATE ASSESSMENT (예시)
===================================

1. Deployment Model
   - Current: SAP ECC 6.0 (on-premise)
   - Target: Cloud PE <릴리스>

2. Organizational Structure
   - 회사코드, 플랜트, 코스트 센터 계층

3. Key Modules in Scope
   ✓ MM (Materials Management) — Purchasing, Inventory
   ✓ FI (Financial Accounting) — GL, AP, AR, AA
   ✓ SD (Sales) — Orders, Billing
   ✗ PM (Plant Maintenance) — out of scope
   ✗ PP (Production Planning) — future phase

4. Current Customizations (High Impact)
   a) Approval Workflow (3-level PO approval)
      - Current: SWDD classic workflow
      - Impact: 플렉시블 워크플로우로 재구성
   
   b) Vendor Scorecard (Procurement)
      - Current: Custom Z-table + manual ABAP report
      - Impact: 표준 공급업체 평가 앱 확인, 부족하면 CDS analytics
   
   c) EDI Interface (Purchasing)
      - Current: IDoc-based (ORDERS, segments E1EDK01, E1EDP01)
      - Impact: 릴리즈된 통신 시나리오(API/SOAP/IDoc) + Integration Suite로 재설계

5. Pain Points (User Feedback)
   - 월마감이 오래 걸림
   - 예산 현황이 월 배치라 실시간이 아님

6. Initial Assessment
   - 커스텀 항목 수, Fit / Extend / 폐기 후보 수
```

---

### **Day 2: Future State & Gap Analysis**

#### Phase 2.1: SAP Cloud PE 표준 프로세스 데모 (3시간)

**목표:** "SAP는 어떻게 하는가?" 이해

**방법:**
- SAP 컨설턴트가 starter 또는 개발 시스템에서 live demo
- P2P (Purchase-to-Pay) end-to-end 시연
  - PR creation
  - PO generation (sourcing, contract reference)
  - GR (goods receipt)
  - Invoice receipt & matching
  - Payment (automatic payment)

**Key Takeaway:** 고객이 "아, 우리와 다르지 않네" 또는 "이건 우리가 못 쓰겠어" 깨달음

**예 (Standard SAP PO Workflow):**

```
1. PR (Purchase Requisition) — 요청자 생성 또는 MRP 생성
2. PO (Purchase Order) — PR에서 전환
   ├─ Approval workflow (구성 시)
   └─ GR-based invoice verification 지시자
3. Goods Receipt (GR) — 창고 입고
4. Supplier Invoice (Create Supplier Invoice 앱)
   ├─ Three-way match: PO ↔ GR ↔ Invoice
   └─ Tolerance check (금액, 수량)
5. Payment (Manage Automatic Payments 앱)
   ├─ Due date와 할인 계산
   └─ Payment method selection
```

#### Phase 2.2: Delta Design — Gap Analysis (2시간)

**방법:** Spreadsheet로 고객 요구사항 vs. SAP 표준 비교 (예시)

| 요구사항 / 프로세스 | 고객 현재 | Cloud PE 표준 | 분류 | Tier |
|----------|---------|-----------|------|------|
| **PO Approval** | 3단 (구매→관리→회계) | 플렉시블 워크플로우로 다단 승인 | FIT | - |
| **GR-based IV** | GR 필수 후 Invoice | GR 기준 송장검증 지원 | FIT | - |
| **Vendor Performance** | 월별 scorecard (Z-table) | 공급업체 평가 앱 확인 | FIT 또는 EXTEND | Tier 1 (CDS) |
| **EDI Integration** | Outbound PO to vendor (IDoc) | 릴리즈된 통신 시나리오 | EXTEND | Integration Suite |
| **Tax Reporting** | Monthly VAT summary | 국가 버전 신고 리포트 확인 | FIT | - |
| **Fixed Asset Tagging** | Custom asset ID prefix | 자산번호·재고번호 필드 활용 | FIT | - |
| **Cost Center Split** | Multi-CC per PO item | 복수 계정지정 지원 | FIT | - |

#### Phase 2.3: Delta Design 문서 작성 (1시간)

**문서 포맷 (예시):**

```
DELTA DESIGN DOCUMENT
====================
1. PROCESSES FITTING STANDARD
   Process: Purchase Order Processing
   Current State: 3-level approval
   SAP Standard: Flexible workflow
   Decision: FIT — 구성만

2. REQUIRED EXTENSIONS (TIER 1/2/3)
   a) VENDOR PERFORMANCE SCORECARD
      Path: 표준 평가 앱 확인 → 부족분만 Tier 1 Custom CDS View
      Deployment: Software collection → Test → Production
   b) EDI INTEGRATION (Outbound PO to Vendors)
      Path: 릴리즈된 API/통신 시나리오 + Integration Suite, 또는 EDI 사업자
      Dependency: 공급업체 준비 상태
   c) SUBSIDY TRACKING (정부지원금)
      Path: Tier 1 Custom Field (코드 리스트) + Custom CDS View

3. WORKAROUNDS (MANUAL STEPS)
   Process: Legacy Budget System Integration
   Workaround: 정기 추출 → 예산팀 전달, 이후 API 연동

4. IMPLEMENTATION ROADMAP
   단계, 게이트, 담당자, 날짜

5. EFFORT & COST SUMMARY
   항목별 공수와 비용은 견적 근거와 함께 기록

6. RISK ASSESSMENT
   Risk | Likelihood | Impact | Mitigation
   EDI vendor readiness | Medium | High | 조기 협의, 파일럿
   Release upgrade | Low | Medium | Test 시스템에서 회귀 테스트
```

---

### **Day 3: Delta Design Finalization & Recommendations**

#### Phase 3.1: 기술 리뷰 (1시간)

- Tier 1/2/3 선택 기준 재확인
- 각 커스텀의 기술 가능성 평가 (릴리즈된 BAdI·API 존재 여부)
- 아키텍처 (BTP integration, API usage, data flow) 검토

#### Phase 3.2: 비용/일정 추정 (1시간)

각 커스텀별:
- Development effort (days)
- Testing effort (days)
- Deployment risk (low/medium/high)
- Post-go-live support effort

#### Phase 3.3: Executive Recommendation (1시간)

최종 결정 매트릭스 (예시):

| Extension | Fit/Extend | Tier | Business Value | Recommendation |
|-----------|-----------|------|---------------|-----------------|
| Vendor Scorecard | Extend | 1 | HIGH | GO |
| EDI Integration | Extend | 2 | HIGH | Defer to Phase 2 |
| Subsidy Tracking | Extend | 1 | MEDIUM | GO |

---

## Fit-to-Standard 성공 지표

목표값은 프로젝트에서 정합니다. SAP가 정한 기준은 없습니다.

| 지표 | 측정 방법 |
|------|----------|
| **Extension Footprint** | 확장 수, Tier별 분포 |
| **Time-to-Go-Live** | Project timeline |
| **Release Readiness** | 업그레이드 회귀 테스트 소요일 |
| **User Adoption** | 앱 사용 현황 |
| **System Stability** | Production incident count |

---

## SPRO 경로

Cloud PE(Public Edition) — 전통 SPRO IMG 미해당. Fit-to-Standard는
**구현 방법론**이며, 실제 구성은 SAP Central Business Configuration(CBC)에서,
프로젝트·테스트 관리는 Cloud ALM에서 수행:

```
SAP Central Business Configuration → Scope → Configure
Cloud ALM → Implementation (Processes / Tasks / Test Management)
```

## 구성 단계 (Configuration Steps)

1. **Scoping**: CBC에서 country/industry/scope item 선택
2. **Fit-to-Standard 워크숍**: 표준 프로세스 시연 → gap 식별 (위 워크숍 구조 참조)
3. **Configuration**: CBC 구성 활동
4. **Extension 결정**: gap을 Tier 1/2/3로 분류 (`key-user-extensibility.md`)
5. **Iteration**: Test 시스템 검증 → Production 이관 (software collection / 트랜스포트)

## 구성 검증 (Verification)

- [ ] CBC scope가 비즈니스 요구를 커버 (gap 목록 0 critical)
- [ ] 표준 프로세스 end-to-end 테스트 통과 (Test 시스템)
- [ ] 확장(Tier 1/2/3)이 릴리스 업그레이드 영향도 평가 완료
- [ ] User adoption / system stability KPI 목표 설정 (위 표 참조)

## 참고

- `overview.md` — Cloud PE 구성 개요
- `key-user-extensibility.md` — Tier 1/2/3 기술 상세
- `../best-practices/governance.md` — Release governance
