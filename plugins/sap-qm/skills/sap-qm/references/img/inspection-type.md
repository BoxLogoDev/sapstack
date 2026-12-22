# 검사유형(Inspection Type) IMG 구성 가이드

## SPRO 경로
```
SPRO → Quality Management → Quality Inspection (활동 제목으로 검색)
├── Maintain Inspection Types (검사유형 정의)
├── Define Default Values for Inspection Type (기본값)
└── Maintain Inspection Lot Origins and Assign Inspection Types (발생 원천 ↔ 검사유형)

자재별 활성화 (마스터 데이터)
└── MM02 QM 뷰 또는 QA08 (일괄)
```

## 필수 선행 구성
- [ ] Plant 정의 및 플랜트별 QM 설정
- [ ] Material Master 생성 완료 (MM01)
- [ ] Inspection Plans 준비 (QP01)
- [ ] Sampling Procedures 정의 (QDV1)

## 구성 단계

### 1단계: 검사유형 정의

표준 검사유형을 그대로 쓰거나 복사해서 회사 유형을 만듭니다. 검사유형은 inspection lot origin에 배정되어야 자동 생성에 쓰입니다.

#### 01 — 수입검사 (Incoming Inspection)

| 항목 | 값 | 설명 |
|------|----|----|
| Inspection Type | `01` | 구매오더 입고 검사 |
| 생성 시점 | GR for PO | MIGO 전기와 함께 자동 생성 |
| 검사계획 | Material-based (QP01) | 자재별(필요 시 공급업체별) 검사계획 |
| Post to inspection stock | 자재별 설정 | 품질검사재고로 입고 |
| 완료 | Usage Decision (QA11) | 재고 전기 포함 |

**프로세스**:
```
입고 (Goods Receipt, MIGO)
└─→ 01 검사로트 자동 생성 (조회: QA33)
    ├── 품질검사재고로 입고
    ├── 합격: Unrestricted-use stock
    └── 불합격: Blocked stock / 반품 / 폐기
```

#### 03 — 공정검사 (In-Process Inspection)

| 항목 | 값 | 설명 |
|------|----|----|
| Inspection Type | `03` | 생산오더 공정 중 검사 (공정오더는 `13`) |
| 생성 시점 | 생산오더 생성 또는 릴리즈 | 자재의 검사 설정에 따름 |
| 검사 기준 | Routing 내 검사특성 (CA01) | operation별 검사 |
| Post to inspection stock | 해당 없음 | 재고와 무관 |

**프로세스**:
```
생산오더 릴리즈
└─→ 03 검사로트 자동 생성
    ├── 공정 중 결과 기록 (QE01 / QE11)
    └─→ 사용결정 (QA11)
```
불합격이 다음 공정 확정을 자동으로 막거나 재작업 오더를 만들지는 않습니다.

#### 04 — 생산 입고 검사 (Final Inspection at GR from Production)

| 항목 | 값 | 설명 |
|------|----|----|
| Inspection Type | `04` | 생산오더 입고 검사 |
| 생성 시점 | GR for order (이동유형 101) | 설정에 따라 조기 생성 가능 |
| 검사계획 | Material-based (QP01) | 완제품 검사 기준 |
| Post to inspection stock | 자재별 설정 | 합격 전 사용 차단 |

#### 10 / 11 / 12 — 출하검사 (Delivery Inspection)

| 항목 | 값 | 설명 |
|------|----|----|
| Inspection Type | `10` / `11` / `12` | 주문 있는 납품 / 주문 없는 납품 / 일반 납품 |
| 생성 시점 | SD 납품 생성 | |
| 재고 | 해당 없음 | 품질검사재고로 옮기지 않음 |

#### 02 / 05 / 06 / 08 / 09 — 기타 검사

| Inspection Type | 용도 |
|------|----|
| `02` | 출고(GI) 검사 |
| `05` | 기타 입고 (구매·생산 외) |
| `06` | 고객 반품 |
| `08` | 재고 이전 (stock transfer) |
| `09` | batch 정기 재검사 (QA07로 로트 생성) |

공급업체 현장에서 하는 source inspection은 quality info record에서 지정하며, QA51로 로트를 예약 생성합니다.

### 2단계: Material별 QM 활성화 (QA08)

**T-code: QA08** (일괄 처리) 또는 **Material Master (MM02 → Quality Management View → Inspection setup)**

각 자재에 대해 어떤 검사유형을 활성화할지 정의합니다. 저장 테이블은 QMAT입니다.

#### 예시: 구매 부품

```
Material: BEARING (베어링), Plant: 1000

Inspection setup:
├── Type 01 (수입검사) ✅ 활성
├── Type 03 (공정검사) ❌ (구매부품, 불필요)
└── Type 09 (정기 재검사) ✅ (유효기간 관리 batch인 경우)
```

