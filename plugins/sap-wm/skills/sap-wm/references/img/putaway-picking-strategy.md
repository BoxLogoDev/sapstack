# 입출고 전략 (Putaway/Picking Strategy) IMG 구성 가이드

## SPRO 경로
`SPRO → Logistics Execution → Warehouse Management → Strategies`

## 필수 선행 구성
- [ ] 창고 구조 정의 (warehouse-structure.md)
- [ ] 저장유형 정의 (OMM7)
- [ ] 자재 마스터 WM 뷰 (MM01)

## 구성 단계

### 1. 입고 전략 (Putaway Strategy) — SPRO
- `SPRO → WM → Strategies → Putaway Strategies`
- 전략 유형:
  - **B (Bulk Storage)**: 대량 보관 영역
  - **C (Open Storage)**: 개방형 저장
  - **F (Fixed Bin)**: 고정 빈 (Master에 설정)
  - **I (Addition to Existing Stock)**: 기존 재고에 추가
  - **L (Next Empty Bin)**: 빈 빈 자동 검색
  - **P (Storage Unit Type)**: 팔레트 유형별 보관
  - **K (Near Picking Bin)**: 고정 피킹 빈 근처 예비 보관

### 2. 저장유형별 전략 할당 — T-code: OMMK
- Storage Type → Putaway Strategy 매핑
- 저장유형 제어 데이터 (OMM7): 혼합 보관, 용량 점검, 기존 재고 추가 허용 여부

### 3. 출고 전략 (Picking Strategy) — SPRO
- `SPRO → WM → Strategies → Picking Strategies`
- 전략 유형:
  - **F (FIFO)**: 저장유형 안에서 입고일(GR date)이 오래된 Quant 우선
  - **L (LIFO)**: 가장 최근 입고 Quant 우선
  - **\*\*\* (Stringent FIFO)**: 창고번호 전체 기준 FIFO
  - **H (Shelf Life Expiration)**: 유통기한 임박 우선 (창고번호에서 SLED 관리 활성화 필요)
  - **M (Large/Small Quantity)**: 소량/대량 분기
  - **P (Fixed Bin)**: 고정 빈
  - **A (Partial Quantities)**: 부분 수량(개봉 파렛트) 우선

### 4. 저장유형 탐색 — T-code: OMLY
- 저장유형 지시자(자재 마스터)와 처리 유형(적치/불출)별로 탐색할 저장유형 순서를 지정
- 불출 전략 자체는 저장유형 제어 데이터에서 지정

### 5. Material Master WM View 연결 — T-code: MM02
- View: Warehouse Management 1/2
- Fields:
  - Storage bin (고정 빈 전략 시 필수)
  - WM 단위
  - Picking area
  - Storage Type Indicator

## 구성 검증
- LT01 수동 TO 생성 시 자동 Putaway/Picking 전략 적용 확인
- LS25 Quants per Storage Bin으로 재고 배치 검증
- LX03 Bin Status Report로 빈별 상태 확인

## 주의사항
- Fixed Bin 전략 사용 시 자재 마스터에 Storage Bin 필수 지정
- FIFO 전략은 Quant의 GR Date 기준 — 배치 관리 여부와 무관하게 입고일이 정확해야 함
- 저장유형 변경은 재고가 없을 때만 안전
- **S/4HANA**: WM은 목표 아키텍처가 아님 — EWM 또는 Stock Room Management 전환
