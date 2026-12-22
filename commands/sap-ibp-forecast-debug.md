---
name: sap-ibp-forecast-debug
description: IBP 통계 예측이 생성 안 됨/이상 — Planning Operator·Forecast Model·히스토리·마스터 매핑 진단
allowed-tools: Read, Grep, Glob
---

# /sap-ibp-forecast-debug — IBP 수요 예측 디버그

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

## 사용 시점
- 통계 예측 (Statistical Forecast)이 생성 안 됨
- 예측이 비현실적 (음수/0/극단치)
- 시즌성/추세가 안 잡힘
- Best-fit 알고리즘 선택 이상

## 진단 체크리스트

### Step 1: Planning Operator 확인
1. Planning Areas 앱 → [Your PA] → 할당된 planning operator
2. Statistical Forecasting operator 확인
3. 다음 확인:
   - Operator가 planning area에 할당됨?
   - Input/Output Key Figure 매핑 정확?
   - Time horizon (n weeks/months)?
   - Forecast Model 어떤 거?

### Step 2: Forecast Model 점검
1. Manage Forecast Models 앱 → [Your Forecast Model], Assign Forecast Models 앱 → 대상 조합 배정
2. 다음 확인:
   - 알고리즘 적합? (Croston for intermittent, Triple ES for seasonal+trend)
   - 파라미터 (alpha, beta, gamma) 적절?
   - Historical periods / Forecast periods 설정이 실제 히스토리 길이와 맞는가?
   - Outlier detection 활성?

### Step 3: 히스토리 데이터
1. Planning View에서 History Key Figure 확인
2. 다음 확인:
   - 알고리즘에 필요한 히스토리 확보? (계절 모델은 최소 2개 계절 주기가 일반적)
   - 결측치 (gap) 있나? (있으면 0으로 처리됐는지 vs 매핑 실패)
   - 단위 일관성? (단가 변경, 단위 변경)

### Step 4: 마스터 매핑
1. Master Data → Product / Location / Customer 확인
2. 다음 확인:
   - Planning Object 정의된 조합 (e.g., Product × Location) 존재?
   - 매핑 깨진 객체 없음? (S/4 ↔ IBP)

### Step 5: 실행 로그
1. Application Jobs → 최근 Forecast Run
2. 다음 확인:
   - 상태: Success / Warning / Failed?
   - 실행 시간 평소 대비?
   - 처리한 Combination 수?
   - Warning 메시지 (예: 히스토리 부족)?

## 흔한 원인

| 원인 | 증상 | 해결 |
|---|---|---|
| History 부족 | 0 또는 NaN 예측 | 히스토리 확보 또는 like-modeling(신제품), 단순 모델 사용 |
| Outlier | 폭발적 예측 | Outlier correction 전처리 추가 |
| 매핑 오류 | 일부 조합 누락 | CI-DS/RTI ID 매핑 수정 |
| Operator/모델 미할당 | 예측 안 생성 | Operator 할당, Assign Forecast Models 확인 |
| Time profile 불일치 | period shift | Time profile 정합성 |

## Output 형식 (Quick Advisory mode)

```
### Issue
[증상 요약]

### Root Cause
[원인]

### Check (T-code/UI + Field)
- Planning Area: ...
- Operator: ...
- ...

### Fix (Steps)
1. ...
2. ...

### Prevention
- ...

### SAP Note (if known)
- ...
```

복잡한 경우 (가설 2+ 가능) → `/sap-session-start` 호출.

## 참조
- `plugins/sap-ibp/skills/sap-ibp/SKILL.md`
- `agents/sap-ibp-consultant.md`
