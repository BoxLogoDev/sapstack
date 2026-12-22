# PM (Plant Maintenance) IMG 트리 가이드

## 개요
SAP PM 모듈의 IMG(Implementation Guide) 트리는 설비 및 보전 전략 구성의 기초입니다. 이 가이드는 ECC와 S/4 HANA 환경에서의 표준 구성 경로를 제시합니다.

## SPRO 경로 트리

아래는 구성 영역 요약입니다. 노드 이름은 릴리스마다 다르므로 활동 제목으로 검색합니다. IP41, IA01, IE01 같은 마스터 데이터 생성은 IMG가 아니라 응용 메뉴에서 합니다.

```
SPRO (IMG) → Plant Maintenance and Customer Service
├── 마스터 데이터 (설비, 기능위치, 측정점, 작업목록, 보전계획)
│   ├── Maintain Equiment Category (OIET, 제목 철자는 IMG 원문)
│   ├── Define Category of Functional Location (OIPT)
│   ├── Create Structure Indicator for Reference Locations/Functional Locations (OIPK)
│   ├── Define Measuring Point Categories
│   ├── Define Serial Number Profiles (OIS2)
│   ├── Configure Maintenance Strategies (IP11)
│   ├── Set Maintenance Plan Categories
│   └── Define Number Ranges for Maintenance Plans
├── 통보
│   ├── Define Notification Types (OQN0): M1 보전요청, M2 고장보고, M3 활동보고
│   ├── Maintain Catalogs (QS41), Define Catalog Profile (OQN6)
│   ├── Assign Notification Types to Order Types
│   └── Define Partner Determination Procedure and Partner Function
├── 오더
│   ├── Configure Order Types (OIOA)
│   ├── Configure Number Ranges (OION)
│   ├── Assign Order Types to Maintenance Plants (OIOD)
│   ├── Maintain Settlement Profiles (OKO7, 정산 실행은 KO88)
│   ├── Assign Costing Parameters and Results Analysis Keys
│   └── Define Status Profile (BS02)
└── 확인·정보시스템
    ├── Define Control Parameters for Completion Confirmations
    └── Set List Editing … (목록 변형)
```

## 모듈별 구성 순서 (권장)

### 1단계: 마스터 데이터 기초
- 장비 카테고리 정의 (OIET)
- 기능위치 카테고리 정의 (SPRO → 기능위치 카테고리)
- 부서 조직도 (Maintenance Plant, Maintenance Planning Plant)

### 2단계: 계획 및 전략
- 보전전략 정의 (IP11, 조회 IP12, 패키지 순서 IP13)
- 보전계획 카테고리 및 스케줄링 파라미터

### 3단계: 오더 및 통보
- 오더유형 정의 (OIOA, 코드와 의미는 고객 설정)
- 통보유형 정의 및 카탈로그

### 4단계: 원가 및 통합
- 설비·기능위치의 원가센터 지정
- 정산 프로파일과 정산 규칙 설정

## ECC vs S/4 HANA 차이점

| 구성 요소 | ECC 6.0 | S/4 HANA 2020+ |
|---------|---------|----------------|
| 장비 마스터 | T-code: IE01 | T-code: IE01 (동일) |
| 기능위치 | T-code: IL01 | T-code: IL01 (동일) |
| 보전계획 | IP41, IP42 | IP41, IP42 (동일) |
| 오더 정산 | KO88 / KO8G | KO88 / KO8G (동일, 비용 전기는 ACDOCA) |
| 예측보전 | 별도 제품 | 별도 제품 (SAP Asset Performance Management) |
| 보고서 | IW39, MCI0 | IW39 유지, MCI0는 LIS 기반으로 목표 아키텍처 아님, Fiori 앱 추가 |

## 통합 포인트 (Interface Points)

### MM (자재관리) 통합
- 재고 부품: 오더 구성부품 → 예약(RESB) → 출고 261
- 비재고 부품·외부 작업: 오더에서 구매요청 자동 생성

### FI (재무) 통합
- 설비 마스터에 고정자산 연결 (조직 데이터)
- 자본적 지출은 투자 오더·AuC로 정산 (감가상각은 FI-AA가 계산)

### CO (원가관리) 통합
- 보전오더 원가 계산
- 원가센터별 보전비 분석

### PP (생산) 통합
- 작업장·설비 정지 시간을 생산능력 계획에 반영
- PP 작업장과 PM 설비 연결

## 필수 컨설턴트 스킬

1. **설비 관리 업무 지식** (Industry Knowledge)
2. **SAP 표준 IMG 이해**
3. **원가관리 기본지식** (Costing, Cost Centers)
4. **간단한 ABAP 지식** (Status Management, Custom Reports)

## 추가 리소스

- **SAP Help Portal**: help.sap.com → PM Module Documentation
- **T-code IP19**: Maintenance Scheduling Overview (전체 계획 일정 그래픽 조회)
- **T-code IW39**: Display PM Orders (보전오더 조회)
