# EWM 적치 전략 (Putaway Strategy) IMG 구성 가이드

## SPRO 경로

```
SPRO → SCM Extended Warehouse Management → Extended Warehouse Management
  → Goods Receipt Process → Strategies
     ├── Storage Type Search (저장타입 탐색 순서)
     └── Putaway Rules (저장타입별 빈 결정 규칙)
```

## 필수 선행 구성

- [ ] Storage Type (저장타입) 정의 — SPRO → Master Data → Define Storage Type
- [ ] Storage Section (저장섹션) 정의 — SPRO → Master Data
- [ ] Bin (빈, 위치) 정의 — T-code: /SCWM/LS01
- [ ] 창고 제품 마스터의 Putaway Control Indicator

## 구성 단계

빈 결정 순서는 저장타입 → 저장섹션 → 빈 타입 → 빈입니다. 저장타입은 제품의 Putaway Control Indicator 등으로 찾은 탐색 순서를 따르고, 빈은 그 저장타입의 Putaway Rule로 정합니다. 아래 제품과 빈 번호는 예시입니다.

### 1단계: 고정 위치 적치 (Fixed Storage Bin)

- 제품에 지정된 고정 빈으로 적치
- 고정 빈은 ERP 자재 마스터가 아니라 EWM(창고 제품 마스터의 저장타입 데이터, 고정 빈 할당)에서 관리
- 장점: 작업자가 위치를 익히기 쉬움 / 단점: 재고가 없어도 빈을 점유
- 적용: 회전이 빠른 피킹 구역, 보관 조건이 정해진 제품

```
예시: 제품 ASPIRIN500 → 저장타입 0050 (온도 관리), 고정 빈 C-01-05, 최대 200개
```

### 2단계: 빈 빈 적치 (Empty Bin)

- 비어 있는 빈만 후보로 삼아 정렬 순서대로 선택
- 부분적으로 찬 빈은 대상이 아님 (기존 재고에 추가하려면 3단계 규칙 사용)
- 후보 빈의 순서는 빈 정렬(sort sequence) 설정을 따름. 시스템이 실제 거리를 계산하지 않음
- 적용: 팔레트 랙

### 3단계: 기존 재고 추가 (Addition to Existing Stock)

- 같은 제품이 있는 빈에 용량이 허용하는 만큼 추가, 없으면 설정에 따라 빈 빈 탐색
- 배치 혼합, 유통기한이 다른 재고의 추가 허용 여부는 저장타입 설정으로 제한
- **이 규칙은 FIFO를 보장하지 않습니다.** 서로 다른 배치가 섞이면 선입선출이 어려워지므로 유통기한 관리 제품은 배치 혼합을 막는 편이 안전
- 선입선출과 유통기한 우선 출고는 불출 전략(Stock Removal Rule, Goods Issue Process → Strategies)으로 구성

### 그 밖의 표준 규칙

| 규칙 | 용도 |
|------|------|
| General Storage | 구역 단위로 여러 재고를 함께 보관 |
| Bulk Storage | 바닥 블록 적재 |
| Pallet Storage | 팔레트 유형별 빈 분할 |
| Near Fixed Picking Bin | 피킹 빈 가까이에 예비 재고 보관 |
| Manual Entry | 작업자가 빈 입력 |

### 4단계: 슬롯팅 (Slotting)

```
T-code: /SCWM/SLOT (Slot Products for Warehouse)
```

- 제품 속성, 수요, 포장 데이터를 조건 기법으로 평가해 적치 파라미터(Putaway Control Indicator, 저장섹션 지시자, 빈 타입, 최대 수량 등)를 결정
- 개별 빈 번호를 정하는 기능이 아님
- 순서: 실행 → 계획값 저장 → 검토 → 활성화 → 이후 적치에 반영
- 이미 보관된 재고는 재배치(/SCWM/REAR)로 이동

### 5단계: 저장 제어 (Layout-Oriented Storage Control)

- 원천 빈과 목적지 빈 사이에 중간 위치(예: 자동창고의 ID 포인트, 피킹 포인트)를 거치게 하는 설정
- 피킹 동선을 최적화하는 기능이 아님 (동선 순서는 Activity Area의 빈 정렬로 설정)
- HU로 관리하는 재고에만 적용. 원래의 창고작업은 중간 이동이 끝날 때까지 대기
- 검수, 분해, 부가 작업처럼 업무 단계를 나누는 것은 프로세스 지향 저장 제어(Process-Oriented)이며, 둘을 함께 쓰면 프로세스 지향이 먼저 결정됨

```
SPRO → Cross-Process Settings → Warehouse Task → Define Layout-Oriented Storage Process Control
```

## 구성 검증

```
/SCWM/TODLV_I: 테스트 납품으로 적치 작업 생성 → 로그에서 빈 결정 과정 확인
/SCWM/MON: 미확인 적치 작업, 빈별 재고 확인
/SCWM/LS03: 빈의 저장타입, 빈 타입, 차단 여부 확인
```

## 주의사항

1. **고정 빈 용량 초과**
   - 결과: 빈 결정 실패, 용량 점검이 꺼져 있으면 빈 초과
   - 해결: 저장타입 탐색 순서에 예비 저장타입 추가

2. **적치 규칙으로 FIFO를 해결하려는 설계**
   - 적치 규칙은 위치를, 불출 규칙은 순서를 정함. 배치 혼합 제한과 불출 규칙을 함께 설계

3. **용량 점검 누락**
   - 제품의 중량·용적과 빈 타입의 용량이 있어야 점검이 동작

4. **운영 중 설정 변경**
   - 새로 만드는 작업부터 적용. 이미 생성된 작업의 목적지는 그대로 유지

---

**연관 문서**: [프로세스 유형](warehouse-process-type.md) | [RF 프레임워크](rf-framework.md)
