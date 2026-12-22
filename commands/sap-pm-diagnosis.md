---
description: SAP PM 설비 고장 진단. 보전통보(IW21) 분석 → 고장코드/원인코드 추적 → 장비 이력 확인 → MTBF/MTTR 분석 → 예방보전 계획 검토. Evidence Loop 연동 가능.
argument-hint: [장비번호|통보번호|고장증상]
---

# SAP PM 설비 고장 진단

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 목표
설비 고장 또는 보전 이슈를 체계적으로 진단합니다. 증상 수집 → 장비 이력 분석 → 고장 원인 추적 → 대응 방안 제시 순서로 진행합니다.

## 안전 규칙
- 조회/분석만 수행 — 보전오더 생성/변경은 사용자 확인 후
- 장비번호·플랜트 값은 사용자가 제공

## 실행 절차

### Step 1 — 증상 수집
사용자에게 다음을 질문:
- 장비번호 (EQUNR) 또는 기능위치 (TPLNR)
- 고장 증상 (어떤 현상이 발생했는가?)
- 발생 시점 (언제부터? 갑자기? 점진적?)
- 플랜트 + SAP 릴리스

### Step 2 — 장비 이력 조회 안내
1. **IE03** — 장비 마스터 확인 (카테고리, 위치, 원가센터)
2. **IW29** — 과거 통보 이력 조회 (동일 장비 반복 고장?)
3. **IW39** — 과거 보전오더 이력 조회
4. **IK17** — 측정문서 목록으로 카운터/측정 이력 (가동시간, 사이클 수)

### Step 3 — 고장 원인 분석
1. **고장코드 카탈로그** 확인 (QM/PM 카탈로그 프로파일)
2. **원인코드** 분류 (기계적/전기적/인적/환경적)
3. **MTBF 계산**: 이전 고장 간격 분석
4. **MTTR 추적**: 평균 수리 시간 확인

### Step 4 — 대응 방안
1. **긴급 대응**: 보전통보 생성 (IW21) → 보전오더 생성 (IW31)
2. **근본 원인 해결**: IMG 구성 점검 → 예방보전 계획 수정 (IP02)
3. **재발 방지**: 보전전략 검토 (IP11), 점검 주기 조정 (IP02) 후 재스케줄 (IP10)

### Step 5 — KPI 영향 분석
- OEE 영향도 (가동률 × 성능률 × 양품률)
- 예방보전 이행률 vs 긴급보전 비율
- 보전 비용 추이 (KO88 정산 내역)

## Evidence Loop 연동
복잡한 진단 시 `/sap-session-start` 호출하여 Evidence Loop 진입 가능:
- Turn 1: 증상 + 장비 이력 업로드
- Turn 2: 가설 생성 + 추가 조사 요청
- Turn 3: 오퍼레이터가 현장 확인 후 증거 추가
- Turn 4: 최종 진단 + Fix/Rollback

## 위임
- sap-pm-consultant — 상세 PM 분석
- sap-co-consultant — 보전 비용 분석
- sap-mm-consultant — 예비부품 재고 확인
- sap-qm-consultant — 품질 연관 고장 시

## 참조
- `plugins/sap-pm/skills/sap-pm/SKILL.md`
- `plugins/sap-pm/skills/sap-pm/references/best-practices/`
