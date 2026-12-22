# Key User Extensibility (Tier 1) — Custom Fields, Logic, CDS Views, Business Objects

## Tier 1 기본 개념

**Tier 1**은 "Key User" (비개발자, 업무 팀장 수준의 기술 이해도)도 사용할 수 있는 확장을 의미합니다. 모두 Fiori 앱에서 만듭니다.

| 카테고리 | Fiori 앱 | 필요한 지식 |
|---------|------|--------|
| **Custom Fields** | Custom Fields | 비개발자 가능 |
| **Custom Logic** | Custom Logic | 제한된 ABAP 문법 기초 |
| **Custom CDS Views** | Custom CDS Views | 데이터 모델 이해 |
| **Custom Business Objects** | Custom Business Objects | 데이터 모델 이해, 로직은 ABAP 기초 |

---

## 1. Custom Fields (필드 확장)

### 1.1 When to Use

- 표준 필드로 부족한 정보 저장
- 추가 비즈니스 컨텍스트 (예: "승인 코드", "프로젝트 ID", "부서별 예산 코드")
- 로직 없이 저장/조회만 하는 경우

### 1.2 How to Create (Fiori 기반)

**Step 1: Fiori 앱 시작**
- **App Name**: "Custom Fields"
- 확장 권한이 있는 business role 필요

**Step 2: Business Context 선택**
예) 구매 전표 헤더 / 구매 전표 아이템. SAP가 제공하는 business context에서만 만들 수 있습니다.

**Step 3: Custom Field 생성** (예시)
```
Business Context:      구매 전표 헤더
Label:                 승인 요청 코드 (번역: Approval Request Code)
Identifier:            YY1_ApprovalCode + business context 접미사
Type:                  Text
Length:                20
```

**Step 4: 사용처 활성화와 Publish**
- "UIs and Reports", 양식(Forms), API 등 **필요한 사용처를 켭니다**. 켜지 않은 곳에는 필드가 나오지 않습니다
- Publish
- 화면에 보이지 않으면 해당 앱에서 UI adaptation으로 필드를 배치합니다

### 1.3 Custom Fields 제약사항

- ✗ 필드 자체에는 검증·계산 로직이 없음 (Custom Logic 사용)
- ✗ Publish 후 타입 변경과 길이 축소 불가 → 처음에 업무 부서와 확정
- ✗ business context가 없는 객체는 확장 불가
- ✓ 텍스트, 숫자, 금액, 수량, 날짜, 체크박스, 코드 리스트 등 지원

### 1.4 Korean Example

**Scenario:** 구매팀이 모든 PO에 "발주 부서코드" (코스트 센터보다 세부 구분)를 추가하고 싶음.

**Solution:** Custom Field on PO Header (코드 리스트 타입)

```
Label:              발주 부서코드
Type:               Code List
Values (예시):
  - 10: 생산관리팀
  - 11: 자재팀
  - 12: 외주팀
  - 13: 수입관리팀
```

**Result:**
- PO 화면에 "발주 부서코드" 필드 배치 (UI adaptation)
- 사용처를 켠 리포트와 API에서 조회 가능

**Limitation:**
- "부서코드가 비면 저장 차단" 같은 로직은 Custom Logic (2장) 필요

---

## 2. Custom Logic (검증 & 계산)

### 2.1 When to Use

- Validation: "이 필드가 비면 저장 차단"
- Calculation: 다른 값에서 커스텀 필드 자동 계산
- Default values: 생성 시 기본값 제안

### 2.2 기술: 릴리즈된 클라우드 BAdI

Custom Logic은 SAP가 **릴리즈한 BAdI**를 웹 에디터에서 구현하는 방식입니다. 언어는 제한된 ABAP이고, 읽기·변경 가능한 데이터는 BAdI 인터페이스가 정합니다.

**Logic Flow (예: 구매오더 체크 BAdI):**
```
PO Create/Edit Input
  ↓
SAP 표준 로직이 BAdI 호출
  ↓
구현 로직 실행 → 오류 메시지 반환 시 저장 차단
  ↓
메시지 없음 → 저장
```

### 2.3 Custom Logic 개발 (Step by Step)

