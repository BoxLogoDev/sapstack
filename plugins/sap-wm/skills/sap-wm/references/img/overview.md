# WM (Warehouse Management) IMG 트리 가이드

## 개요
WM 모듈은 **ECC 표준 창고 관리**입니다. S/4HANA에서는 호환 범위로만 제공됐고 목표 아키텍처는 EWM입니다 (사용권 기한은 `../../SKILL.md` 10장).

## SPRO 경로 트리

```
SPRO → Logistics Execution → Warehouse Management
├── 마스터 데이터
│   ├── Define Control Parameters for Warehouse Number
│   ├── Define Storage Type (OMM7)
│   ├── Define Storage Sections
│   ├── Define Storage Bin Types
│   └── Define Storage Type Indicators
├── 전략
│   ├── Activate Storage Type Search (OMLY)
│   ├── 적치: Define Strategy for Fixed Bins / Open Storage / Empty Storage Bin / Bulk Storage …
│   └── 불출: Define FIFO Strategy (OMLQ), Define LIFO Strategy (OMLS) …
├── 이동과 인터페이스
│   └── Define Movement Types (OMLJ, 재고관리 연결은 OMLR)
└── 실사: Define Default Values (OMLK)
```

위 트리는 영역 요약입니다. 정확한 위치는 SPRO에서 활동 제목으로 검색합니다.

## 핵심 기능

| 업무 | T-code | 설명 |
|------|--------|------|
| 창고 정의 | SPRO | Enterprise Structure → Definition → Logistics Execution에서 Warehouse Number 정의 |
| 보관위치 생성 | LS01N / LS10 | Storage Bin 개별 생성 / 일괄 생성 |
| 이동요청(TR) 생성 | LB01 | Transfer Requirement 생성 |
| 이동오더(TO) 생성 | LT01 / LT04 | 수동 생성 / TR 기준 생성 |
| 입고 처리 | MIGO | Goods Receipt + WM 통합 |
| 출고 처리 | LT03 → VL02N | 납품 기준 피킹 TO → Goods Issue |
| 재고 조회 | LX02 | 빈 단위 WM 재고 목록 (저장위치 단위 MM 재고는 MB52) |

## 창고 구조

```
Plant (1000)
└─→ Warehouse Number (100, 예시)
    ├── Storage Type 001 (고정 빈)
    ├── Storage Type 002 (개방 영역)
    ├── Storage Type 902 (입고 임시 영역)
    ├── Storage Type 916 (납품 출하 임시 영역)
    └── Storage Type 999 (차이 임시 영역)

각 Storage Type → Storage Section → Storage Bin
예: 저장유형 001 + 섹션 A01 + 빈 01-02-03 (각각 별도 필드)
```

## ECC vs S/4 HANA

| 기능 | ECC WM | S/4 EWM |
|------|--------|---------|
| 작업 문서 | Transfer Order (LT01, LT04 등 수동 또는 자동) | Warehouse Task, Warehouse Order로 묶음 |
| 출고 묶음 처리 | 그룹·웨이브 피킹 | Wave Management |
| 바코드 | RF 지원 (LM00) | RF 프레임워크 (/SCWM/RFUI) |
| 자원 관리 | 별도 컴포넌트 (LE-TRM) | 기본 포함 |
| 자동 설비 연동 | 인터페이스 | MFS (Material Flow System) |

## 필수 설정

- [ ] Warehouse Number 정의 (SPRO)
- [ ] Storage Type 정의 (OMM7)
- [ ] Storage Bin 생성 (LS01N)
- [ ] Putaway/Picking Strategy 설정
- [ ] 플랜트·저장위치 → 창고번호 할당 (T320)
- [ ] 자재 마스터 WM 뷰

## S/4 권장

WM은 ECC 환경에서만 권장. S/4라면 **EWM** 또는 Stock Room Management 사용.

## 다음 단계
- 창고 구조 상세 — `warehouse-structure.md` 참조
- 이동유형 및 전략 — `movement-type-and-strategy.md`, `putaway-picking-strategy.md` 참조
