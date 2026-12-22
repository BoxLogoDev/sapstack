# 창고 구조(Warehouse Structure) IMG 구성 가이드

## SPRO 경로
```
SPRO → Logistics Execution → Warehouse Management
├── 마스터 데이터 영역
│   ├── Warehouse Number (Enterprise Structure → Definition)
│   ├── OMM7 — Define Storage Type
│   ├── Define Storage Sections
│   └── LS01N / LS10 — Create / Generate Storage Bins
└── 플랜트·저장위치 → 창고번호 할당 (Enterprise Structure → Assignment)
```

## 구성 단계

### 1단계: 창고 정의 (SPRO)

**경로: SPRO → Enterprise Structure → Definition → Logistics Execution → 창고번호 정의**

```
Warehouse: 100
├── Description: Main Warehouse (메인 창고)
├── Storage Type 001: Fixed Bin Shelf (고정 빈 선반)
├── Storage Type 002: Open Area (개방 영역)
├── Storage Type 902: GR Area (입고 임시 영역)
├── Storage Type 916: Shipping Area Deliveries (출하 임시 영역)
└── Storage Type 999: Differences (차이 임시 영역)
```

**필드**:
- Warehouse Number = `100`
- Description = `메인 창고`
- Plant/Storage Location 연결은 창고번호 필드가 아니라 별도 할당 (테이블 T320, 아래 주의사항 2 참조)

### 2단계: 저장소 유형 (OMM7)

**T-code: OMM7** (Storage Type Maintenance)

| Storage Type | 설명 | 용도 |
|-------------|------|------|
| 001 | Fixed Bin Shelf | 자동/반자동 창고 (좌표계 관리) |
| 002 | Open Bulk Storage | 대형 자재 적재 (좌표 자유) |
| 902 | GR area (interim) | GR 후 임시 보관 |
| 916 | Shipping area deliveries (interim) | 납품 출고 대기 |
| 999 | Differences (interim) | TO 확인·실사 차이 |

저장유형 번호는 예시이며, 9로 시작하는 유형이 임시(interim) 영역입니다.

**설정** (각 ST별 예시):
```
Storage Type 001:
├── Name: Shelving System
├── 적치 전략: F (Fixed Bin)
└── 불출 전략: P (Fixed Bin)

Storage Type 002:
├── Name: Bulk Storage
├── 적치 전략: C (Open Storage)
└── 혼합 보관: 허용 여부 지정
```

### 3단계: 보관 섹션 (SPRO)

**경로: SPRO → Logistics Execution → Warehouse Management → Master Data에서 저장 섹션 정의** (테이블 T302)

```
Storage Type 001 내 섹션 분류:

Section A: Raw Materials (원재료)
├── Shelves: 01~05 (5단)
├── Bins per Shelf: 10 개
└── Total Bins: 50개

Section B: Work-in-Progress (반제품)
├── Shelves: 06~10
└── Total Bins: 50개

Section C: Finished Goods (완제품)
├── Shelves: 11~15
└── Total Bins: 50개
```

### 4단계: 보관 위치(Bin) 생성 (LS01N)

**T-code: LS01N** (Create Bin)

```
Warehouse 100 의 모든 Bin 생성:

Naming Convention (이름 규칙):
Format: ROW-RACK-SHELF (빈 번호는 최대 10자, 창고·저장유형·섹션은 별도 필드)
예: 01-02-03

Bin 예시:
├── 01-01-01 (Warehouse 100, ST 001, Section A, Row 1, Rack 1, Shelf 1)
├── 01-01-02
└── ... (총 1000개 이상 가능)

Bin 속성:
├── Storage Type: 001
├── Storage Section: A
├── Storage Bin Type: 빈 크기 유형 (선택)
├── 차단: 적치 차단 / 불출 차단 (LAGP-SKZUE / SKZUA)
└── Capacity (선택): 최대 중량 500 kg, 용량 단위
```

**자동 생성 (권장)**: T-code **LS10** (Generate Storage Bins)
```
SPRO에서 빈 구조(Storage Bin Structure) 정의
→ 템플릿, 시작값, 종료값, 증가값 지정

LS10 실행 → 01-01-01, 01-01-02, ... 일괄 생성
     (Warehouse + Storage Type별로 구조 정의)
```

## 구성 검증

**T-code: LX03** (Bin Status Report, 단건은 LS03N)

```
Warehouse: 100
Storage Type: 001
Storage Section: A
└─→ Display: 모든 Bin 목록 확인 ✅
```

## 주의사항

### 1. Bin 용량 미설정
❌ **하지 말 것**: Bin Capacity 미정의
✅ **권장**: 용량 점검을 쓰는 저장유형은 최대 중량이나 용량을 지정

### 2. Plant-Warehouse 미할당
❌ **하지 말 것**: Warehouse 생성만 하고 Plant와 미연계
✅ **권장**: SPRO → Enterprise Structure → Assignment → Logistics Execution에서 할당 필수

**설정**:
```
Plant 1000 + Storage Location 0001 → Warehouse 100 지정 (T320)
```

### 3. 저장 구조 혼란
빈 번호는 저장유형 안에서만 고유하면 됩니다. 현장 라벨만 보고도 구분되도록
✅ **권장**: ST별 번호 구간 분리 (001: 01~99, 002: 100~199)

## S/4 EWM 전환 가이드

WM → EWM 마이그레이션 시:
1. Warehouse Number → EWM Warehouse Number (EWM 쪽에서 별도 정의 후 ERP 창고번호와 연결)
2. Storage Type / Section / Bin → 같은 개념, EWM Customizing과 빈 마스터로 다시 생성
3. 적치·피킹 순서를 위한 Activity Area와 빈 정렬(bin sorting) 추가 설계
4. Transfer Order → Warehouse Task + Warehouse Order

**권장**: ECC WM 사용 중이면 조속히 EWM으로 전환 계획
