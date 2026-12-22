# 품질통보유형(Quality Notification Type) IMG 구성 가이드

## SPRO 경로
```
SPRO → Quality Management → Quality Notifications (활동 제목으로 검색)
├── Define Notification Types (통보유형)
├── Catalogs and Catalog Profiles for Notification Type (카탈로그)
├── Define Partner Determination Procedures (파트너결정)
└── Define Shop Papers, Forms, Print Programs (출력물)

코드 마스터: QS41 (Code Groups and Codes)
```

## 필수 선행 구성
- [ ] Inspection Types 정의 완료
- [ ] 결함·원인·조치 코드 체계 합의
- [ ] 담당 부서와 파트너 역할 정의
- [ ] 필요한 경우 workflow와 user status 설계

## 구성 단계

### 1단계: 품질통보유형 정의 (OQN0)

**T-code: OQN0** (Maintain Notification Types) — 통보 생성은 QM01

통보번호는 번호범위에서 숫자로 채번됩니다. 유형 코드가 번호 앞에 붙지 않습니다.

#### Q1 — 고객클레임 (Customer Complaint)

| 항목 | 내용 |
|------|------|
| Notification Type | `Q1` |
| 참조 | Customer, sales order, delivery, material, batch |
| 주요 파트너 | Sold-to party, 담당자 |

**Q1 프로세스**:
```
Customer Complaint (고객 불만)
└─→ QM01 (Q1)
    ├── Customer, Material, Delivery/Batch
    ├── Issue: "베어링에서 소음 발생"
    ├── Item: defect code
    └── Required end date
└─→ 원인 분석 (cause), 즉시 조치와 시정 조치 (task)
└─→ 동일 batch 영향 범위 확인
```

#### Q2 — 공급업체불량 (Supplier Issue)

| 항목 | 내용 |
|------|------|
| Notification Type | `Q2` (Complaint against vendor) |
| 참조 | Vendor, purchase order, material document, inspection lot |
| 주요 파트너 | Vendor, 구매 담당자 |

**Q2 프로세스**:
```
수입검사(type 01) 불합격
└─→ defect 기록에서 생성하거나 QM01 (Q2)
    ├── Vendor, PO, 불량 수량
    └── Defect code
└─→ 공급업체에 시정조치 요구 (task + 출력물)
└─→ 반품(122) 또는 credit memo와 연계
```

#### Q3 — 내부불량 (Internal Defect)

| 항목 | 내용 |
|------|------|
| Notification Type | `Q3` (Internal problem report) |
| 참조 | Material, production order, work center, inspection lot |
| 주요 파트너 | 책임 부서, 담당자 |

**Q3 프로세스**:
```
공정검사(type 03) 또는 생산 입고 검사(type 04)에서 결함 발견
└─→ defect 기록에서 생성하거나 QM01 (Q3)
└─→ 원인 분석 → 시정 조치 task → 효과 확인
└─→ 재작업·폐기는 PP/MM에서 처리
```

### 2단계: 결함 카탈로그 (Defect Code)

**T-code: QS41** — catalog type `9` (Defects). Code group은 최대 8자, code는 최대 4자입니다.

아래는 회사 정의 예시입니다.

#### Q1 고객클레임용 결함코드

| Code Group | Code | 설명 |
|------|------|------|
| CUST | 0010 | 소음·진동 |
| CUST | 0020 | 외관 손상 |
| CUST | 0030 | 기능 불량 |

#### Q2 공급업체불량용 결함코드

| Code Group | Code | 설명 |
|------|------|------|
| VEND | 0010 | 치수 불량 |
| VEND | 0020 | 재질 불일치 |
| VEND | 0030 | 포장·라벨 오류 |

#### Q3 내부불량용 결함코드

| Code Group | Code | 설명 |
|------|------|------|
| INT | 0010 | 가공 치수 불량 |
| INT | 0020 | 조립 오류 |
| INT | 0030 | 표면 결함 |

### 3단계: 원인 및 활동 코드

| Catalog type | 용도 | 저장 테이블 |
|------|------|------|
| `9` | Defects (결함) | QMFE |
| `5` | Causes (원인) | QMUR |
| `2` | Tasks (해야 할 조치) | QMSM |
| `8` | Activities (수행한 활동) | QMMA |

코드 그룹을 만든 뒤 catalog profile로 묶어 통보유형에 배정합니다.

### 4단계: 파트너결정 (Partner Determination)

**SPRO 활동**: Define Partner Determination Procedures

```
Partner determination procedure
├── 허용할 partner function (vendor, customer, 담당 부서, 담당자 등)
└── 통보유형에 procedure 배정
```
결함 심각도에 따라 담당자를 바꾸거나 메일을 보내는 기능은 workflow, response profile, 추가 개발로 구현합니다.

## 구성 검증

**T-code: QM01** 생성 → **QM02** 변경 → **QM11** 목록 조회

```
1. Q1/Q2/Q3 각각 생성 → 유형별 화면과 필수 필드 확인
2. 카탈로그 profile에 맞는 코드만 나오는지 확인
3. Task 생성 → release → complete
4. 통보 종료 → system status NOCO 확인
5. 수입검사 defect 기록 → 지정한 통보유형으로 생성되는지 확인
```

## 주의사항

### 1. 통보유형 활동코드 미정의
❌ **하지 말 것**: 결함 코드만 정의하고 원인·조치 코드는 자유 텍스트로 처리
✅ **권장**: 원인(5), task(2), activity(8) 코드까지 정의 → 집계 가능

### 2. SCAR 추적 부재 (Q2)
❌ **하지 말 것**: 공급업체 시정조치 요구를 메일로만 관리
✅ **권장**: Q2 통보의 task로 등록하고 planned finish로 회신 기한 관리

### 3. 고객 정보 노출
❌ **하지 말 것**: 통보 텍스트에 불필요한 개인정보 기재
✅ **권장**: 고객번호·전표 참조로 대체하고 조회 권한 제한

### 4. 한국 현장: 소송 위험 관리
❌ **하지 말 것**: 원인 확정 전에 책임을 단정하는 표현 기록
✅ **권장**: 확인된 사실과 추정을 구분해서 기록하고, 안전 관련 건은 법무·품질 책임자와 협의

### 5. 통보 해결 기한 미설정
❌ **하지 말 것**: Required end date 없이 생성
✅ **권장**: 우선순위별 기한을 회사 기준으로 정하고 QM11로 지연 건 점검

## S/4 HANA 신기능

- 통보유형, 카탈로그, 파트너결정 구조는 ECC와 같음
- 부적합 분석은 QM Analytics Fiori 앱(Nonconformance Analytics)에서 조회 가능

## 다음 단계
- 8D Report 작성 가이드 — Advanced
- 공급업체 평가 연계 — `usage-decision.md` 참조
