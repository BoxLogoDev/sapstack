# IBP ↔ S/4HANA CPI Integration 구성 가이드

> IBP 연동은 계획 유형에 따라 도구가 다릅니다. 시계열 계획은 **SAP Cloud Integration for data services (CI-DS)**,
> order-based planning은 **RTI(실시간 통합)** 또는 **SDI**를 씁니다. iFlow를 만드는 SAP Cloud Integration(CPI)이나
> Ariba용 CIG(Cloud Integration Gateway)와는 다른 제품입니다.

## SPRO 경로

IBP 측은 클라우드 SaaS — 전통 SPRO IMG 미해당. 구성 위치:

```
시계열: CI-DS 웹 UI → Datastores / Projects / Tasks
Order-based: S/4 측 IBP 연동 add-on 설정 + IBP 연동 앱
IBP: Data Integration Jobs 앱 (적재 결과 확인), Application Jobs 앱
```

> S/4 측 설정 노드 이름은 add-on 버전마다 다르므로 해당 릴리스의 IBP 통합 가이드에서 확인하세요.

## 필수 선행 구성

- [ ] 시계열: CI-DS 조직 준비 + SAP Data Services Agent 설치·연결 (S/4 온프레미스인 경우)
- [ ] Order-based: S/4 연동 add-on 설치, RTI 또는 SDI 결정
- [ ] S/4·IBP 통신 사용자 생성
- [ ] IBP Planning Area 활성화

## 구성 단계 (Configuration Steps)

### 1. 연동 방식 결정
1. 시계열 → CI-DS, order-based → RTI (신규) 또는 SDI (기존 구성)
2. Harmonized planning area(I_SAPIBP2)는 표준 마스터·트랜잭션에 RTI, 커스텀 key figure에 CI-DS 조합 권장

### 2. CI-DS 구성 (시계열)
1. Datastore 생성: S/4(또는 ECC) source, IBP target
2. 템플릿 task로 마스터 데이터와 실적 key figure 매핑
3. 마스터 → key figure 순서로 process 스케줄

### 3. ID 매핑
1. Product/Location/UoM/Currency 코드의 변환 규칙 정의
2. 앞자리 0, 플랜트-고객 location 구분 규칙을 통일
3. IBP에 없는 마스터를 참조하는 key figure 행은 적재되지 않으므로 거부 건 확인

### 4. PIR 릴리스 흐름 설정
1. 대상 key figure, Planning Area, version 결정
2. CI-DS task로 S/4에 전송 (requirements type/version 지정)
3. 스케줄 또는 on-demand

## 구성 검증 (Verification)

- [ ] CI-DS task 성공, 거부 행 0
- [ ] IBP Data Integration Jobs 앱에서 적재 결과 확인
- [ ] S/4 MD63에서 릴리스된 PIR 표시 확인
- [ ] S/4 MD01N 실행 후 MD04에서 계획오더 확인

## 한국 현장 체크

- 한국 자회사 통화(KRW)+이전가가 key figure 매핑에 포함됐는지
- 신차/신모델 부품 PIR을 협력사 알림 타이밍에 맞춰 릴리스하는지
- 환율 시나리오(원자재 수입 의존) 분석 결과가 S&OP에 통합되는지

## 자주 마주치는 이슈

| 증상 | 1차 확인 |
|---|---|
| 연동 fail | CI-DS task log / Agent 연결 / S/4 마스터 변경 ID mismatch |
| PIR이 S/4에 안 보임 | 송신 task 상태 / requirements type·version |
| 코드 mismatch | CI-DS 변환 규칙·RTI 매핑 |
