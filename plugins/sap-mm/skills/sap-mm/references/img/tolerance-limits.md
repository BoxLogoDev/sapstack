# 허용한도(Tolerance Limits) IMG 구성 가이드

## SPRO 경로
- 송장 허용한도: `SPRO → Materials Management → Logistics Invoice Verification → Invoice Block → Set Tolerance Limits`
- 입고 허용한도: `SPRO → Materials Management → Inventory Management and Physical Inventory → Goods Receipt → Set Tolerance Limits`

Primary T-codes: **OMR6** (송장 허용한도 — 가격과 수량), **OMC0** (입고 허용한도), **OMRX** (공급업체별 허용한도)

## 필수 선행 구성
- [ ] 회사코드(OX02) 및 구매조직(OX08) 정의
- [ ] 공급자 마스터 — ECC: XK01/XK02, S/4: BP
- [ ] Invoice Verification (MIRO) 기본 설정

## 핵심 개념: 3-Way Match vs 2-Way Match

```
2-Way Match (PO 품목에 Goods Receipt 표시 없음):
PO vs 송장

3-Way Match (PO 품목에 Goods Receipt 표시 있음):
PO vs GR(Goods Receipt) vs 송장
  ├─ PO: 주문량/금액 기준
  ├─ GR(MIGO): 실제 입고 확정
  └─ IV(MIRO): 송장 연결 (GR-Based IV를 켜면 입고 건별로 대조)
```

## 구성 단계

### 1단계: 송장 허용한도 정의 (OMR6)

T-code: **OMR6** (Tolerance Limits: Invoice Verification)

회사코드와 허용한도 키(Tolerance Key) 조합마다 상한·하한을 절대값과 퍼센트로 지정합니다. 키는 표준으로 정해져 있으며 새로 만들지 않습니다.

| 키 | 검사 대상 |
|----|----------|
| AN | 주문 참조 없는 품목의 금액 |
| AP | 주문 참조 품목의 금액 |
| BD | 소액 차이 자동 처리 |
| BR | 주문가격단위 수량 차이 비율 (입고 전 송장) |
| BW | 주문가격단위 수량 차이 비율 (입고 후 송장) |
| DQ | 수량 차이 초과 금액 |
| DW | 입고 수량이 0일 때 수량 차이 |
| KW | 운반비 등 배송비용 조건 차이 |
| LA | 한도 PO(blanket) 금액 |
| LD | 한도 PO(blanket) 기간 |
| PP | 가격 차이 |
| PS | 추정 가격의 가격 차이 |
| ST | 일자 차이 |
| VP | 이동평균가 차이 |

#### OMR6 설정 예시 (키 PP, 값은 예시)

```
Company Code: 1000 / Tolerance Key: PP (가격 차이)
├─ Lower limit: 2 %
└─ Upper limit: 3 % 및 절대값 한도
```

절대값과 퍼센트를 함께 검사하도록 설정하면 둘 중 하나만 넘어도 한도 초과로 봅니다.

**초과 시 처리:**

```
MIRO에서 상한 초과 시:
├─ 경고 메시지 표시
├─ 송장은 전기되지만 지급 차단(Payment Block R) 설정
└─ 원인 해소 또는 승인 후 MRBR에서 차단 해제
```

### 2단계: 수량 허용한도

수량은 세 곳에서 통제합니다.

| 위치 | 통제 내용 |
|------|----------|
| PO 품목 Delivery 탭 (자재 마스터의 Purchasing Value Key에서 제안) | 과다입고·부족입고 허용률, 무제한 과다입고 |
| **OMC0** | 입고 시 주문가격단위 수량 차이 (키 B1, B2) |
| **OMR6** 키 DQ, DW | 송장 수량과 입고 수량의 차이 |

과다입고 허용률을 넘으면 MIGO에서 오류가 발생합니다.

### 3단계: 공급업체별 허용한도 (OMRX)

T-code: **OMRX** (Vendor-Specific Tolerances)

