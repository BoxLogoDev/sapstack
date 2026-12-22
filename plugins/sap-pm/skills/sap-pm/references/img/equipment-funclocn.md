# 장비(Equipment) 및 기능위치(Functional Location) IMG 구성 가이드

## SPRO 경로

SPRO 'Plant Maintenance and Customer Service' 영역에서 아래 활동 제목을 검색합니다.

| 활동 제목 | T-code |
|----------|--------|
| Maintain Equiment Category (IMG 원문 철자) | OIET |
| Define Types of Technical Objects | |
| Create Structure Indicator for Reference Locations/Functional Locations | OIPK |
| Define Category of Functional Location | OIPT |
| Define Field Selection for the Equipment Master Record | |

마스터 생성은 IMG가 아니라 IE01(설비), IL01(기능위치)에서 합니다.

## 필수 선행 구성
- [ ] Maintenance Plant, Maintenance Planning Plant 정의와 할당
- [ ] Cost Centers 정의 (CO) — 장비 default cost center
- [ ] 보전 작업장(Work Center) 정의

## 구성 단계

### 1단계: 장비 카테고리 정의 (Equipment Categories)

**T-code: OIET**

- **설비 카테고리**: 1자리 코드. 표준 예: M (기계), P (생산 자원/도구), Q (시험·측정 장비)
- 카테고리는 번호범위, 뷰 프로파일, 사용자 상태, 변경 이력 관리 방식을 결정합니다
- 모터·펌프·압축기 같은 **세부 분류는 카테고리가 아니라 객체 유형(EQUI-EQART)** 으로 합니다 ('Define Types of Technical Objects')

**객체 유형 예시**:
- MOTOR — 모터
- COMPR — 공기압축기
- PUMP — 펌프류
- VALVE — 밸브
- HEATER — 가열 설비

### 2단계: 장비 마스터 생성 (Equipment Master)

**T-code: IE01** (생성), **IE02** (변경)

| 탭 | 필드 | 입력 값 (예시) | 비고 |
|----|------|--------|------|
| 초기 화면 | Equipment Category | `M` | OIET에서 정의 |
| General | Equipment Number | `10000123` | 자동 채번 권장 |
| | Description | `메인 프레스 모터` | 언어별 텍스트 |
| | Object Type | `MOTOR` | 세부 분류 |
| | Manufacturer / Manufacturer Serial Number | `제조사 A` / `SN12345` | |
| | Acquisition Value / Date | `50,000,000 KRW` / `2023-01-01` | 참고 정보, 감가상각과 무관 |
| Location | Maintenance Plant | `1000` | 회사코드가 여기서 결정됨 |
| Organization | Cost Center | `6500` | 오더 정산 규칙의 기본 수신자 |
| | Asset | `100000001` | FI-AA 연결 (선택) |
| | Planning Plant / Main Work Center | `1000` / `MECH` | |
| Structure | Functional Location | | 설치 위치 (선택) |

**필드 설명**:
- **Cost Center**: PM 오더의 정산 규칙에 제안됩니다
- **내용연수와 감가상각**: 설비 마스터가 아니라 자산 마스터(FI-AA)에서 관리합니다. 예방보전 주기 계산에도 쓰이지 않습니다
- 설비 번호와 자산 번호를 같게 맞출 필요는 없습니다. 자산 필드로 연결합니다

### 3단계: 기능위치 카테고리 (Functional Location Categories)

**IMG 활동**: 'Define Category of Functional Location' (OIPT)

카테고리는 1자리 코드이며 표준 예는 M(기술 시스템)입니다. 공장, 구역, 라인 같은 계층 단계는 카테고리가 아니라 **번호 구조(구조 지표)** 로 표현합니다.

### 4단계: 기능위치 Edit Mask 설정 (OIPK)

**T-code: OIPK** (Structure Indicator / Edit Mask)

구조 지표는 Edit Mask와 계층 단계(Hierarchy levels)로 이루어집니다. 상위 기능위치는 번호의 앞부분이 일치하는 기존 위치에서 자동으로 찾습니다.

**예시 마스크**:

```
Structure Indicator : ZPLNT
Edit Mask           : XXXX-XXX-XXX-XXX
Hierarchy Levels    :    1   2   3   4

1000              → 공장
1000-WLD          → 용접 구역
1000-WLD-L01      → 용접 1라인
1000-WLD-L01-S01  → 1번 스테이션
```

- X = 문자·숫자, N = 숫자만, A = 문자만
- 번호는 사용자가 입력합니다. 구간별 자동 채번 기능은 없습니다
- 사용을 시작한 구조 지표의 마스크는 뒤쪽 확장만 고려합니다

### 5단계: 기능위치 마스터 생성 (IL01)

**T-code: IL01** (신규: IL01, 변경: IL02)

| 필드 | 입력 값 (예시) | 설명 |
|------|--------|------|
| Structure Indicator | `ZPLNT` | 4단계에서 정의 |
| Functional Location | `1000-WLD-L01-S01` | Edit Mask 따름 |
| Description | `용접 1번 스테이션` | 언어별 텍스트 |
| Category | `M` | 3단계에서 정의 |
| Maintenance Plant | `1000` | 설비 소재 공장 |
| Superior FL | `1000-WLD-L01` | 번호 구조에서 자동 제안 |
| Asset | `100000001` | FI-AA 연결 (선택) |
| Cost Center | `6500` | 유지비 기본 수신자 |

### 6단계: 장비 ↔ 기능위치 할당 규칙

**T-code: IE02 또는 IL02**

