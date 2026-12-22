# sap-s4-migration 한국어 퀵가이드

## 🔑 환경 인테이크
1. 현재 ECC 버전 (EhP) + DB + Unicode 여부
2. 목표 S/4HANA 릴리스 (2022/2023/2025)
3. 배포 모델 (On-Prem / RISE / Cloud PE)
4. 한국 Localization 의존도

## 🛣 3대 경로

| 경로 | 설명 | 한국 적합성 |
|------|------|-------------|
| **Brownfield (System Conversion)** | 기존 시스템을 in-place 변환 | 프로세스 유지 원하는 대기업 |
| **Greenfield (New Implementation)** | 신규 구축 + 데이터 이관 | 프로세스 대개조 원하는 중견 |
| **Selective Data Transition** | 조직/기간/기능 선택적 이관 | 해외법인 단계 전환 |

## ⚠️ Top 리스크

### Brownfield
- Custom code 대량 수정 (ACDOCA 적응)
- BSEG로 G/L을 집계하는 Z-프로그램 → ACDOCA 기반 뷰로 전환
- CVI(고객/벤더 통합)와 한국 국가 버전 커스텀 재검증

### Greenfield
- 데이터 이관 범위·전략
- Master data 정제 (품질 낮을수록 이관 복잡)
- 프로세스 재설계 의사결정 속도

### Selective
- 범위 정의 어려움 (복잡도 높음)
- 중간 데이터 일치 검증 필요

## 📚 주요 도구

- **Simplification Item-Check**: `/SDF/RC_START_CHECK` — 필수, SUM이 호출
- **SAP Readiness Check**: `RC_COLLECT_ANALYSIS_DATA` 실행 후 업로드 — 계획용 (SNOTE 2913617)
- **SUM (Software Update Manager)**: Brownfield 주요 도구
- **DMO (Database Migration Option)**: DB + SW 동시 변환
- **Non-Unicode ECC**: 2단계 — Unicode 변환 포함 업그레이드 먼저, S/4HANA 전환은 다음

## 🇰🇷 한국 특화 리스크

- **전자세금계산서 연동** — Provider 재통합 필요 (SAP DRC 전환 검토)
- **CVI 사업자번호·주민번호** — BP tax category 매핑. 잘못된 번호는 로드를 막음
- **한국 Localization Note** — Country Version Korea 전용 Note 대량
- **SI 가속기 의존성** — 비용·범위·종료 조건을 먼저 확인

## ⚠️ 필수 단계
1. **Readiness Check** 실행 (AS-IS 영향 분석)
2. **Custom Code ATC** 실행 (`S4HANA_READINESS_<릴리스>` variant)
3. **Dual Cutover 시뮬레이션** — 최소 2회
4. **비즈니스 유저 UAT** — 한국은 STG 환경 있는 경우 필수

## 🤖 관련 에이전트/커맨드
- `agents/sap-s4-migration-advisor.md`
- `/sap-s4-readiness --auto`

## 📖 참조
- `../simplification-items.md`
