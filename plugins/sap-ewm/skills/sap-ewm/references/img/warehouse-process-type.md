# 창고 프로세스 유형 (Warehouse Process Type) IMG 구성 가이드

## SPRO 경로

```
SPRO → SCM Extended Warehouse Management → Extended Warehouse Management
  → Cross-Process Settings → Warehouse Task → Define Warehouse Process Type
```

## 필수 선행 구성

- [ ] 창고번호 정의·할당 — SPRO
- [ ] Storage Type (저장타입) 정의 — SPRO → Master Data → Define Storage Type
- [ ] Storage Section (저장섹션) 정의 — SPRO → Master Data

## 구성 단계

창고 프로세스 유형(WPT)은 창고작업(Warehouse Task) 하나의 이동 방식을 제어합니다. 입고부터 출하까지의 흐름 전체를 정의하는 객체가 아닙니다. 여러 단계의 이동은 저장 제어(Storage Control)로 구성합니다. 아래 유형 코드는 예시이며, 시스템에 있는 표준 유형을 복사해 자체 유형을 만듭니다.

### 1단계: 입하 프로세스 유형 (Inbound Process Types)

- 범주(category): 적치(Putaway)
- 예시 구분: 일반 적치, 반품 적치, 특수 보관 적치
- 품질검사는 WPT가 아니라 검사 규칙과 검사 문서(/SCWM/QIDPR, /SCWM/QINSP)로 제어하고, 검사 중 재고는 재고 유형(stock type)으로 구분
- 입고 납품의 적치 작업 생성: /SCWM/TODLV_I 또는 자동 생성 설정

### 2단계: 출고 프로세스 유형 (Outbound Process Types)

- 범주: 불출(Stock Removal)
- 예시 구분: 일반 피킹, 긴급 피킹, 대량 피킹
- 피킹 재고 선택: 저장타입 탐색 순서와 Stock Removal Rule (Goods Issue Process → Strategies)
- Wave 자동 생성 여부는 WPT의 지시자로 정하고, 조건에 맞는 Wave Template이 있어야 동작
- 포장과 스테이징을 거치는 다단계 출고는 프로세스 지향 저장 제어로 구성

### 3단계: 내부 이동 프로세스 유형 (Internal Movement Types)

- 범주: 내부 창고 이동(Internal Warehouse Movement)

#### 보충 (Replenishment) — T-code: /SCWM/REPL

| 방식 | 시작 조건 |
|------|----------|
| Planned | 재고가 최소 수량 아래로 내려가면 최대 수량까지 보충 |
| Order-related | 미결 출고 요청 수량 기준 |
| Automatic | 창고작업 확인 시 시스템이 백그라운드에서 점검 |
| Direct | 피킹 중 빈이 비었을 때 (고정 빈에서만) |

최소·최대 수량은 창고 제품 마스터의 저장타입 데이터 또는 빈 단위로 지정합니다.

```
예시 (planned): 피킹 빈 재고 100, 최소 200, 최대 500
보충 수량 = 500 - 100 = 400
```

#### 재배치 (Rearrangement) — T-code: /SCWM/REAR

- 현재 보관 위치와 슬로팅(/SCWM/SLOT) 결과의 최적 저장타입·섹션·빈 타입을 비교해 이동 작업 생성

#### 재고 전기 변경 (Posting Change) — T-code: /SCWM/POST

- 범주: Posting Change
- 재고 유형, 배치, 소유자 등 재고 속성을 바꿀 때 사용 (예: 차단 → 가용)
- 실사 차이 조정은 별도 처리: 실사 문서 전기(/SCWM/PI_PROCESS) 후 /SCWM/DIFF_ANALYZER로 ERP에 전기

### 표준 범주 정리

| 범주 | 비고 |
|------|------|
| Putaway / Stock Removal / Internal Warehouse Movement | 적치 / 불출 / 내부 이동 |
| Goods Receipt Posting / Goods Issue Posting | 빈 이동 없이 입고·출고 전기 |
| Posting Change | 재고 속성 변경 |
| Physical Inventory / Cross-Line Putaway | 시스템이 제어 |

### 4단계: 프로세스 유형 결정 (Determination)

납품 품목마다 아래 값의 조합으로 WPT가 결정되고, 더 구체적인 조합부터 순서대로 찾습니다.

- 문서 유형, 품목 유형
- 납품 우선순위
- 제품 마스터의 프로세스 유형 결정 지시자

### 5단계: Activity Area와 Queue

```
Activity Area = 같은 활동(적치, 피킹 등)을 하는 빈의 묶음
→ 빈 정렬(Bin Sorting)로 작업 순서를 정함
Queue = 창고오더를 리소스에 나누는 대기열
→ Resource Group에 Queue 순서를 할당, 리소스는 /SCWM/RSRC
```

작업자 수나 팀 편성은 Activity Area가 아니라 리소스와 리소스 그룹으로 관리합니다.

### 6단계: Warehouse Order 생성 규칙 (Warehouse Order Creation Rule)

```
SPRO → Cross-Process Settings → Warehouse Order → Define Creation Rule for Warehouse Orders
```

이 규칙은 만들어진 창고작업을 창고오더로 묶는 기준(품목 수, 중량, 용적, 정렬)입니다. 창고작업을 언제 만들지는 아래에서 정합니다.

| 생성 시점 | 방법 |
|----------|------|
| 자동 | Wave 자동 릴리스, 입고 전기 후 자동 생성 설정(PPF) |
| 수동 | /SCWM/TODLV_I, /SCWM/TODLV_O, /SCWM/WAVE에서 릴리스, /SCWM/MON |

## 구성 검증

```
1. 입하: PO → 입고 납품 → 입고 전기 → 적치 작업의 WPT와 목적지 빈 확인
2. 출고: SO → 출고 납품 → Wave 릴리스 → 피킹 작업의 WPT와 원천 빈 확인
3. 보충: /SCWM/REPL 실행 → 제안 수량 확인
4. /SCWM/MON: 미확인 작업과 예외 확인
```

## 주의사항

1. **WPT가 결정되지 않음**
   - 결과: 창고작업 생성 불가
   - 해결: 결정 테이블의 문서 유형·품목 유형 조합과 제품 마스터 지시자 확인

2. **피킹 작업 미생성**
   - 원인: Wave 미릴리스, 재고 부족, 저장타입 탐색 순서 누락
   - 해결: /SCWM/WAVE 릴리스 또는 /SCWM/TODLV_O 실행 후 로그 확인

3. **자동 Wave 릴리스 실패**
   - 확인: Wave Template의 Release Method(Automatic / Immediate / Manual)와 릴리스 시각

4. **운영 중 설정 변경**
   - 이미 만들어진 작업에는 소급되지 않으므로 미결 작업을 정리한 뒤 변경

---

**연관 문서**: [적치 전략](putaway-strategy-ewm.md) | [RF 프레임워크](rf-framework.md) | [Wave/Packing](wave-packing.md)