| 할당 방식 | 사용 시나리오 | 예시 |
|---------|------------|------|
| **Equipment Only** | 이동식 장비, 다목적 기계 | 포크리프트, 용접기 |
| **Functional Location Only** | 건설, 인프라 (이동 불가) | 생산라인, 파이프 시스템 |
| **Both** (권장) | 고정 설비 + 부품 추적 필요 | 프레스기계 (기계=FL, 모터=Equipment) |

**권장 구조**:
```
기능위치 (FL): 1000-PRS-L01
├── 장비 1: 프레스 모터
├── 장비 2: 유압펌프
└── 장비 3: 센서
```

## 구성 검증

**T-code: IH06** (Functional Location List) 또는 **IH08** (Equipment List)

- 예상 결과: 생성된 FL 또는 Equipment 목록 확인
- 계층 구조 검증: 상위-하위 관계 정상 연결
- Cost Center 확인: 테스트 오더(IW31)의 정산 규칙에 제안되는지 확인
- IH08에서 Maintenance Plant, 설비 카테고리, 객체 유형으로 조회

## 주의사항

### 1. 장비 번호 표준화
❌ **하지 말 것**: 번호에 부서·라인 같은 의미를 넣기 (이동하면 의미가 틀려짐)
✅ **권장**: 자동 채번. 번호범위는 설비 카테고리별로 지정 (IMG 활동 'Define Number Ranges')

### 2. 기능위치 계층 깊이 제한
❌ **하지 말 것**: 비용·이력을 보지 않을 단계까지 계층을 나누기
✅ **권장**: 보고와 작업 지시에 필요한 단계까지만

### 3. 자산 마스터(Fixed Assets) 동기화
❌ **하지 말 것**: 같은 설비를 PM과 FI-AA에서 연결 없이 관리
✅ **권장**: 설비 마스터의 Asset 필드로 연결

연결만으로 금액이 동기화되지는 않습니다. 자산 생성·변경 시 설비를 자동 생성·갱신하려면 FI-AA의 설비 동기화 설정이 필요합니다.

### 4. Maintenance Plant 오류
✅ **권장**: 공장마다 계획 조직이 있으면 두 값이 같고, 중앙 보전 조직이면 여러 Maintenance Plant를 하나의 Planning Plant에 할당합니다

**설정**: IMG 활동 'Maintain maintenance planning plant', 'Assign maintenance planning plant to maintenance plant'

### 5. Cost Center 누락
Cost Center가 없어도 오더는 만들 수 있지만, 정산 규칙이 제안되지 않아 릴리스·TECO나 정산(KO88)에서 막힐 수 있습니다.
✅ **권장**: IE02에서 Cost Center를 채우고, IH08 목록에서 빈 값을 정기 점검

### 6. 한국 현장 특수성
- **다국어**: Description은 한국어와 영어를 언어별로 유지
- **설치일**: Start-up date(INBDT)는 실제 가동 시작일 기준. 감가상각 시작일은 자산 마스터에서 별도 관리

## 실습 시나리오 (한국 자동차 부품사)

### 상황
- Plant: 1000
- 생산 라인: 3개 (프레스, 용접, 팔레타이징)
- 각 라인당 핵심 장비: 5개

### 구성 순서

1. **자산 마스터 생성** (FI → AS01)
   - Asset 100000001: 프레스 라인 (예시 금액 500M KRW)
   - Asset 100000002: 용접 로봇 (예시 금액 300M KRW)

2. **기능위치 생성** (PM → IL01)
   ```
   1000-PRS
   ├── 1000-PRS-L01
   ├── 1000-PRS-L02
   └── 1000-PRS-L03
   ```

3. **장비 생성** (PM → IE01): 라인별 모터와 유압펌프, 자동 채번

4. **할당 검증** (IH06, IH08)
   ```
   1000-PRS-L01
   ├── 프레스 모터 (Cost Center: 6500, Asset: 100000001)
   └── 유압펌프 (Cost Center: 6500)
   ```

## 확장 기능

### 다중 레벨 BOM (Bill of Materials)
**T-code: IB01** (Create Equipment BOM)

프레스 기계 BOM:
```
Equipment: MOT-PRESS-01 (Header)
├── Component: MOTOR-3KW (수량: 1)
├── Component: BEARING (수량: 4)
├── Component: OIL-FILTER (수량: 1)
└── Component: HOSE-ASSEMBLY (수량: 2)

→ 오더에서 부품 선택(구조 목록)에 사용. BOM 자체는 구매를 만들지 않으며, 오더에 넣은 부품이 예약이나 구매요청이 됨
```

### Measuring Points (측정점)
**T-code: IK01** (Create Measuring Point)

진동 모니터링:
```
Equipment: MOT-PRESS-01
├── Measuring Point: VIBRATION-X (수평 진동)
├── Measuring Point: VIBRATION-Y (수직 진동)
└── Measuring Point: TEMPERATURE (온도)

→ 측정값 기록(IK11). 누적값은 카운터로 만들어야 카운터 기반 보전계획에 사용 가능
```

## S/4 HANA 신기능

- IE01/IL01은 그대로 사용하며, 설비·기능위치 조회용 Fiori 앱이 추가됨
- 상태 모니터링과 예측 보전은 별도 제품 (SAP Asset Performance Management)
- 모바일은 SAP Service and Asset Manager (별도 라이선스)

## 다음 단계
- 보전전략 정의 (IP11) — `preventive-maintenance.md` 참조
- 보전계획 및 일정 구성 (IP41/IP42, IP10)
- 보전 오더유형 정의 (PM01, PM02)
