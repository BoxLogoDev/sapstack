# 통보(Notification) 카탈로그 IMG 구성 가이드

## SPRO 경로

SPRO 'Plant Maintenance and Customer Service' 영역에서 아래 활동 제목을 검색합니다.

| 활동 제목 | T-code | 용도 |
|----------|--------|------|
| Define Notification Types | OQN0 | 통보유형 |
| Maintain Catalogs | QS41 | 카탈로그 유형별 코드 그룹과 코드 |
| Define Catalog Profile | OQN6 | 카탈로그 프로파일 |
| Change Catalogs and Catalog Profile for Notification Type | OQN5 | 통보유형에 카탈로그·프로파일 할당 |
| Assign Notification Types to Order Types | | 통보에서 오더를 만들 때 제안할 오더유형 |
| Assign Priority Types to Notification Types | | 우선순위 유형 |
| Define Partner Determination Procedure and Partner Function | | 파트너 결정 절차 |
| Set Workflow for Maintenance Notifications | | 표준 워크플로 활성화 |

## 필수 선행 구성
- [ ] Maintenance Plant, Maintenance Planning Plant 정의 완료
- [ ] Maintenance Order Types 정의 완료 (OIOA)
- [ ] Work Centers (보전팀) 정의
- [ ] Cost Centers 정의 (CO)

## 구성 단계

### 1단계: 통보유형 정의

**IMG 활동**: 'Define Notification Types' (OQN0)

PM, QM, CS는 같은 통보 기술(QMEL)을 씁니다. 통보유형은 SAP가 고정한 origin에 할당되고, PM 표준 유형은 세 가지입니다.

| 통보유형 | 의미 | 생성 T-code | 언제 쓰나 |
|---------|------|------------|----------|
| M1 | 보전요청 (Maintenance Request) | IW26 | 작업을 요청할 때 (고장이 아니어도 됨) |
| M2 | 고장보고 (Malfunction Report) | IW24 | 설비 고장·이상 발생 |
| M3 | 활동보고 (Activity Report) | IW25 | 이미 끝난 작업을 사후 기록 |

그 외 유형(외주 서비스 요청, 교정 등)은 표준 유형을 복사해 만드는 고객 정의입니다.

#### 통보유형 M1: 보전요청 (Maintenance Request)

```
생산팀 요청: "2라인 가드 위치를 조정해 주세요"
→ IW26 (또는 IW21에서 유형 M1): 설비/기능위치, 내용, 희망 종료일, 우선순위
→ 보전팀 검토 (IW22/IW28)
→ 필요하면 오더 생성 (IW34 또는 통보 화면의 오더 생성 버튼)
→ 작업 완료 후 통보 완료 (NOCO)
```

#### 통보유형 M2: 고장보고 (Malfunction Report)

```
현장에서 고장 발견
→ IW24: 설비, 고장 표시(breakdown indicator), 고장 시작 일시, 대상 부품·손상 코드
→ 보전팀이 오더 생성 (IW34) → 수리 → 확인 (IW41)
→ 통보에 원인·활동 코드와 고장 종료 일시 입력
→ 오더 TECO, 통보 완료
```

고장 표시와 시작·종료 일시가 있어야 PMIS 고장 분석(MCI7, MCJB)에 정지 시간이 집계됩니다.

#### 통보유형 M3: 활동보고 (Activity Report)

```
오더 없이 끝낸 점검·소규모 작업
→ IW25: 설비, 수행한 활동 코드, 결과
→ 통보 완료
```

**오더 자동 생성**: 통보 저장만으로 오더가 생기는 표준 체크 항목은 없습니다. 통보 화면이나 IW34에서 만들고, 자동화가 필요하면 워크플로나 개선 구현으로 처리합니다.

### 2단계: 카탈로그 프로파일 정의 (Catalog Profile)

카탈로그 구조는 **카탈로그 유형 → 코드 그룹(최대 8자) → 코드(최대 4자)** 입니다. 카탈로그 프로파일은 그중 어떤 코드 그룹을 보여줄지 정합니다. 프로파일을 설비나 기능위치 마스터에 할당하면 그 설비에 맞는 코드만 나옵니다.

| 용도 | 표준 카탈로그 유형 | 저장 위치 |
|------|------------------|----------|
| 대상 부품 (Object part) | B | QMFE-OTGRP / OTEIL |
| 손상 (Damage) | C | QMFE-FEGRP / FECOD |
| 원인 (Cause) | 5 | QMUR-URGRP / URCOD |
| 작업 (Task) | 2 | QMSM-MNGRP / MNCOD |
| 활동 (Activity) | A | QMMA-MNGRP / MNCOD |

통보유형별 실제 할당은 OQN5에서 확인합니다.

#### 2-1. 손상코드 카탈로그 (Damage Code)

**목적**: 무엇이 어떻게 고장났는지 분류. 예시 (코드 그룹 ROT-DMG):

| 코드 | 손상명 |
|------|--------|
| 0010 | 과진동 |
| 0020 | 비정상 소음 |
| 0030 | 과열 |
| 0040 | 오일 누유 |
| 0050 | 저출력 |