1. 회사코드별로 허용한도 그룹을 만들고 소액 차이 한도를 지정
2. 공급업체 마스터의 회사코드 데이터에 허용한도 그룹 할당

품목별 가격·수량 검사는 공급업체 그룹과 관계없이 OMR6 값을 따릅니다.

### 4단계: 사용자 허용한도 그룹 (OMRB, OMRC)

- **OMRB** — 송장검증용 허용한도 그룹 정의
- **OMRC** — 사용자를 허용한도 그룹에 할당

메시지의 오류/경고 유형은 **OMRM** (고객별 메시지)에서 조정합니다.

## 구성 검증

### 검증 1: OMR6 설정 확인
- [ ] 회사코드별로 PP, DQ, DW, ST 키가 존재
- [ ] 상한·하한이 내부 기준과 일치

### 검증 2: 입고 허용한도 확인
- [ ] OMC0 설정값
- [ ] PO 품목 Delivery 탭의 과다입고·부족입고 허용률

### 검증 3: 공급업체별 설정 확인
- [ ] OMRX 그룹과 공급업체 마스터 할당

### 검증 4: 실제 MIRO 거래로 엔드-투-엔드 테스트

**시나리오: 가격 초과 테스트**

```
1. PO: 100 EA × 100 USD = 10,000 USD
2. GR (MIGO): 이동유형 101, 100 EA
3. IV (MIRO): 100 EA, 10,350 USD (단가 3.5% 초과)
   └─ PP 상한 3 % → 초과 → 송장 전기 + 지급 차단
4. MRBR: 차단된 송장 확인 후 해제
```

**시나리오: 수량 초과 청구 테스트**

```
1. PO: 100 EA × 100 USD
2. GR (MIGO): 95 EA
3. IV (MIRO): 100 EA 청구
   └─ 초과 5 EA × 100 USD = 500 USD를 DQ 상한과 비교
      ├─ 상한 이내 → 차단 없이 전기
      └─ 상한 초과 → 전기 + 지급 차단
```

## MIRO 자동화 & 3-Way Match 프로세스

### MIRO 거래 흐름 (GR/IR)

```
PO 번호 입력 → PO와 GR 내역 제안
    ↓
송장 금액·수량 입력 → OMR6 키별 비교
    ↓
[Post] → 차변 GR/IR (WRX) + 매입세 / 대변 공급업체
    └─ 가격 차이는 자재의 가격 통제에 따라 재고 또는 가격차이(PRD) 계정으로 전기
    ↓
차단된 송장은 MRBR에서 해제 → F110 지급
```

## 주의사항

### 1. 허용한도 설정 과도 → 오류 송장 통과
**문제**: OMR6 키 PP의 상한을 50%로 설정
**해결**: 내부 기준에 맞게 상한을 낮추고, 차단된 송장은 MRBR에서 검토

### 2. 허용한도 미설정 → 의도와 다른 검사
**문제**: 새 회사코드에 OMR6 값이 없음
**해결**: 참조 회사코드에서 허용한도 키를 복사한 뒤 값 조정

### 3. 공급업체별 그룹을 가격 통제 수단으로 오해
**문제**: OMRX 그룹에 엄격한 한도를 넣으면 품목 가격 검사가 엄격해질 것으로 기대
**해결**: OMRX는 송장 총액의 소액 차이 처리용. 가격 검사는 OMR6로 관리

### 4. GR/IR 불일치 → 지급 차단
**문제**: GR 50 EA, 송장 100 EA 청구
**해결**: 추가 입고를 기다린 뒤 MRBR에서 해제하거나, 공급업체에 Credit Memo 요청

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 허용한도 | OMR6, OMC0 | 동일 |
| 공급업체 마스터 | XK01, XK02 | BP |
| 차단 송장 해제 | MRBR | MRBR 또는 Fiori 앱 |

## 참고 자료

- **T-codes**: OMR6(송장), OMC0(입고), OMRX(공급업체별), OMRB/OMRC(사용자 그룹), OMRM(메시지), MIRO(검증), MRBR(차단 해제)
