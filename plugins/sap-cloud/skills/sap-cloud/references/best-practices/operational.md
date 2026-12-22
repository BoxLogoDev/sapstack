# Cloud PE 일상 운영 Best Practices

점검 주기와 기준값(일수, 건수, %)은 예시입니다. 회사 기준으로 바꿔 쓰세요. Fiori 앱 이름과 제공 범위는 릴리스마다 다를 수 있습니다.

## 일일 운영 (Daily Operations)

### 1. 아침 시작 체크리스트

**ERP 담당자 기준**

- [ ] **시스템 상태 체크**
  - SAP for Me / 유지보수 공지 확인
  - Cloud ALM 헬스·통합 모니터링 알림 확인

- [ ] **미처리 프로세스 확인**
  - PR (구매요청) pending approval count
  - PO pending GR
  - 차단된 송장 (Manage Supplier Invoices)
  - 지급 제안 상태 (Manage Automatic Payments)

- [ ] **기술 알림**
  - 실패한 잡 (Application Jobs 앱)
  - 통신 오류 (Message Dashboard 앱)
  - 커스텀 확장 관련 오류

### 2. 주간 운영 (Weekly Operations)

- PO 미완료 항목 정리
  - 앱: Monitor Purchase Order Items, Overdue Purchase Order Items
  - Action: 불필요한 PO는 납품완료 표시 또는 삭제 표시

- PR approval workflow 체크
  - 승인자별 대기 건수, 장기 대기 건 에스컬레이션

- 구매 contract management
  - 만료 예정 계약 확인, 갱신 여부

- Payment run 준비
  - Open item과 지급 차단 확인
  - Manage Automatic Payments에서 지급 제안 생성·검토
  - 은행 정보와 지급방법 누락 확인

- GR/IR 차이 체크
  - GR은 있고 Invoice가 없는 건 확인 (Reconcile GR/IR Accounts)

### 3. 월간 운영 (Monthly Operations)

**기간마감 준비**

- [ ] GR/IR 정산 — Reconcile GR/IR Accounts 앱. 원인 확인 후 공급업체 문의 또는 정리 전기
- [ ] 환율 — Currency Exchange Rates 앱 또는 업로드·연동으로 월말 환율 입력
- [ ] Open Invoice Aging — 고객 연체 (Manage Dunning 관련 앱), 공급업체 지급 예정
- [ ] Commitments vs. Actuals — PO 약정과 예산 비교

**기간마감 실행**

- [ ] **Period Control** — Manage Posting Periods에서 전월 통제
- [ ] **정기 처리** — 감가상각, 외화평가(Perform Foreign Currency Valuation), 발생·이연 처리를 앱 또는 예약 잡으로 실행
- [ ] **수동 조정** — Post General Journal Entries 앱
- [ ] **Reporting & Review** — Trial Balance, Balance Sheet/Income Statement 앱, 재무 책임자 검토
- [ ] **Final Close** — 전기 기간 닫기, 마감 승인 기록 보관

상세는 `period-end.md`를 보세요.

---

## Cloud PE 특화 운영 포인트

### 1. 릴리스 업그레이드 영향도 관리

메이저 릴리스는 연 2회(2월, 8월)입니다. 날짜와 다운타임은 SAP의 Upgrade & Maintenance Schedule을 기준으로 합니다.

**업그레이드 전**

- [ ] What's New와 FSD (Feature Scope Description) 검토
  - New features (activation needed?)
  - Deprecations (우리가 쓰는 기능인가?)
  - Changed/Deleted (확장·연동 영향?)
- [ ] 확장 점검
  - Tier 1 → 릴리즈된 BAdI·CDS 뷰의 deprecation 확인
  - Tier 2 BTP apps → API 변경 확인
  - Tier 3 on-stack ABAP → ATC 재실행, released API 확인
- [ ] 회귀 테스트 계획과 담당자 확정

**Test 시스템 업그레이드 후**

- [ ] 회귀 테스트 수행 (Production 업그레이드 전에 완료)
- [ ] 문제는 SAP 케이스로 접수, 확장은 수정 후 재이관

**Production 업그레이드 후**

- [ ] Smoke test: PO, GR, Invoice, Payment 각 1건, 커스텀 로직, 주요 리포트
- [ ] User communication (변경 기능 공지)
- [ ] 첫 업무 주기 동안 모니터링 강화

업그레이드는 고객이 되돌릴 수 없습니다. 확장의 되돌리기는 이전 상태의 새 버전을 이관하는 방식입니다.

### 2. Cloud PE 자동화 활용 (표준 기능)

- **Application Jobs** 앱: 감가상각, 외화평가 등 정기 잡 예약
- **플렉시블 워크플로우**: 구매·송장·전표 승인
- 회사코드가 많으면 SAP S/4HANA Cloud for advanced financial closing (별도 솔루션) 검토

