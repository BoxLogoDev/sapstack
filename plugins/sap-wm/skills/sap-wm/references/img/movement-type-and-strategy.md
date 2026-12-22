# WM 이동유형 & 입출고 전략 구성 가이드

## SPRO 경로

SPRO의 `Logistics Execution → Warehouse Management` 영역에서 아래 활동 제목을 검색합니다.

| 활동 제목 | T-code |
|----------|--------|
| Define Movement Types (WM 이동유형) | OMLJ |
| Define Movement Types (재고관리 인터페이스) | OMLR |
| Activate Storage Type Search | OMLY |
| Define FIFO Strategy / Define LIFO Strategy | OMLQ / OMLS |
| Define Strategy for Large/Small Quantities | OMM9 |
| Define Strategy for Fixed Bins / Open Storage / Empty Storage Bin / Addition to Existing Stock | |

## 필수 선행 구성
- [ ] Warehouse, Storage Type, Bin 정의 완료
- [ ] Material Master WM 뷰 (저장유형 지시자, 고정 빈)
- [ ] Plant/Storage Location → Warehouse 할당 (T320)

## 구성 단계

### 1단계: WM 이동유형 정의

**T-code: OMLJ** (WM 이동유형) / **OMLR** (재고관리 인터페이스: MM ↔ WM 이동유형 연결)

MM(자재관리) 이동유형과 WM 이동유형을 연계합니다.

#### 예시: 입고(GR) 이동유형 매핑

```
MM 이동유형 101 (Goods Receipt, PO 참조) → WM 이동유형 101 (예시)

Step 1: MIGO 전기
├── MM 재고 증가 (재고 유형은 PO/자재 설정에 따라 가용 또는 품질검사)
├── 입고 임시 영역(예: ST 902)에 Quant 생성 (빈은 보통 PO 번호 등 동적 빈)
└── Putaway TR 자동 생성 (OMLR 설정)

Step 2: TR 기준 TO로 적치
├── TO 생성: LT04 / LB10 또는 자동 TO 설정(OMKX)
├── 저장유형 탐색(OMLY) → 적치 전략 → 빈 제안
└── TO 확인(LT12) 후 저장 빈에 재고 반영
```

### 2단계: 적치 전략 (Putaway Strategy) 정의

**T-code: OMMK** (적치 전략) / **OMLY** (저장유형 탐색)

전략은 자재가 아니라 **저장유형**에 지정합니다. 자재별 차이는 자재 마스터의 저장유형 지시자와 탐색 순서로 만듭니다. 전체 지시자는 `putaway-picking-strategy.md`를 참조합니다.

#### 전략 1: 고정 빈 (Fixed Bin) — F

- 빈: 자재 마스터 WM 뷰의 고정 빈 (저장유형별)
- 빈이 꽉 차면 탐색 순서의 다음 저장유형으로 넘어가도록 OMLY 구성
- 용도: 회전이 빠른 피킹 선반

#### 전략 2: 개방 저장소 (Open Storage) — C

- 저장유형이나 섹션 단위로 큰 빈 하나에 여러 Quant 보관
- 용도: 바닥 적재, 큰 자재

#### 전략 3: 추가 및 새 빈 — I / L

- I (Addition to Existing Stock): 같은 자재가 있고 용량이 남은 빈에 추가, 없으면 빈 빈 탐색
- L (Next Empty Bin): 비어 있는 다음 빈
- 용도: 랙, 회전율이 고르지 않은 자재

### 3단계: 피킹 전략 (Picking Strategy) 정의

**T-code: OMLQ** (FIFO) / **OMLS** (LIFO) / **OMM9** (Large/Small)

#### 전략 1: FIFO (First In, First Out) — F

- 저장유형 안에서 Quant의 입고일(GR date)이 가장 오래된 것부터 제안
- 저장유형을 넘어 창고 전체로 적용하려면 Stringent FIFO (`***`)
- **유통기한 기준이 아닙니다.** 유통기한 순서는 H 전략(Shelf Life Expiration)을 씁니다

#### 전략 2: LIFO (Last In, First Out) — L

- 가장 최근 입고 Quant부터 제안
- 용도: 블록 적재처럼 나중에 쌓은 것을 먼저 꺼내야 하는 물리적 구조
- 식품·의약품처럼 기한이 있는 품목에는 쓰지 않습니다

#### 전략 3: Large/Small 수량 분리 — M

- 자재 마스터의 제어 수량과 비교해 대량은 벌크 저장유형, 소량은 피킹 저장유형에서 제안
- 저장유형 탐색 순서에 소량용과 대량용 유형을 함께 넣어야 동작

#### 구역별 피킹

WM에는 구역별 피킹이라는 불출 전략이 없습니다. 피킹 영역(picking area)과 납품 그룹으로 TO를 나누어 같은 효과를 냅니다.

## 구성 검증

**T-code: LB03** (Display Transfer Requirement) / **LT22** (저장유형별 TO 조회)

```
테스트 1: 입고
├── MIGO 입고 처리
└─→ LB10 (저장유형별 TR 목록)에서 Putaway TR 확인

테스트 2: 적치
├── LX02 (Stock List): 입고 임시 영역(예: 902)에 GR 수량 확인
├── LT04로 TO 생성 → 제안된 저장유형과 빈 확인
└─→ LT12로 확인 후 LX02 재조회

테스트 3: 피킹
├── Delivery 생성 (VL01N)
├── LT03로 피킹 TO 생성 → 불출 전략에 따른 출고 빈 확인
└─→ TO 확인(LT12) 후 Goods Issue (VL02N)
```

## 주의사항

### 1. 고정 빈 과포화
✅ **권장**: 용량 점검과 보충(replenishment) 기준 수량을 함께 설정

### 2. Putaway 전략 충돌
✅ **권장**: 저장유형 지시자를 자재 특성별로 몇 개만 두고 탐색 순서를 단순하게 유지

예시:
```
저장유형 지시자 FIX (피킹 선반 자재) → 001
저장유형 지시자 BLK (대량 자재)     → 002
```

### 3. FIFO vs LIFO 오류
❌ **하지 말 것**: 식품에 LIFO 적용
✅ **권장**: 유통기한 품목 → H (SLED), 그 외 선입선출 품목 → F 또는 `***`

### 4. 한국 현장: 빈 라벨
✅ **권장**: 저장유형, 빈 번호(최대 10자), 한국어 구역명, 검증용 바코드를 함께 표시. 자재와 수량은 바뀌므로 빈 라벨에 넣지 않기

## S/4 EWM 전환 시 고려사항

WM → EWM:
1. TR/TO → Warehouse Request, Warehouse Task, Warehouse Order
2. 적치 전략 → Putaway Rule, 불출 전략 → Stock Removal Rule (다시 설계)
3. LM00 RF → /SCWM/RFUI

## 다음 단계
- 고급: RF Framework, Wave Management — EWM으로 전환 권장