**Step 1: BAdI 선택**

"Custom Logic" 앱에서 business context와 BAdI를 고릅니다. 앱의 문서에서 호출 시점, 파라미터, 필터를 먼저 확인합니다.

**Step 2: 로직 작성** (스케치 — 파라미터 이름은 BAdI마다 다름)

```abap
IF purchaseorder-yy1_approvalcode IS INITIAL.
  " BAdI의 메시지 테이블에 오류 메시지 추가
ENDIF.
```

**Step 3: 테스트**

- 앱의 테스트 기능으로 입력값을 넣고 결과 확인
- 저장(draft) 상태에서 확인한 뒤 Publish

**Step 4: 이관**

- Export Software Collection으로 내보내고 다음 시스템에서 import
- 로직이 쓰는 커스텀 필드도 같은 collection 또는 먼저 이관

**제약:** 릴리즈되지 않은 테이블·함수·클래스 접근 불가, 표준 테이블 직접 쓰기 불가, `COMMIT WORK` 불가. 데이터는 릴리즈된 CDS 뷰에서 `SELECT`로 읽습니다.

### 2.4 Korean Example: PO Quantity Validation

**Scenario:** 구매팀 정책(예시) — "PO 수량은 계약 수량의 120% 초과 불가"

```abap
" 스케치: contract_quantity는 릴리즈된 계약 CDS 뷰에서 읽은 값
DATA(max_quantity) = contract_quantity * '1.2'.
IF purchaseorderitem-orderquantity > max_quantity.
  " 오류 메시지: '발주 수량이 계약 수량의 120%를 초과합니다'
ENDIF.
```

**Result (예시 값):**
- 발주 1200, 계약 900 → 한도 1080 초과 → 오류 메시지, 저장 차단
- 계약 초과납품 허용 등 표준 설정으로 가능한지 먼저 확인

---

## 3. Custom CDS Views (분석 & 리포팅)

### 3.1 When to Use

- 표준 리포트로 부족한 분석
- Data cube (measure + dimension)
- 외부 시스템에 읽기용 OData 제공

**예:**
- "월별 구매 금액 vs. 예산 비교"
- "카테고리별 공급자 성과 scorecard"
- "코스트 센터별 지출 현황"

### 3.2 CDS Analytics View 구조

앱에서 화면으로 정의합니다. 구성 요소:

```
Primary data source:  릴리즈된 CDS 뷰 (예: 구매오더 아이템 cube 뷰)
Associations:         공급업체, 코스트 센터 등 dimension 뷰
Elements:             key, dimension, measure(집계), 계산 필드
Filters:              기간, 회사코드 등
Scenario:             Standard CDS View / Analytical / External API
```

### 3.3 배포 및 소비

**Deployment:**
1. "Custom CDS Views" 앱에서 생성 → Publish
2. 분석용이면 "Custom Analytical Queries" 앱에서 query 작성
3. 외부 제공이면 Custom Communication Scenario → Communication Arrangement
4. Software collection으로 이관

**Consumption:** Fiori 분석 앱, SAP Analytics Cloud, OData를 읽는 외부 도구

### 3.4 한국 예제: 월별 부가세 분석

**Scenario:** 회계팀이 "월별 부가세 매입/매출 현황" 조회 필요

**설계:**
- Data source: 세금 항목을 제공하는 릴리즈된 CDS 뷰 (View Browser 앱에서 검색)
- Dimension: 회계기간, 회사코드, 세금코드
- Measure: 과세표준, 세액
- 납부세액 = 매출세액 - 매입세액 (query에서 계산)

신고용 숫자는 표준 부가세 신고 리포트를 기준으로 하고, 이 뷰는 분석용으로만 씁니다.

---

## 4. Custom Business Objects (Transactional Entities)

### 4.1 When to Use

- SAP 표준 객체로 모델링 불가능
- 새로운 비즈니스 엔티티 (예: "내부 서비스 요청", "보조금 신청")
- 생성·조회·수정·삭제가 필요한 단순 객체

### 4.2 기술: 앱이 생성하는 객체