**주요 설정 항목** (검사유형별):
```
├── Post to inspection stock
├── Inspect with task list / Inspect with material specification
├── Automatic assignment (검사계획 자동 배정)
├── Inspect characteristics
├── Skips allowed, Automatic usage decision
├── Sampling procedure 또는 100% inspection
└── Control of inspection lot creation (자재전표별, 오더별 등)

자재 단위 항목:
└── Inspection interval (MARC-PRFRQ, 정기 재검사 주기 — 일 단위)
```
검사계획 번호는 여기에 입력하지 않습니다. 자재 배정(MAPL), usage, lot size, 유효일이 맞는 계획이 자동 선택됩니다.

### 3단계: 사용결정과 재고 전기 연결

재고 전기 규칙은 검사유형별 IMG 표가 아니라 **UD 코드의 selected set (QS51)** 에서 코드별로 제안합니다.

```
합격 코드:
└── Unrestricted-use stock (이동유형 321)

불합격 코드:
├── Blocked stock (350)
├── Scrap (553)
└── Return delivery (122)
```
실제 전기 수량은 QA11의 inspection lot stock 탭에서 확정합니다. 상세는 `usage-decision.md`를 참조하세요.

### 4단계: 검사로트 자동 생성 조건 확인

```
Type 01:
├── 자재 QM 뷰에 Type 01 활성
├── 이동유형이 QM 대상 (QM check active)
└── Inspection lot origin 01 → Type 01 배정

Type 03:
├── 자재 QM 뷰에 Type 03 활성
├── Routing에 검사특성
└── 생산오더 생성/릴리즈
```

**실제 프로세스**:
```
MIGO (입고 처리)
└─→ 검사로트 자동 생성 (조회: QA33)
    ├── Lot number: 12자리, 번호범위에서 자동 채번
    ├── Lot size = 입고 수량
    ├── Inspection Plan 자동 배정
    └─→ System status: CRTD → REL (계획 배정·샘플 계산 후 릴리즈)
```

공급업체 등급에 따라 검사를 줄이려면 dynamic modification rule(QDR1)과 quality level을 사용합니다. 평가 점수가 로트 생성 조건으로 직접 쓰이지는 않습니다.

## 구성 검증

**T-code: QA08** (Collective Processing of Inspection Setup)

```
검증 체크리스트:

1. Material QM 활성화 확인:
   └── 검사유형 활성, 검사계획(QP03) status·usage·유효일

2. GR 입고 테스트:
   ├── 입고 처리 (MIGO)
   ├── 자동 검사로트 생성 확인 (QA33)
   └── 품질검사재고 확인 (MMBE / MB52)

3. 재고 전기 검증:
   ├── QA11 (사용결정) 수행
   └── MB51에서 자재전표 확인

4. Sampling 검증:
   └── 예: 1,000개 입고, ISO 2859-1 수준 II 보통검사 AQL 1.0
       → n=80, Ac 2 / Re 3
```

## 주의사항

### 1. Inspection Type 활성화 누락
❌ **하지 말 것**: Material Master에 QM 정보 미입력
✅ **권장**: MM02 → Quality Management View → Inspection setup에서 활성화

### 2. Inspection Plan 미연결
❌ **하지 말 것**: Inspection Type만 활성화, Plan 미준비
✅ **권장**: QP01로 검사계획을 만들고 자재 배정, usage, status(released)를 확인

**증상**: 로트가 CRTD 상태에 머물고 릴리즈되지 않음 → 계획 배정 후 QA02에서 처리

### 3. UD 후 재고 미전기
❌ **하지 말 것**: UD 코드만 입력하고 종료
✅ **권장**: inspection lot stock 탭에서 남은 수량(to be posted)이 0인지 확인

### 4. 한국 현장: Batch Number 추적 부재
❌ **하지 말 것**: 수입 검사 결과와 Material Batch 무관
✅ **권장**: 추적이 필요한 자재는 batch 관리(MM02 batch management requirement) 활성화. 재고가 있으면 변경이 제한되므로 초기에 결정

### 5. 공급업체별 검사 강도 미구분
❌ **하지 말 것**: 모든 공급업체 동일 검사 기준
✅ **권장**: ME61 결과를 참고해 Quality Level(QDL2) 또는 Quality Info Record(QI02)로 조정. 기준 점수는 회사가 정함

## S/4 HANA 신기능

- 검사유형과 자재별 설정 방식은 ECC와 같음
- SAP Fiori "Record Inspection Results" 앱으로 결과 입력 가능
- 새 기능은 릴리즈별 What's New에서 확인

## 다음 단계
- 검사계획 상세 구성 (QP01) — `inspection-plan.md` 참조
- 사용결정 규칙 정의 — `usage-decision.md` 참조
- 공급업체 평가 및 RCA — Advanced Topic