#### 2-2. 원인코드 카탈로그 (Cause Code)

**목적**: 왜 고장났는지 분류. 예시 (코드 그룹 ROT-CAU):

| 코드 | 원인명 | 검토할 조치 |
|------|--------|----------|
| 0010 | 베어링 마모 | 교체 주기 재검토 |
| 0020 | 불균형 | 밸런싱 |
| 0030 | 정렬 오류 | 축 정렬 검사 |
| 0040 | 윤활 부족 | 급유 주기 재검토 |
| 0050 | 냉각 불량 | 냉각기 청소 |
| 0060 | 조립 오류 | 작업 지침 보완 |

#### 2-3. 활동코드 카탈로그 (Activity Code)

**목적**: 취한 조치의 표준화. 예시 (코드 그룹 ROT-ACT):

| 코드 | 활동명 |
|------|--------|
| 0010 | 베어링 교체 |
| 0020 | 필터 청소 |
| 0030 | 오일 교체 |
| 0040 | 로터 밸런싱 |
| 0050 | 씰 교체 |

코드에는 소요시간, 비용, 후속 보전계획을 넣는 칸이 없습니다. 그런 정보는 작업목록과 보전계획에서 관리합니다.

### 3단계: 파트너결정 (Partner Determination)

- 파트너 결정 절차는 통보유형마다 **어떤 파트너 기능이 허용되고 필수인지** 정합니다 (예: 담당자, 담당 부서, 공급업체)
- 손상코드에 따라 담당팀을 고르는 규칙은 이 설정에 없습니다. 담당 작업장은 설비·기능위치 마스터의 주 작업장에서 제안됩니다
- 코드별 자동 배정이나 이메일 알림이 필요하면 워크플로 에이전트 규칙으로 구현합니다

### 4단계: 통보 프로파일 (Notification Profile)

통보유형별 화면과 필수 입력은 다음 활동으로 나뉩니다.
- 화면 구성: 'Set Screen Templates for the Notification Type'
- 필수/표시 필드: 'Set Field Selection for Notifications'
- 사용자 상태(승인 단계 등): 'Define Status Profile' → 'Assign User Status to Notification Types'

## 구성 검증

1. **M2 고장보고 생성 (IW24)**: 설비 입력 → 손상·원인·활동 코드 F4에 프로파일의 코드 그룹만 나오는지 확인
2. **M1 보전요청 생성 (IW26)**: 우선순위 입력 시 희망 시작/종료일이 제안되는지 확인
3. **오더 생성 (IW34)**: 제안되는 오더유형이 설정과 같은지 확인
4. **IW29**: 통보유형별 목록에서 오더 번호가 연결됐는지 확인

## 주의사항

### 1. 카탈로그 코드 너무 상세함
❌ **하지 말 것**: 한 화면에서 고르기 어려울 만큼 많은 코드 정의
✅ **권장**: 자주 쓰는 코드 중심으로 시작하고, 설비 유형별 카탈로그 프로파일로 나누기

### 2. 담당자 배정 누락
❌ **하지 말 것**: 설비 마스터의 주 작업장·계획 그룹을 비워 두기
✅ **권장**: 마스터에 채워 통보와 오더에 제안되게 하기

### 3. 통보 승인 워크플로 미연계
✅ **권장**: 승인이 필요하면 'Set Workflow for Maintenance Notifications' 활동에서 SAP가 제공하는 표준 워크플로를 먼저 검토하고, 부족하면 사용자 상태나 자체 워크플로(SWDD)로 보완

### 4. 한국 현장: 언어 혼용 오류
✅ **권장**: 코드는 숫자나 짧은 영문, 텍스트는 한국어로 번역 유지 (QS41에서 언어별 텍스트)

### 5. 통보 미완료 → 오더 미종료 문제
❌ **하지 말 것**: 오더만 TECO하고 통보는 미완료로 두기
✅ **권장**: 오더를 기술적 완료할 때 뜨는 창에서 연결된 통보도 함께 완료하거나, IW28에서 미완료 통보를 정기 점검

## S/4 HANA 신기능

- IW21~IW29는 S/4HANA on-premise에서도 그대로 사용
- Fiori 앱 'Manage Maintenance Notifications and Orders'로 통보와 오더를 한 화면에서 처리
- 모바일 통보는 SAP Service and Asset Manager (별도 라이선스)

## 확장: 워크플로 통합 (Advanced)

**T-code: SWDD** (Workflow Definition)

자체 워크플로 설계 예시:

```
시작: 통보 생성 이벤트 (통보유형 M2)
→ 담당 계획 그룹에 작업 항목 전달
→ 검토: 승인 / 반려
→ 승인 시 오더 생성 단계 호출
```

## 다음 단계
- 보전계획 스케줄링 (IP10, IP30) — `preventive-maintenance.md` 참조
- 고장 원인 분석 및 RCA (Root Cause Analysis)
- 보전비 분석 (KPI)
