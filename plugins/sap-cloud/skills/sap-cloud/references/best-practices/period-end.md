# Cloud PE Period-End Best Practice (Tier 2)

## 적용 범위
- ECC: ✗ | S/4 Cloud PE: ✓
- 릴리스 업그레이드 일정 고려 필수

## Pre-flight 체크리스트 (D-3)
- [ ] **릴리스·유지보수 일정 확인** — 마감 기간과 업그레이드/유지보수 창이 겹치는지 검토
- [ ] **Custom Logic 동작 확인** — Key User Extensibility로 만든 BAdI 로직이 마감 전표에 정상 적용되는지
- [ ] **Cloud ALM 모니터링** — 통합·잡 알림 점검
- [ ] **Integration 상태** — Cloud Integration 시나리오(iFlow) 정상 작동 확인

## 실행 순서

### D-2 ~ D-1: 마감 준비
- [ ] **CBC / 구성 변경** — 설정 변경 동결
- [ ] **Output Management** — 출력물 설정 확인
- [ ] **Custom CDS Views 성능** — 마감 리포트용 뷰 응답시간 체크

### D+1 ~ D+3: 마감 실행
- [ ] **Manage Posting Periods** — 전월 기간 통제
- [ ] **외화평가, GR/IR, 감가상각** — 해당 앱 또는 예약 잡 실행
- [ ] **전표 승인 워크플로우** — 미승인 전표 0건 확인

### D+4 ~ D+5: 검증
- [ ] **Balance Sheet/Income Statement** 앱으로 재무제표 확인
- [ ] **Intercompany Reconciliation** — Intercompany Matching and Reconciliation (scope 확인)
- [ ] **Group Reporting** 연계 (해당 시)

여러 회사코드의 마감 태스크 관리에는 별도 솔루션인 SAP S/4HANA Cloud for advanced financial closing을 쓸 수 있습니다.

## Cloud PE 특수 주의사항

### 릴리스 업그레이드 타이밍
- 메이저 릴리스는 연 2회(2월, 8월)이고 Test 시스템이 먼저, Production이 나중
- 정확한 날짜와 다운타임은 SAP의 Upgrade & Maintenance Schedule에서 확인
- 마감과 겹치면 마감 일정을 조정 (업그레이드를 임의로 건너뛸 수 없음)

### Extension 영향도
- Tier 1 Key User: 릴리즈된 확장 지점 기반이라 영향이 작지만 회귀 테스트는 필요
- Tier 2 Side-by-side (BTP): 사용 중인 API의 deprecation 확인과 테스트 필요
- Tier 3 On-stack ABAP Cloud: Released API 계약 안에서 안정적, ATC와 테스트 재실행

### 데이터 볼륨 관리
- 데이터 볼륨은 계약 용량과 성능에 영향
- **ILM (Information Lifecycle Management)** 활용과 보존 정책 정기 검토

## 참조
- `docs/best-practices/period-end-orchestration.md`
