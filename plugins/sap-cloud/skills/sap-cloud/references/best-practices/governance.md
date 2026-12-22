# Cloud PE Governance Best Practice (Tier 3)

## 적용 범위
- ECC: ✗ | S/4 Cloud PE: ✓

## 체크리스트

### Extension Tier 통제
- [ ] **Tier 결정 규칙** — 업무 요건에 맞는 Extension Tier 선택
  - Tier 1 (Key User): 필드 추가, 간단한 검증·계산 → Key User
  - Tier 2 (Side-by-side BTP): 별도 UI, 외부 연동, 독립 수명주기 → Developer
  - Tier 3 (On-stack ABAP Cloud): 자체 RAP 객체, Released API만 사용 → ABAP Developer
  - 왜: 요건과 맞지 않는 Tier는 유지보수 비용과 재개발로 이어짐
  - 빈도: Extension 승인 시마다
  - 담당: Architecture Board

- [ ] **확장 목록 유지** — 모든 Custom Logic/Field 중앙 관리 (Extensibility Inventory 앱 활용)
  - 왜: 감사 추적, 영향도 분석
  - 빈도: 변경 시마다

### Release Management
- [ ] **메이저 릴리스 사전 테스트** — Test 시스템 업그레이드 직후 회귀 테스트, Production 업그레이드 전 완료
  - 왜: 업그레이드는 필수이며 일정은 SAP이 정함
  - 빈도: 연 2회 (2월, 8월 릴리스)
  - 담당: IT + Business Key Users

- [ ] **Deprecation 모니터링** — SAP이 공지하는 deprecated API/feature 대응
  - 왜: 미대응 시 이후 릴리스에서 확장이나 연동이 깨질 수 있음
  - 빈도: 메이저 릴리스마다 What's New 검토

### 보안 & 권한
- [ ] **Business Role 정기 검토** — 역할-권한 매핑과 SoD 적정성
  - 왜: SAP 템플릿 role을 그대로 쓰면 권한이 과도할 수 있음
  - 빈도: 연간 (예시)

- [ ] **SAP Cloud Identity Services - Identity Authentication (IAS)** — SSO 연동 적정성
  - 왜: Cloud PE 로그온의 표준 인증 서비스

### Data Residency & 규제
- [ ] **데이터 레지던시 확인** — Cloud PE 데이터센터 위치와 해외 접근 범위
  - 한국: 한국 리전 제공 여부를 계약서와 SAP Trust Center에서 확인
  - 왜: 개인정보 국외 이전, 금융 규제 대응
  - 빈도: 계약 체결·갱신 시

- [ ] **Compliance 인증** — SOC 보고서, ISO 27001 등 최신본 확인 (SAP Trust Center)
  - 빈도: 연간

### Cost Governance
- [ ] **사용자·라이선스 정리** — 미사용 계정 정리, 계약상 과금 지표(FUE 등) 대비 사용량 확인
  - 빈도: 월간 (예시)

- [ ] **Data Volume Monitoring** — 계약된 용량 대비 사용량 추적
  - 빈도: 월간 (예시)

## 한국 Cloud PE 특수 사항
- 망분리 대상 기업(금융·공공): 클라우드 이용 규정과 승인 절차를 먼저 확인
- 전자세금계산서: SAP Document and Reporting Compliance 지원 범위 또는 BTP/중계사업자 연동 확인

## 참조
- `docs/best-practices/authorization-governance.md`
- SAP Cloud ALM 문서 (SAP Help Portal)