앱이 정의에서 저장 테이블, OData 서비스, UI를 생성합니다. 복잡한 동작이 필요하면 개발자 확장(Tier 3)에서 RAP(ABAP RESTful Application Programming Model)로 직접 만듭니다.

```
Fiori UI (생성)
  ↓
OData 서비스 (생성)
  ↓
Custom Business Object (노드, 필드, 로직)
  ↓
Database (생성된 커스텀 테이블)
```

### 4.3 Custom Business Object 개발 (예: Service Request)

**Step 1: Root 노드**

| 필드 | 타입 |
|---|---|
| Request ID | Text (key) |
| Request Date | Date |
| Requester | Text |
| Title / Description | Text |
| Status | Code List (New / In Process / Completed) |
| Priority | Code List (High / Medium / Low) |

**Step 2: Child 노드 (Items)** — 품목 번호, 설명, 예상 시간, 담당자

**Step 3: 생성 옵션** — UI, 서비스, 백엔드 생성 여부 선택 후 Publish

**Step 4: 로직** — 변경 후(determination)와 저장 전(validation) 시점에 제한된 ABAP으로 작성. 예: Priority가 비면 Medium으로 채움

**Step 5: UI 노출** — 생성된 UI를 business catalog에 확장으로 추가하고 business role에 할당

**Deployment:** Software collection으로 이관

---

## Tier 1 vs. Tier 2/3 결정 기준

### 의사결정 플로우차트

```
START: 새로운 확장 필요?
  ↓
Q1: Custom Fields로 충분?
  ├─→ YES → TIER 1 CUSTOM FIELDS ✓
  ├─→ NO → Q2로
  
Q2: 검증·계산이 필요하고 릴리즈된 BAdI가 있는가?
  ├─→ YES → TIER 1 CUSTOM LOGIC ✓
  ├─→ NO → Q3로
  
Q3: 분석/리포팅만?
  ├─→ YES → TIER 1 CUSTOM CDS VIEW ✓
  ├─→ NO → Q4로
  
Q4: 단순한 신규 객체?
  ├─→ YES → TIER 1 CUSTOM BUSINESS OBJECT ✓
  ├─→ NO → Q5로
  
Q5: 외부 시스템 통합, 별도 사용자, 별도 수명주기?
  ├─→ YES → TIER 2 (BTP side-by-side)
  ├─→ NO → Q6로
  
Q6: SAP 데이터에 밀착한 복잡한 로직, 자체 RAP 객체?
  ├─→ YES → TIER 3 (On-Stack ABAP Cloud, 3-system landscape 필요)
  └─→ NO → Fit-to-Standard 재설계
```

---

## 참고

- 모든 Tier 1 항목은 Test에서 확인한 뒤 software collection으로 Production에 이관합니다
- 되돌리기: 자동 rollback은 없습니다. 이전 상태로 고친 새 버전을 다시 이관합니다. 이미 저장된 커스텀 필드 값은 별도로 정리해야 합니다

## SPRO 경로

Cloud PE — 전통 SPRO IMG 미해당. Key User 확장은 in-app 도구로 수행:

```
Fiori Launchpad → Custom Fields / Custom Logic (Tier 1)
Fiori Launchpad → Custom Business Objects / Custom CDS Views
Fiori Launchpad → Export Software Collection → 다음 시스템에서 import
```

## 구성 단계 (Configuration Steps)

1. **Custom Field**: "Custom Fields" 앱 → 필드 추가 → 사용처 활성화 → Publish
2. **Custom Logic**: "Custom Logic" 앱 → 릴리즈된 BAdI 구현 → 테스트 → Publish
3. **Custom CDS View**: "Custom CDS Views" 앱 → analytics/API 노출
4. **Custom Business Object**: 노드·필드 정의 → UI/서비스 생성
5. **이관**: Export Software Collection → Test 검증 → Production import

## 구성 검증 (Verification)

- [ ] Custom Field가 대상 UI/리포트/API에 노출
- [ ] Custom Logic이 의도한 시점과 채널(앱, API)에서 실행
- [ ] 메이저 릴리스 전 deprecated API 사용 여부 점검
- [ ] 되돌리기 방법(이전 버전 재이관) 확인

## 참고

관련: `overview.md`, `../best-practices/governance.md`
