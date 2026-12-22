# 이동유형(Movement Type) IMG 구성 가이드

## SPRO 경로
`SPRO → Materials Management → Inventory Management and Physical Inventory → Movement Types → Copy, Change Movement Types`

T-code: **OMJJ**

## 필수 선행 구성
- [ ] 회사코드 및 플랜트 정의 (OX02, OX10)
- [ ] 평가클래스 정의 (OMSK)
- [ ] 계정결정 매트릭스 (OBYC) — 중요!

## 이동유형 분류체계

### 입고 계열 (10x~12x)
| 이동유형 | 명칭 | 용도 | GR/IR 영향 |
|---------|------|------|-----------|
| 101 | PO Goods Receipt | 구매주문 입고 | 예 |
| 102 | Reversal of PO Goods Receipt | 구매주문 입고 취소 | 예 |
| 122 | Return Delivery to Vendor | 공급업체 반품 | 예 |

### 출고 계열 (20x~26x)
| 이동유형 | 명칭 | 용도 | 자동전기 |
|---------|------|------|---------|
| 201 | Goods Issue for Cost Center | 코스트센터 출고 | GBB(자재소비) |
| 202 | Reversal of 201 | 코스트센터 출고 취소 | GBB(자재소비) |
| 261 | Goods Issue for Order | 생산오더 출고 | GBB(자재소비) |

### 이전 계열 (30x~39x)
| 이동유형 | 명칭 | 용도 | 계정영향 |
|---------|------|------|---------|
| 301 | Transfer Plant to Plant (One-Step) | 플랜트 간 이전 (1단계) | 평가영역이 다르면 전기 |
| 303 | Transfer Plant to Plant (Two-Step, Removal) | 플랜트 간 이전 출고 (2단계 중 1) | 평가영역이 다르면 전기 |
| 305 | Transfer Plant to Plant (Two-Step, Placement) | 플랜트 간 이전 입고 (2단계 중 2) | 아님 |

### 특수 계열 (54x, 56x)
| 이동유형 | 명칭 | 용도 | 계정영향 |
|---------|------|------|---------|
| 541 | Transfer to Subcontracting Stock | 외주처 제공 재고로 이전 | 아님 |
| 543 | Consumption from Subcontracting Stock | 외주 입고 시 제공 자재 소비 | GBB(외주 소비, 수정자 VBO) |
| 551 | Scrapping | 스크랩 처리 | GBB(스크랩, 수정자 VNG) |
| 561 | Initial Entry of Stock | 기초재고 입력 | GBB(기초재고, 수정자 BSA) |

## 구성 단계: OMJJ 상세설정

SAP는 표준 이동유형을 그대로 쓰도록 권장합니다. 새 이동유형이 필요하면 비슷한 표준 이동유형을 복사해 9, X, Y, Z로 시작하는 번호로 만듭니다.

### 1단계: 이동유형 복사
```
OMJJ → Movement type 선택 → 작업 영역 지정
├─ From: 201 (복사할 표준 이동유형)
├─ To:   901 (새 이동유형)
└─ Copy as → 종속 항목까지 모두 복사
```

### 2단계: 계정결정 연결 — 매우 중요!
```
이동유형 → 값 문자열(Value String) → 트랜잭션 키 → OBYC → GL 계정
├─ 101 (재고 입고) → BSX(재고), WRX(GR/IR), 차이가 있으면 PRD
├─ 201 → BSX(재고), GBB(수정자 VBR)
└─ 122 → BSX, WRX (101의 반대 방향)
```

- 이동유형에서 바꿀 수 있는 부분은 **계정 수정자(Account Grouping, OMWN)** 입니다. 트랜잭션 키 GBB, KON, PRD에 적용됩니다.
- 값 문자열과 수량 문자열을 바꾸는 것은 수정(modification)으로 간주되므로 건드리지 않습니다.

### 3단계: 뷰별 제어 항목 확인

OMJJ는 제어 항목을 여러 뷰로 나누어 보여줍니다. 복사한 이동유형은 모든 뷰를 확인합니다.

```
├─ 입력 제어, 필드 선택: 화면에서 필수/선택으로 받을 필드
├─ 허용 트랜잭션: 이 이동유형을 쓸 수 있는 T-code
├─ 수량/금액 갱신 제어: 재고 유형과 특수재고 표시별 항목
├─ 계정 수정자
├─ 역이동/후속 이동유형
└─ 이동 사유(Reason for Movement)
```

과다·과소입고 허용률은 이동유형이 아니라 PO 품목에서 정합니다. 입고 허용한도는 OMC0에서 관리합니다.

### 4단계: 재고유형

```
Movement Type 101 (GR) 입고 시 재고유형:
├─ Unrestricted Use (자유사용재고)
├─ Quality Inspection (품질검사재고)
└─ Blocked Stock (차단재고)
```

세 유형 모두 평가 대상 재고이며, 같은 평가클래스면 같은 재고 계정(BSX)에 전기됩니다. 재고유형별로 GL 계정이 나뉘지 않습니다. 기본값은 PO 품목의 재고유형 또는 자재마스터 설정을 따릅니다.

