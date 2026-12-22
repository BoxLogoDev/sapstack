# QM (Quality Management) IMG 트리 가이드

## 개요
QM 모듈은 제품/서비스 품질 관리의 전 영역을 다룹니다. 입고검사(IQC), 공정검사(PQC), 출하검사(OQC)부터 품질통보(Quality Notification), 공급업체 평가(Supplier Rating)까지 포괄합니다.

## SPRO 경로 트리

실제 노드 이름은 릴리즈마다 다르므로 SPRO에서 활동 제목으로 검색합니다. 아래는 영역별 주요 활동과 관련 마스터 데이터 T-code입니다.

```
SPRO → Quality Management (영역별 활동)
├── Quality Inspection
│   ├── Maintain Inspection Types (검사유형)
│   ├── Define Default Values for Inspection Type
│   ├── Maintain Inspection Lot Origins and Assign Inspection Types
│   ├── Maintain Catalogs for Usage Decisions
│   ├── Plan Automatic Usage Decision
│   └── Define Quality Score Procedure
├── Quality Control
│   └── Define Control Chart Type
└── Quality Notifications
    ├── Define Notification Types
    ├── Catalogs and Catalog Profiles for Notification Type
    └── Define Partner Determination Procedures

마스터 데이터 (SPRO가 아니라 T-code에서 관리)
├── 자재마스터 QM 뷰 — MM02, 일괄 QA08
├── 검사계획 — QP01 / QP02 / QP03
├── 마스터 검사특성 — QS21
├── Sampling procedure — QDV1 / QDV2
├── Dynamic modification rule — QDR1
├── 코드·selected set — QS41 / QS51
└── Quality info record — QI01
```

**주요 검사유형**: 01 구매 입고, 02 출고, 03 생산오더 공정, 04 생산 입고, 05 기타 입고, 06 고객 반품, 08 재고 이전, 09 정기 재검사, 10/11/12 납품(출하), 13 공정오더, 14 설비보전, 15 물리 샘플, 89 기타

## 핵심 기능 및 T-code 매핑

| 업무 | T-code | 설명 |
|------|--------|------|
| 검사계획 생성 | QP01 | 자재별 검사계획 (구매·완제품용, 공정검사는 Routing에 검사특성 지정) |
| 검사계획 변경 | QP02 | 기존 검사계획 수정 |
| 검사로트 생성 | QA01 | 수동 생성 (특수 검사) |
| 검사로트 조회 | QA33 | GR(입고) / PP(생산오더)에서 자동 생성된 로트 조회 |
| 샘플링 절차 정의 | QDV1, QDV2 | AQL 기반 샘플 크기 결정 |
| 검사결과 입력 | QE01, QE51N | 합격/불합격 기록 |
| 사용결정 | QA11 | 합격/불합격 판정 |
| 품질통보 | QM01 | 클레임/불량 신고 |
| 공급업체 평가 | ME61 | Maintain Vendor Evaluation |
| 검사 통계 | MCXA | QMIS Material Analysis |

## 검사 프로세스 플로우

```
Incoming Inspection (수입검사, type 01):
입고(GR, MIGO)
└─→ 자동 검사로트 생성 (조회: QA33)
    ├── Inspection Plan: QP01로 생성한 자재별 검사계획
    └─→ 품질검사재고(Quality inspection stock)
└─→ 검사 실행: QE01 / QE51N
    └─→ 특성별 결과 기록
└─→ 사용결정: QA11
    ├── 합격: Unrestricted-use stock으로 전기
    ├── 불합격: Blocked stock / 폐기 / 반품
    └─→ quality score는 ME63 실행 시 공급업체 평가에 반영

In-Process Inspection (공정검사, type 03):
생산오더 릴리즈
└─→ 자동 검사로트 생성 (조회: QA33)
    └── Routing의 검사특성 (CA01/CA02)
└─→ 공정 중 결과 기록: QE01 / QE11
└─→ 사용결정: QA11
    └── 불합격 시 스크랩·재작업은 PP에서 별도 처리

생산 입고 검사 (type 04):
생산오더 GR (이동유형 101)
└─→ 자동 검사로트 → 결과 기록 → 사용결정 → 재고 전기

출하검사 (type 10 / 11 / 12):
SD 납품 생성
└─→ 검사로트 생성 (customer 관련 설정에 따라)
└─→ 사용결정: QA11
    └─→ UD 전 출고(PGI) 허용 여부는 설정에서 결정
```

## 샘플링 전략 (AQL — Acceptable Quality Level)

AQL이 작을수록 합격 기준이 엄격합니다. 값은 고객 요구사항과 결함 중요도(치명/중/경)별로 정하며 업종별 고정값은 없습니다.

아래는 ISO 2859-1 일반검사수준 II, 보통검사, 1회 샘플링의 예입니다 (n = 샘플 크기, Ac = 합격판정개수).

| 로트 크기 | AQL 0.65 | AQL 1.0 | AQL 2.5 |
|-----|------|---------|-------------|
| 501–1,200 | n=80, Ac 1 | n=80, Ac 2 | n=80, Ac 5 |
| 1,201–3,200 | n=125, Ac 2 | n=125, Ac 3 | n=125, Ac 7 |
| 3,201–10,000 | n=200, Ac 3 | n=200, Ac 5 | n=200, Ac 10 |

**SAP 설정** (QDV1):
- Sampling procedure에 sampling scheme과 AQL을 지정하면 로트 크기에 따라 샘플 크기가 결정됩니다

## ECC vs S/4 HANA

| 구성 요소 | ECC 6.0 | S/4 HANA |
|---------|---------|---------|
| 검사로트 | QA32, QA33 | QA32, QA33 (동일) |
| 샘플링 | QDV1 | 동일 |
| 동적 수정 | QDR1 | 동일 |
| 분석 | QMIS (MCXA 등) | QM Analytics Fiori 앱이 후속 (QMIS는 compatibility scope) |
| 모바일 | 제한적 | Fiori "Record Inspection Results" |

## 통합 포인트

### MM (자재관리) 통합

- 입고(GR) → 자동 검사로트 생성
- 검사 quality score → 공급업체 평가 (ME63 실행)

### PP (생산) 통합

- 생산오더 릴리즈 → 공정검사 로트(type 03) 생성
- 생산 입고 → type 04 로트 생성
- 재작업 오더는 자동 생성되지 않으며 PP에서 별도로 생성

### SD (판매) 통합

- 납품 생성 → 출하검사 로트(type 10/11/12)
- 고객 반품 입고 → 검사로트(type 06), 클레임은 통보 Q1

### FI (재무) 통합

- 품질검사재고 → 사용가능/차단재고 이동은 금액 전기 없음
- 폐기(scrap) 전기 → 스크랩 비용 전표 발생
- 공급업체 클레임 → MIRO credit memo

## 필수 설정 체크리스트

- [ ] Inspection Type 정의 (01, 03, 04, 출하검사 사용 시 10/11/12)
- [ ] Inspection Plan 생성 (QP01)
- [ ] Sampling Procedure 설정 (QDV1)
- [ ] Dynamic Modification Rule (QDR1)
- [ ] Defect Catalog (결함코드)
- [ ] UD 코드와 재고 전기 제안 (QS51)
- [ ] 공급업체 평가 자동 subcriteria 계산 주기 (ME63)
- [ ] 필요한 경우 통보 workflow, UD follow-up action

## 다음 단계
- 검사유형 상세 구성 — `inspection-type.md` 참조
- 검사계획 및 샘플링 — `inspection-plan.md` 참조
- 사용결정 규칙 — `usage-decision.md` 참조