### 3. Cloud PE에서 불가능한 작업 (주의)

❌ **Do NOT Try (불가능)**

- SE38 (classic ABAP program) 작성
- SMOD / CMOD (function exit) 추가
- SPRO / SM30 접속
- STMS로 직접 이관 (software collection과 이관 앱 사용)
- 표준 테이블 직접 수정, SE16N 편집
- 릴리즈되지 않은 RFC·IDoc 호출 — 릴리즈된 communication scenario만 가능
- Classic workflow (SWDD) 생성 — 플렉시블 워크플로우 사용

### 4. 권한 관리 (Segregation of Duty, 내부회계관리제도 대비)

**이중 승인 (Dual Control)**

- PO creation (구매팀) ≠ PO approval (관리팀) ≠ GR/IV posting (창고·회계팀)

**구현:**
- Maintain Business Roles, Maintain Business Users 앱에서 role을 나눠 설계
- 상충 권한의 자동 점검이 필요하면 별도 솔루션(SAP Cloud Identity Access Governance) 검토

**감사 추적 (Audit Trail)**

- 전표와 마스터 데이터의 변경 이력은 변경 문서로 남음 (각 앱의 변경 이력)
- 전표는 삭제되지 않고 역분개로 정정
- 보관 기간은 상법·세법과 회사 정책 기준으로 설정

---

## 일상 트러블슈팅 (Common Issues)

### Issue 1: PO creation 화면에서 특정 필드 입력 불가 (Field disabled)

**증상:** "원가센터 (Cost Center)" 필드가 회색(disabled)

**원인:**
1. 필드 상태 또는 계정지정 범주의 구성
2. business role의 제한(restriction)
3. Custom Logic이나 UI adaptation이 필드를 숨김 또는 읽기 전용으로 설정
4. PO가 이미 후속 문서(GR, IV)를 가짐

**해결:**
1. 구성 담당자: CBC에서 해당 구성 활동 확인
2. 사용자: 배정된 business role 확인
3. 확장 담당자: UI adaptation과 구매 관련 BAdI 구현 확인

### Issue 2: 송장 전기 실패 — 세금코드 오류

**증상:** 송장 전기 시 세금코드가 유효하지 않다는 메시지

**원인:**
- 해당 국가의 세금 절차에 세금코드 없음 또는 비활성
- 전기일 기준 세율 미정의

**해결:**
1. 세금코드 구성 확인 (CBC)
2. 전기일·세금 기준일 확인 후 재전기

**한국 특수:**
- 과세 10%, 영세율, 면세, 불공제 매입세액을 세금코드로 구분
- 공급업체 원천세는 부가세코드가 아니라 원천세 유형/코드로 관리

### Issue 3: 지급 제안에 항목 없음

**증상:** 지급 제안 결과가 비어 있거나 예외 목록에만 나옴

**원인:**
1. 만기 미도래 (다음 지급실행일 기준)
2. 공급업체 마스터 또는 전표에 지급방법 없음
3. 지급 차단
4. House bank / 은행 결정 구성 누락

**해결:**
1. Manage Supplier Line Items에서 미결 항목, 만기일, 지급 차단 확인
2. 비즈니스 파트너(공급업체 역할)의 회사코드 데이터에서 지급방법, 은행 계좌 확인
3. 은행 결정 구성 확인
4. 지급 제안 재생성

### Issue 4: 3-Way Match 차이 — Invoice과 GR qty 불일치

**증상:** "PO 100, GR 95, IV 100" 수량 차이로 송장이 차단됨

**원인:**
- 부분 입고 후 전체 수량으로 송장 접수
- Over-invoicing

**해결:**
1. GR 확인: 나머지 5개의 입고 예정 확인
2. 초과 청구면 공급업체에 수정 요청
3. 허용한도 안의 차이인지 구성 확인
4. 승인 후 차단 해제 (송장 관리 앱)

---

## 정기 체크리스트

**메이저 릴리스마다 (연 2회)**

- [ ] What's New 영향도 분석 완료
- [ ] 확장 호환성 테스트 완료 (Test 시스템)
- [ ] 변경 기능 공지 (사용자 대상)

**분기 말**

- [ ] Period closing 성공 (all sign-offs)
- [ ] 변경 이력·권한 검토
- [ ] 용량 사용량 확인

**연 1회**

- [ ] Fit-to-Standard 점검 (확장 수가 증가했는가?)
- [ ] 업무 연속성 계획 확인 (SAP의 DR 범위와 우리 절차)
- [ ] Security review (Segregation of duty, 감사 로그)
- [ ] Contract renewal (SLA, support plan)

---

## 참고

- `../img/fit-to-standard.md` — 초기 구현 best practice
- `governance.md` — Release & extension 거버넌스
- `period-end.md` — 기간마감 상세 절차
