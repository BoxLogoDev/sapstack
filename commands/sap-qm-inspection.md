---
description: SAP QM 품질검사 분석. 검사로트 상태 진단 → 검사계획 검증 → 사용결정 안내 → 품질통보 연계. 수입검사/공정검사/출하검사 전체 커버.
argument-hint: [검사로트번호|자재번호|검사유형] [GR|생산|출하]
---

# SAP QM 품질검사 분석

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 목표
품질검사 관련 이슈를 체계적으로 분석합니다. 검사로트 상태 확인 → 검사계획 검증 → 결과 기록 안내 → 사용결정 → 후속조치 순서로 진행합니다.

## 안전 규칙
- 사용결정(Usage Decision)은 사용자 확인 후에만 안내
- 차단 재고 해제는 품질 담당자 승인 필요

## 실행 절차

### Step 1 — 환경 확인
- 검사 유형 (01 수입검사 / 03 공정검사 / 04 생산 입고 검사 / 10·11·12 출하검사 / 기타)
- 자재번호 또는 검사로트번호
- 플랜트 + SAP 릴리스
- 적용 품질 표준 (ISO 9001 / IATF 16949 / GMP / HACCP)

### Step 2 — 검사로트 상태 확인
1. **QA03** — 검사로트 조회
   - 로트 상태: CRTD (생성) / REL (릴리즈) / CALC (샘플 계산됨) / RREC (결과 기록됨) / UD (사용결정 완료)
   - 검사계획 할당 여부
   - 샘플 크기 확인
2. **QA33** — 검사로트 목록 (미결 로트 일괄 확인)

### Step 3 — 검사계획 검증
1. **QP03** — 검사계획 확인
   - MIC (검사특성) 적정성
   - 샘플링 절차 (AQL 기준)
   - 유효기간 확인
2. 검사계획 미할당 시: QM 구성 점검 (자재마스터 QM 뷰 검사유형, 계획의 usage·status·lot size·유효일)

### Step 4 — 결과 기록 안내
1. **QE01/QE51N** — 결과 기록
   - 정량적 (수치) vs 정성적 (합/부) 구분
   - 규격 상한/하한 vs 실측값 비교
   - SPC 관리도 참고 (해당 시)

### Step 5 — 사용결정 (Usage Decision)
1. **QA11** — 사용결정 입력
   - 합격 → 품질검사재고에서 사용가능재고로 전기
   - 불합격 → 차단재고·반품·폐기로 전기 → 품질통보 (QM01) 생성
   - 부분 합격 → 수량을 나누어 재고 전기
   - UD 코드는 회사 정의 (QS51), valuation은 A/R
2. 후속 확인 (자동 여부는 설정에 따름):
   - 남은 전기 수량이 0인지
   - 공급업체 평가 점수 (ME63 실행 시 반영)
   - defect 기록이나 follow-up action으로 통보가 생성되었는지

### Step 6 — 품질통보 연계 (불합격 시)
1. **QM01** — 품질통보 생성
   - Q1 (고객 클레임) / Q2 (공급업체) / Q3 (내부)
   - 결함 코드 + 원인 코드 입력
   - 시정조치 작업 할당
2. **8D 프로세스** 매핑 (해당 시)

## 업종별 특화

### 자동차 (IATF 16949)
- PPAP (양산부품승인) 검증
- 공정 능력 지수 (Cp, Cpk) 확인
- 고객 특별 요구사항 반영

### 제약 (GMP)
- 밸리데이션 상태 확인
- 일탈(Deviation) 처리 절차
- 안정성 시험 이력

### 식품 (HACCP)
- CCP 모니터링 결과
- 이력추적 (Batch traceability)

## 위임
- sap-qm-consultant — 상세 QM 분석
- sap-mm-consultant — 입고/차단재고 처리
- sap-pp-consultant — 공정검사 연계
- sap-sd-consultant — 출하검사 + 인증서 발행

## 참조
- `plugins/sap-qm/skills/sap-qm/SKILL.md`
- `plugins/sap-qm/skills/sap-qm/references/best-practices/`