### 5단계: 역이동(Reversal) 설정

```
Movement Type 101 (GR)
  ↓
Reversal MT: 102 (표준은 이동유형 + 1)
  ├─ 수량: 반대 방향
  ├─ 금액: 원 자재문서를 참조해 취소하면 원 전기 금액
  └─ GL Entry: 역전기
```

새 이동유형을 만들 때는 역이동유형도 함께 복사하고 OMJJ의 역이동/후속 이동유형 뷰에 등록합니다.

**검증**: MIGO 입고 후 MIGO에서 취소(ECC는 MBST도 가능) → 역이동 설정 확인

## 구성 검증

### 검증 1: 이동유형 조회 (OMJJ)
```
T-code: OMJJ
└─ 101을 검색 → GR for PO 확인
   ├─ 허용 트랜잭션에 MIGO 포함 ✓
   └─ 역이동 102 설정 ✓
```

### 검증 2: 자재 입고 트랜잭션 (MIGO)
```
T-code: MIGO (Goods Movement)
├─ Movement Type: 101
├─ PO #: 4500012345
├─ Material: TEST-MAT-001
├─ Qty: 100 EA
└─ Post ✓
   ├─ MM: 자재문서 생성, 재고 수량 증가 (MMBE)
   └─ FI: 회계문서 생성, 재고 금액 증가 (MM03 Accounting 1)
```

### 검증 3: 자동전기 검증 (FB03)
```
T-code: FB03 (Document Display)
├─ Document: (MIGO 후 시스템 자동생성번호)
└─ Document Type: WE (Goods Receipt, 표준 설정)
   ├─ Line 1: 101100 (Inventory) 차변 ✓
   └─ Line 2: 131000 (GR/IR) 대변 ✓
```

계정 번호는 예시입니다.

## 주요 설정 패턴

### 패턴 1: 표준 PO Goods Receipt (101)
```
Movement Type: 101
├─ 차변: 재고 (BSX)
├─ 대변: GR/IR (WRX)
└─ Reversal: 102
```

### 패턴 2: PO 없는 입고 (501)
```
Movement Type: 501
├─ 용도: PO 없는 입고 (자유사용재고)
├─ 차변: 재고 (BSX)
├─ 대변: GBB (수정자 ZOB)
└─ Reversal: 502
```

### 패턴 3: 코스트센터 출고 (201)
```
Movement Type: 201
├─ 용도: 코스트센터 소비
├─ 차변: 자재소비 (GBB, 수정자 VBR)
├─ 대변: 재고 (BSX)
└─ Cost Center: 출고 시 입력
```

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 이동유형 정의 | OMJJ | OMJJ (동일) |
| 계정 수정자 | OMWN | OMWN (동일) |
| 자재문서 저장 | MKPF / MSEG | MATDOC |
| 입력 화면 | MIGO, MB01, MB1A 등 | MIGO (MB01, MB1A, MBST 등은 사용 불가) |
| Material Ledger | 선택 | 필수 |

## 주의사항

### 1. 계정 수정자 오류 → 전기 실패
**문제**: 새 이동유형의 계정 수정자에 해당하는 GBB 계정이 OBYC에 없음
```
MIGO 실행 → 계정결정 에러 (메시지 M8 147)
```
**해결**: OMWN에서 수정자 확인 → OBYC GBB에 같은 수정자 + 평가클래스로 계정 지정

### 2. 송장 허용한도 설정 과도
**문제**: OMR6(송장 허용한도)에서 상한을 너무 높게 설정 (예: 50%) → 오류 송장도 통과
```
MIRO → 송장금액이 PO의 50% 차이도 차단 없이 전기됨
```
**해결**: OMR6 → 내부 기준에 맞게 상한 축소, 초과 건은 MRBR에서 검토 후 해제

### 3. 표준 이동유형 직접 수정
**문제**: 표준 이동유형(101 등)의 설정을 직접 바꿈
```
결과: 표준 프로세스 전체에 영향, 업그레이드 시 충돌
```
**해결**: 표준은 그대로 두고 9, X, Y, Z 번호로 복사해 사용. WM/EWM의 이동유형은 재고관리 이동유형과 별개의 설정임에 주의

### 4. Reversal Movement Type 미설정
**문제**: 새 이동유형으로 전기한 뒤 취소하려 하니 역이동 설정 누락
```
결과: 자재문서 취소 불가
```
**해결**: 원 이동유형과 역이동유형을 함께 복사하고 OMJJ에서 연결

## 참고 자료

- **SAP 공식**: IMG → Materials Management → Inventory Management and Physical Inventory → Movement Types
- **T-code**: OMJJ(정의), MIGO(통합 화면), MB01(구매오더 입고, ECC), MBST(자재문서 취소, ECC)
- **심화**: OMWN(Account Grouping), OBYC(계정결정), OMWB(시뮬레이션)
