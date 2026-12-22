# IBP Forecast Model & Demand Sensing 구성 가이드

## SPRO 경로

클라우드 SaaS — 전통 SPRO IMG 미해당. IBP Web UI 경로 사용:

```
Manage Forecast Models 앱
    → (General / Preprocessing / Forecasting Steps / Postprocessing)
Assign Forecast Models 앱 → 계획 조합별 모델 배정
```

## 필수 선행 구성

- [ ] Planning Area 활성화 완료 (`planning-area-configuration.md` 참조)
- [ ] History key figure에 충분한 시계열 데이터 적재
- [ ] Product/Location 마스터 매핑 완료

## 구성 단계 (Configuration Steps)

### 1. Forecast Model 생성
1. Manage Forecast Models 앱 → Create (Planning Area 선택)
2. Assign Forecast Models 앱: 어느 Planning Level·조합에 쓸지 배정
3. Input/Output key figure 지정 (history → statistical forecast)

### 2. 알고리즘 선택
1. Forecast Algorithm 추가 — 예: Exponential Smoothing, Croston(간헐 수요), Multiple Linear Regression, Gradient Boosting
2. Algorithm 파라미터 (alpha/beta/gamma, seasonality periods)
3. **Best-fit** 전략 사용 시 후보 알고리즘 풀 + 선정 error measure(MAPE 등)

### 3. Pre-/Post-processing
1. Pre-processing: outlier correction, history cleansing
2. Post-processing: 예측값 보정 (promotion 분리와 NPI/EOL 처리는 히스토리 보정·lifecycle 기능에서 별도 설정)

### 4. Demand Sensing (단기)
1. Demand Sensing 모델 별도 생성 (short-term)
2. 입력: 단기 actuals, open orders, sales orders
3. Sensing horizon 설정 (단기 주 단위, 모델 설정에 따름)

### 5. Application Job 스케줄
1. Application Jobs → Forecast Run 스케줄
2. 주기(주간/일간) + 대상 version/scenario

## 구성 검증 (Verification)

- [ ] Forecast Run 수동 실행 → Application Job Monitor에서 성공 확인
- [ ] Output key figure에 예측값 생성 (Planning View로 확인)
- [ ] Error measure(MAPE/MASE)가 합리적 범위
- [ ] Best-fit이 history 부족 품목에 어떤 결과를 내는지 (오류/경고 처리)
- [ ] Demand Sensing이 단기 actuals 반영해 baseline 보정하는지

## 한국 현장 체크

- 추석/설 음력 시즌성이 고정 seasonality로 처리돼 월이 어긋나지 않는지 (독립변수·히스토리 보정 권장)
- 신제품(NPI): history 부족 → like-modeling 또는 manual override
- 프로모션 영향: baseline forecast와 event lift 분리

## 자주 마주치는 이슈

| 증상 | 1차 확인 |
|---|---|
| 예측 안 나옴 | Forecast Model assignment / history 길이 / 마스터 매핑 |
| 예측 정확도 낮음 | algorithm 적합성 / outlier / seasonality 설정 |
| Demand Sensing 미반영 | 단기 input key figure 적재 / sensing horizon |
