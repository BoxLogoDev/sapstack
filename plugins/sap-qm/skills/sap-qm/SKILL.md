---
name: sap-qm
description: >
  This skill handles SAP QM (품질관리) tasks including Inspection Lot (QA01/QA02/QA03), Inspection Plan (QP01/QP02/QP03), Results Recording (QE01/QE51N), Usage Decision (QA11/QA12/QA13), Quality Notification (QM01/QM02/QM03), Quality Certificate (QC01/QC21), Quality Info Record (QI01/QI02/QI03), and Stability Study.
  Use when user mentions QM, 품질관리, 품질검사, inspection lot, 검사로트, inspection plan, 검사계획, usage decision, 사용결정, quality notification, 품질통보, MIC, 검사특성, quality certificate, 인증서, sampling, 샘플링.
allowed-tools: Read, Grep
---

# SAP Quality Management (QM) Skill

## 1. Environment Intake Checklist

Before starting QM troubleshooting or configuration, collect:

- **SAP Release**: ECC 6.0 (SP number), S/4HANA 1909+, S/4HANA Cloud
- **Deployment**: On-premise (ECC/S/4 OP) | Private Cloud (RISE) | Public Cloud
- **QM Activation**: SPRO의 Quality Management 설정과 자재마스터 QM 뷰(검사유형 활성화) 완료 여부
- **Scope**: 구매(MM) 수입검사 | 생산(PP) 공정검사 | 판매(SD) 납품검사
- **Industry**: 제조업(일반) | 화학 | 제약(GMP) | 식품(HACCP) | 자동차(IATF 16949)
- **Quality Strategy**: 100% 검사 | Sampling plan (AQL-based) | Zero-inspection (trusted supplier)
- **Integration**: MM-QM 구매검사 | PP-QM 공정검사 | SD-QM 납품검사 | QM-PM 통지서 연동

**Skill will adapt all answers to user's specific SAP release, deployment, and industry context.**

---

## 2. Quality Planning (QP01/QP02/QP03, QS21/QS61, QDV1)

### 2.1 Inspection Plan Structure (검사계획)

**Transaction**: QP01 (Create), QP02 (Change), QP03 (Display)

**Logical hierarchy**:
```
Inspection Plan Header (PLKO)
├─ Group / Group counter (PLKO-PLNNR / PLKO-PLNAL), Task list type (PLKO-PLNTY) = Q
├─ Material + Plant assignment (MAPL-MATNR, MAPL-WERKS)
├─ Usage (PLKO-VERWE): 검사유형에 지정된 usage와 맞아야 로트에 계획이 배정됨
├─ Lot size from/to (PLKO-LOSVN / PLKO-LOSBS)
├─ Valid from (PLKO-DATUV)
└─ Status (PLKO-STATU): 1=Created, 2=Released for order, 3=Released for costing, 4=Released (general)
    └─ Inspection Operations (PLPO) — 검사 단계별
        ├─ Operation number (PLPO-VORNR): 0010, 0020, 0030...
        ├─ Inspection characteristics (PLMK) — 마스터 검사특성(QPMK) 참조 가능
        └─ Sampling Procedure (QDV1 reference) — 특성별 지정
```

**Key Tables**:
- `PLKO`: Plan header (status, usage, lot size range, validity)
- `MAPL`: Material ↔ plan assignment
- `PLPO`: Plan operations (Operation sequencing)
- `PLMK`: Inspection characteristics of the plan (QPMK reference)
- `QPMK`: Master Inspection Characteristics (검사특성 마스터)

**한국 현장 팁**: 자동차 부품은 Control Plan의 규격과 검사계획 특성의 상·하한, 목표값이 일치하는지 확인.

### 2.2 Master Inspection Characteristics (MIC) — QS21/QS61

**QS21 Transaction** (Create MIC):
- MIC Code (QPMK-MKMNR): 산도, 경도, 수분율, Tensile strength 등
- Type: Quantitative (수치) 또는 Qualitative (코드/합격·불합격) — control indicators(QPMK-STEUERKZ)와 함께 관리
- Unit of measure (QPMK-MASSEINHSW): mg/L, HV, %, ppm
- 특성별 sampling procedure, 결과 기록 방식 등은 control indicators와 검사계획에서 결정

**Specification** (정량 특성의 규격 — MIC 또는 검사계획 특성 PLMK에서 관리):
- LSL (Lower Spec Limit): TOLERANZUN
- Target: SOLLWERT
- USL (Upper Spec Limit): TOLERANZOB
- 자재별 기준값을 따로 관리하려면 QS61 (Material Specification) 사용

**예시** (제약 API 수분율, 수치는 예시):
```
MIC Code: MOISTURE
Type: Quantitative
Unit: %
Specification:
  LSL: 1.0%
  Target: 2.5%
  USL: 5.0%
Valuation: 측정값을 LSL/USL과 비교 (valuation mode에 따름)
```

### 2.3 Sampling Procedure Configuration (QDV1)

**Purpose**: 특성별 샘플 크기와 합부 판정 방식(valuation mode) 결정. ISO 2859-1 AQL 표는 sampling scheme으로 연결

**구성**:
- **Sampling type**: Fixed sample, 100% inspection, Percentage sample, Use sampling scheme
- **Sampling scheme** (QDP1): lot size·검사수준·검사엄격도·AQL별 샘플 크기와 Ac/Re 표
- **Single / Double sampling**: 1회 샘플로 판정하거나, 1차 결과가 애매하면 2차 샘플로 판정

**AQL Parameters**:
- AQL (Acceptance Quality Limit): 연속 로트에서 허용할 수 있는 최악의 공정 평균. 로트별 불량률 보증값이 아님
- Sample size code letter: 로트 크기와 검사수준으로 결정 (ISO 2859-1)
- Acceptance number (Ac): 이 수 이하면 합격
- Rejection number (Re): 이 수 이상이면 불합격

**등록 방법**: 마스터 데이터이므로 SPRO가 아니라 QDV1 (sampling procedure), QDP1 (sampling scheme)에서 생성

**Key Tables**: 
- QDSV: Sampling procedure
- QDPK / QDPP: Sampling scheme header / item

AQL 값은 고객 요구사항과 자사 품질 기준에서 정한다. 업종별 "표준값"은 없다.

### 2.4 Dynamic Modification Rules (QDR1)

**목적**: 이전 검사 결과에 따라 검사엄격도(inspection stage)를 조정하고 skip까지 허용

**Transition Rules** (ISO 2859-1의 전환 규칙):
- **Normal → Tightened**: 연속 5개 이하 로트 중 2개 불합격
- **Tightened → Normal**: 연속 5개 로트 합격
- **Normal → Reduced**: switching score 30 이상 + 생산 안정 + 책임자 승인
- **Reduced → Normal**: 로트 1개 불합격, 생산 불규칙 등

SAP의 dynamic modification rule은 단계(stage)별로 다음 단계로 넘어갈 합격 수와 불합격 수를 직접 정의한다. 위 규칙은 회사 기준에 맞게 옮겨야 하며, 현재 단계는 quality level(QDL3)에서 확인한다.

**생산 관점**: Tightened 진입 시 검사 부담이 늘거나 합격 기준이 엄격해짐 → 원인 파악 및 시정 필요

---

## 3. Quality Inspection — Inspection Lot & Results Recording

### 3.1 Inspection Lot Creation (QA01)

**Inspection types** (검사유형, QALS-ART) — 표준 번호:
- **01**: GR inspection for purchase order (구매 입고 검사)
- **02**: Goods issue inspection (출고 검사)
- **03**: In-process inspection for production order (생산 공정 검사)
- **04**: Final inspection at GR from production (생산 입고 검사)
- **05**: Inspection for other goods receipts (기타 입고)
- **06**: Customer returns (고객 반품) / **08**: Stock transfer (재고 이전)
- **09**: Recurring inspection of batches (정기 재검사)
- **10 / 11 / 12**: Delivery with order / without order / general (출하 검사)
- **13**: Process order (공정오더 공정 검사) / **14**: Plant maintenance / **15**: Physical samples / **89**: Other

**Automatic Creation Flow**:
```
Material Master (MM02) QM 뷰:
  Inspection setup에서 해당 검사유형 활성화 (QMAT-AKTIV)
    ↓
QM in procurement 사용 자재 (MARA-QMPUR):
  Quality Info Record (QI01)와 QM control key (MARC-SSQSS)로 공급 릴리즈 관리
    ↓
MIGO (GR posting):
  자동 → Inspection Lot 생성 (QALS), 설정에 따라 품질검사재고로 입고
    ↓
QA07 (Recurring inspection only):
  정기 재검사(Type 09) 로트는 QA07 (job 계획: QA05)로 생성 — GR 로트는 job 불필요
```

**Manual Creation** (QA01 T-code):
```
QA01 Screen:
├─ Material (QALS-MATNR), Plant (QALS-WERK)
├─ Inspection lot origin / type (QALS-HERKUNFT / QALS-ART) — 수동 생성 유형은 대개 89
├─ Lot size (QALS-LOSMENGE), UoM (QALS-MENGENEINH)
├─ Vendor (QALS-LIFNR) — 필요한 경우
├─ Inspection Plan: 자동 선택 (QALS-PLNNR / QALS-PLNAL)
└─ Lot number (QALS-PRUEFLOS): 번호범위에서 자동 부여
```

**Key Table**: QALS (Inspection Lot)

### 3.2 Physical Samples (QPR1/QPR2/QPR3)

**Sample Determination** (샘플 결정):
1. Inspection Plan 특성 → Sampling Procedure (QDV1)
2. 로트 크기 → Sample size 자동 계산
3. 실제 단위를 고르는 방법(순차, 무작위, n번째마다)은 검사 지침이나 sample-drawing procedure에 정의

**Physical Sample Recording** (QPR1 Transaction, 물리 샘플 관리 사용 시):
```
QPR1:
├─ Select reference (Inspection Lot 등)
├─ Physical sample type & quantity 입력
├─ 샘플 채취 정보 기록
└─ Print sample labels (for inspection lab)
```

**Key Tables**: QPRS (Physical sample), QASV (특성별 sample specification)

### 3.3 Results Recording (QE01/QE51N)

**QE01 Transaction** (Classic GUI):
```
QE01:
├─ Select Inspection Lot (QALS)
├─ Record per Characteristic:
│  ├─ Quantitative: 수치 입력 (예: 98.5 mg/L)
│  │  → 규격(LSL/USL)과 비교하여 valuation
│  └─ Qualitative: 코드 또는 Accept/Reject 선택
├─ Record Defects (optional):
│  ├─ Defect code group / code (QMFE-FEGRP / QMFE-FECOD)
│  └─ Number of defects (QMFE-ANZFEHLER)
└─ Save (QAMR, 필요 시 QASR·QASE에 기록)
```

**QE51N (Results Recording Worklist — SAP GUI)**:
- 여러 검사로트·특성을 worklist로 묶어 결과 입력
- 작업장, 자재, 검사로트 등으로 selection
- 모바일 입력이 필요하면 Fiori App "Record Inspection Results" 검토
- 검사기기 연동은 별도 interface 필요

**Result Evaluation**:
- 특성 단위: 특성을 valuate하고 close할 때 Accept/Reject 결정
- Lot-level judgment: 별도 UD (Usage Decision)에서 수행

**Key Tables**: 
- QAMV (Characteristic specifications — 로트에 복사된 특성 규격)
- QAMR (Characteristic results — 특성별 요약 결과)
- QASR (Sample results — 샘플별 결과)
- QASE (Single results — 개별 측정값)

### 3.4 Statistical Process Control (SPC) — 관리도

**SPC Configuration**: SPRO에서 'Define Control Chart Type' 활동 검색. 관리도 사용 여부는 검사계획 특성의 SPC criterion과 sampling procedure에서 지정하고, 조회는 QGC1(검사로트 기준)/QGC2(계획 특성 기준)

**Chart Types**:
- **X-bar & R / X-bar & s chart**: 정량 특성의 평균과 산포
- **p-chart**: Proportion defective (불량률 추적)
- **c-chart**: Defect count (결함 개수)

**판정 관점**:
- 관리한계(Control limit) 벗어남 → 특성 평가 결과와 관리도에서 확인. 통보 자동 생성은 표준 기본 동작이 아니므로 별도 설정 필요
- 추세(Run): 연속된 점이 center line 한쪽에 몰림 → 원인 조사 (Western Electric 규칙은 8점)
- 관리한계(공정 산포)와 규격한계(고객 요구)는 서로 다른 값

**생산 현장 활용**: 공정이 안정된 상태에서 공정능력(Cp/Cpk) 평가

---

## 4. Usage Decision (QA11/QA12/QA13)

### 4.1 UD Creation & Codes

**Transactions**:
- QA11: Record Usage Decision
- QA12: Change (with history)
- QA13: Display

**UD Codes**:
UD 코드는 catalog type 3의 selected set(플랜트별, QS51)에서 회사가 정의한다. 고정된 표준 코드 목록은 없다. 각 코드에는 valuation(QAVE-VBEWERTUNG: A=Accept, R=Reject), quality score, 재고 전기 제안, follow-up action을 연결할 수 있다.

회사 정의 예시:
- **A**: 합격 — valuation A, unrestricted-use stock 전기 제안
- **B**: 조건부 합격(특채) — valuation A, 사유 필수
- **R**: 불합격 — valuation R, blocked stock 전기 제안
- **S**: 공급사 반송 — valuation R, return delivery

**UD Creation Flow**:
```
QA11:
├─ Select Inspection Lot (QALS-PRUEFLOS)
├─ 특성 결과와 defect 확인 (required characteristic 미완료 시 정리 필요)
├─ UD code 선택
├─ Inspection lot stock 탭에서 수량별 재고 전기 (stock-relevant lot)
└─ Save (QAVE 테이블)
```

**Key Table**: QAVE (Usage Decision — VCODEGRP/VCODE/VBEWERTUNG)

### 4.2 Post-UD Actions (Follow-up Processing)

GR 전표는 MIGO에서 이미 전기된 상태다. UD는 **품질검사재고(MARD-INSME)를 다른 재고 유형으로 옮기는** 단계다.

**Accept → Stock Posting**:
```
Quality inspection stock
↓ 이동유형 321
Unrestricted-use stock (MARD-LABST)
↓
Next process (Production consume, Sales ship) can proceed
```

**Reject → Stock Management**:
```
QALS → QAVE (valuation R)
↓ 이동유형 350
Blocked stock (MARD-SPEME)
↓
Options:
├─ Scrap posting (검사재고 553, 차단재고 555)
├─ Return delivery to vendor (이동유형 122)
└─ Rework (사내 원인인 경우)
```

**조건부 처리가 필요한 경우**:
```
고객 확인 전에는 UD와 재고 전기를 보류 (품질검사재고 유지)
또는 회사 정의 UD 코드로 blocked stock에 보관
↓
승인 결과에 따라 재고 전기. 전기가 끝난 뒤 QA12로 코드만 바꿔도
이미 전기된 재고는 되돌아가지 않으므로 별도 이동 필요
```

**Quality Notification Trigger**:
```
불합격 시 통보 생성은 기본 자동이 아님:
  → Defects recording에서 notification 생성 (검사유형 설정에서 자동 활성화 가능)
  → 또는 UD code의 follow-up action
  → 또는 QM01 수동 생성
```

### 4.3 Partial Lot Acceptance (부분 합격)

**Scenario**: 100개 로트 → 98개 OK, 2개 불량

**QA11 Handling**:
```
QA11:
├─ Select QALS (Lot size=100)
├─ Inspection lot stock 탭
│  ├─ To unrestricted-use stock = 98
│  └─ To blocked stock = 2
├─ UD Code 선택
└─ Save
    ↓
재고 유형별로 자재전표 생성 (321: 98, 350: 2)
    ↓
결과: 98개만 사용 가능. GR 금액은 입고 시 100개로 이미 전기됨.
     재고 유형 간 이동은 금액 전기가 없고, 폐기(scrap)를 전기할 때 FI 전표 발생
```

**Key Field**: QALS-LMENGE01 (unrestricted-use), QALS-LMENGE02 (scrap), QALS-LMENGE03 (sample), QALS-LMENGE04 (blocked), QALS-LMENGE05 (reserves), QALS-LMENGE06 (다른 자재로 전기), QALS-LMENGE07 (공급업체 반품), QALS-LMENGE08/09 (기타)

### 4.4 Automatic UD Processing (QA10/QA17)

**Purpose**: 검사가 끝났고 조건을 충족한 로트의 UD를 자동으로 생성

**설정**: SPRO에서 'Plan Automatic Usage Decision' 활동 검색. 대상은 결과 기록이 끝나고 reject 특성이나 defect가 없는 로트이며, 불합격 로트를 자동으로 reject하지 않는다. 자동 UD에 쓸 code는 'Define Default Values for Inspection Type' 활동에서 검사유형별로 지정한다.

**QA10 실행** (주기 job 계획은 QA17):
```
QA10 Report:
├─ Selection: plant, inspection lot origin 등
├─ Execute → Background job
└─ Result: 조건을 충족한 로트에 UD 생성
```

**생산 관점**: 월마감 전 미결 검사로트를 줄이는 데 유용. 불합격·보류 로트는 QA32/QA33 worklist에서 개별 처리

---

## 5. Quality Notification (QM01/QM02/QM03)

### 5.1 Notification Structure & Types

**Transactions**:
- QM01: Create Notification
- QM02: Change
- QM03: Display

**Notification Types** (QMEL-QMART):
- **Q1**: Customer Complaint (고객 클레임)
- **Q2**: Complaint against Vendor (공급사 품질 불량)
- **Q3**: Internal Problem Report (내부 품질 문제)
- 그 밖의 유형은 회사 정의

**Typical Triggers**:
- 검사 중 defect 기록 → Q3 등 검사유형에 지정된 통보 유형
- Customer call → Manual create Q1
- 수입검사 불합격 → Q2

### 5.2 8D Methodology → SAP Fields

**8D 단계별 SAP 매핑** (한 가지 매핑 예):

| 8D Step | SAP Object | T-code | 설명 |
|---------|-----------|--------|------|
| D1. Team | Partner / task 담당자 (QMSM-PARNR) | QM01/QM02 | 담당자 지정 |
| D2. Problem | QMEL-QMTXT, long text, items (QMFE), 첨부 | QM01 | 문제 상세 기술 |
| D3. Containment | Immediate task (QMSM) | QM02 | 즉시 대응 기한 설정 |
| D4. Root Cause | Causes (QMUR-URGRP / QMUR-URCOD) + long text | QM02 | RCA 분석 결과 기록 |
| D5. Corrective Action 선정 | Corrective task (QMSM-MNGRP / QMSM-MNCOD) | QM02 | CA 태스크 생성 |
| D6. Implementation / Validation | Task status, activities (QMMA), 재검사 결과 | QM02, QE01 | 실행과 효과 확인 |
| D7. Prevention | Preventive task, 검사계획·Control Plan 개정 | QM02, QP02 | 재발 방지 |
| D8. Closure | System status NOCO (Notification completed) | QM02 | 통보 종료 |

### 5.3 Defect & Root Cause Entry (QMFE table)

**QM01 → Items / Causes**:
```
Item (QMFE):
├─ Defect code group / code (QMFE-FEGRP / QMFE-FECOD) — catalog type 9
├─ Object part (QMFE-OTGRP / QMFE-OTEIL)
├─ Item text (QMFE-FETXT): 추가 설명
└─ Number of defects (QMFE-ANZFEHLER)
    └─ Cause (QMUR) — item별 여러 건 가능
        ├─ Cause code group / code (QMUR-URGRP / QMUR-URCOD) — catalog type 5
        └─ Cause text (QMUR-URTXT)
```
코드는 QS41에서 회사가 정의한다. code group은 8자, code는 4자까지다.

**예시** (제약 변색 클레임):
```
Defect: 변색
Defects: 50
Direct cause: Storage temperature exceeded limit
Root cause: Warehouse A/C malfunction
```

### 5.4 Corrective Action Task Creation

**QM01 → Tasks / Activities**:
```
Task (QMSM) — 앞으로 할 일:
├─ Task code group / code (QMSM-MNGRP / QMSM-MNCOD) — catalog type 2
├─ Text (QMSM-MATXT): "Replace warehouse A/C unit"
├─ Responsible (QMSM-PARVW / QMSM-PARNR): Maintenance manager
├─ Planned start / finish (QMSM-PSTER / QMSM-PETER)
└─ System status: outstanding → released → completed → successful

Activity (QMMA) — 이미 한 일의 기록:
└─ Activity code group / code (QMMA-MNGRP / QMMA-MNCOD) — catalog type 8
```

**Task Monitoring**:
- 미완료 task가 남아 있는 통보 확인
- 증빙 문서 첨부
- 효과 확인 후 task를 completed로 처리하고 통보 종료

### 5.5 Integration with PM (Plant Maintenance)

**Cross-module Flow**:
```
QM Notification (Quality issue detected)
  └─ 원인이 설비인 경우
      ↓
PM notification 생성 (IW21, 예: M1 보전 요청 / M2 고장 보고)
      ↓
PM order (IW31, 통보 기준은 IW34)
      ↓
Maintenance execution, cost tracking
      ↓
Feedback: Equipment repaired → QM 통보의 task 완료 후 종료
```
QM 통보에서 PM 통보로 자동 전환되지 않는다. 연결은 업무 절차나 follow-up action으로 정한다.

**한국 현장**: 생산 일정(PP) ↔ 설비 정비(PM) ↔ 품질 이슈(QM) 동시 조정 필요

---

## 6. Quality Certificate (QC01/QC21)

### 6.1 Certificate Profile Configuration (QC01)

**QC01 Transaction** (Certificate profile 정의):
```
QC01:
├─ Certificate profile, type, version
├─ Form (SAPscript 표준 샘플 QM_QCERT_01을 복사해 사용)
├─ Characteristic: 어떤 특성을 어디서 가져올지 (검사로트, batch 등)
│  └─ 결과/규격의 origin과 표시 방식
└─ Release: 릴리즈된 profile만 사용됨
```
이어서 QC15로 profile을 자재 등에 배정한다. 고객 납품용은 certificate recipient와 output 설정도 필요하다.

**Key Tables**:
- QCVK: Certificate profile header
- QCVM: Certificate profile characteristics
- QCVV: Preliminary products

### 6.2 Certificate of Analysis (CoA) Content & Generation

**CoA 구성**:
```
Header Section:
├─ Company: 법인명, 주소
├─ Material: 제품명, 규격 코드
├─ Lot/Batch: 로트번호, 유효기간
└─ MFG Date, Expiry Date

Test Results Table:
├─ Characteristic (MIC code)
├─ Specification (LSL-Target-USL)
├─ Test result (실제 측정값)
├─ Unit of measure
├─ Status (Pass/Fail ✓/✗)
└─ Test date, Lab ID

Footer:
├─ Authorized signature block
├─ QA Manager stamp
├─ Archive reference
└─ QM lot number (추적용)
```

**Generation Methods**:

1. **Manual (QC21)**:
   ```
   QC21:
   ├─ Select inspection lot (QALS-PRUEFLOS)
   ├─ System retrieves characteristic results
   ├─ 출력 (print program RQCAAP01 + form)
   └─ 필요 시 archive 또는 고객 전송
   ```

2. **Delivery (QC20 or output)**:
   ```
   SD Delivery (Packing stage)
   ├─ 릴리즈된 certificate profile과 배정(QC15) 확인
   ├─ 출하 검사(type 10/11/12)를 쓰면 해당 로트의 UD 확인
   ├─ Certificate for delivery (QC20)
   └─ 자동 발행은 output condition 설정 (NACE)
   ```

**Key Tables**:
- QCVK / QCVM: Certificate profile
- NAST: output 처리 기록 (납품 성적서 발행 이력)

### 6.3 Outbound Certificate at Delivery (배송 인증서)

**Process Flow** (SD → QC20):
```
Sales Order (SO) → Delivery (Picking/Packing)
    ↓
출하 검사 로트 (Type 10/11/12, 사용 시) UD 합격 ?
    ↓ YES
Certificate for delivery (output 또는 QC20 수동)
    ↓
Generate CoA PDF → Archive + Email to customer
    ↓
Output message (Message configuration) — Packing note와 함께 첨부
    ↓
Customer receives: Packing note + CoA + Invoice
```

**Output Configuration** (NACE):
```
NACE T-code:
├─ Application: V2 (Shipping)
├─ Output type: LQCA (ship-to party), LQCB (sold-to party) 또는 custom
├─ Form: QM_QCERT_01을 복사한 회사 양식
├─ Dispatch time: 3=application 자체 transaction, 4=저장 즉시
├─ Medium: 1=Print, 2=Fax, 5=External send, 6=EDI
└─ Processing program: output type의 processing routine에서 확인 (발행 기록은 NAST 테이블)
```

**생산 관점**: 납품 직전 자동화로 수동 CoA 생성 일 감소

---

## 7. QM-MM Integration (구매/수입검사)

### 7.1 Quality Info Record (QI01/QI02/QI03)

**Purpose**: 공급사별, 자재별 공급 릴리즈와 품질 요구 관리 (자재의 QM in procurement 활성화가 전제)

**QI01 Create**:
```
QI01:
├─ Material (QINF-MATNR), Vendor (QINF-LIEFERANT), Plant (QINF-WERK)
├─ Release until (QINF-FREI_DAT)
├─ Released quantity (QINF-FREI_MNG) + 수량 관리 표시 (QINF-FREI_MGKZ)
├─ Block function / reason (QINF-SPERRFKT / QINF-SPERRGRUND)
├─ Vendor QM system / valid to (QINF-QSSYSFAM / QINF-QSSYSDAT)
├─ Quality assurance agreement (QINF-QVVORH)
└─ Inspection control, source inspection 관련 설정
```
성적서 요구는 자재마스터의 QM control key(MARC-SSQSS)와 certificate type(MARC-QZGTP)에서 관리한다.

**Key Table**: QINF (QM info record). 구매 정보레코드(ME11)의 EINA/EINE와는 다른 마스터

**예시** (신규 공급사 vs 우수 공급사):
```
Scenario 1: New supplier X
├─ Release: 기간 또는 수량 한정
├─ 검사: 모든 로트 검사 (normal)
└─ 성적서 요구

Scenario 2: Preferred supplier Y (IATF 16949 인증)
├─ Release: 기간 설정, 수량 제한 없음
└─ 검사: dynamic modification rule로 reduced 또는 skip
```

### 7.2 Vendor Evaluation (공급사 평가 — ME61)

**Scoring Model** (표준 main criteria):
- **Price**: 가격 수준과 추이
- **Quality**: 입고 검사, shop floor complaint, quality audit
- **Delivery**: 납기와 수량 신뢰도
- 서비스 등 추가 기준과 가중치는 구매조직별로 설정

**SAP Calculation**:
```
Quality 자동 subcriteria:
├─ Goods receipt: 입고 검사로트의 quality score 평균
│   (quality score는 UD code 등 설정된 절차로 산출)
├─ Shop floor complaints: 공급사 통보(Q2)와 부적합 비용
└─ Audit: audit 로트의 score
ME63으로 자동 subcriteria 재계산 → ME61에서 확인
```
합격 로트 비율(예: 19/20 = 95%)은 별도 KPI로 쓸 수 있지만 표준 점수 계산식과는 다르다.

**Impact on Sourcing**: 점수 구간별 조치(검사 강화, 발주 보류 등)는 회사 기준으로 정한다. ME61 점수가 검사엄격도를 자동으로 바꾸지는 않는다.

**Tables**: ELBK (header), ELBM (material-related item)

**한국 현장**: 고객사의 협력사 평가와 연동

### 7.3 Blocked Stock Management (차단 재고)

**Stock Categories** (after QM inspection):
- **Quality inspection stock (MARD-INSME)**: 검사 진행 중 또는 UD 재고 전기 대기
- **Blocked stock (MARD-SPEME)**: 불합격 → 폐기/반품 예정
- **Unrestricted-use stock (MARD-LABST)**: 사용 가능

**Return/Credit** (MIGO + MIRO):
```
Reject stock return:
├─ Usage decision (QA11) → stock posting (return delivery 또는 blocked)
├─ Return Delivery (이동유형 122)
├─ Vendor credit memo (MIRO posting, 송장이 이미 처리된 경우)
└─ Inventory: Reject qty → return to supplier
```

**Goods Movement**:
```
GR (Type 01 inspection):
├─ Initial: MIGO goods receipt 직후 → Quality inspection stock
├─ 불합격 → blocked stock 또는 return delivery
└─ 합격 → UD에서 unrestricted-use stock으로 전기
```

---

## 8. QM-PP Integration (생산/공정검사)

### 8.1 In-Process Inspection (공정 중 검사)

**Configuration** (PP Production Order):
```
Production Order:
├─ 자재마스터 QM 뷰: 검사유형 03 활성화 (process order는 13)
├─ Routing (CA01) operation에 inspection characteristics 등록
└─ Sample size: sampling procedure 기반 자동 계산
```

**Flow**:
```
Production order release
    ↓
QM Lot creation (Type 03) — order release 시 자동 생성
    ↓
Perform operation (manufacturing)
    ↓
Inspection: QE01/QE11 results recording
    ↓
UD creation (QA11)
```

**Impact**: 결과 미입력이나 불합격이 다음 공정 확정을 자동으로 막지는 않는다. 통제가 필요하면 confirmation 관련 메시지 설정이나 user status, 확장 개발로 별도 구현

### 8.2 Goods Receipt from Production (생산입고 검사)

**Scenario**: 생산 완료 후 완제품을 warehouse에 GR

**Inspection Lot** (Type 04):
```
GR for production order (이동유형 101):
├─ Auto-create Inspection Lot (Type 04)
├─ Inspection Plan (Material, Plant, usage)
├─ Sample size (sampling procedure)
└─ Stock: 설정에 따라 quality inspection stock
    ↓
    QE01 Results recording
    ↓
    QA11 UD creation
    ↓
    합격: unrestricted-use stock으로 전기
```

**Key Difference**: In-process (Type 03)는 오더 릴리즈 시 생성되고 재고와 무관하며, Type 04는 입고 시 생성되어 재고를 통제할 수 있다. 로트 생성 시점은 설정으로 조정 가능

### 8.3 Batch Determination with QM Results

**Integration** (Batch traceability):
```
Batch Master (MSC2N, 테이블 MCH1/MCHA):
├─ Batch characteristic (예: Tensile strength) — 분류 값(AUSP)
├─ UD 시 검사 결과를 batch characteristic으로 전송
│   (MIC가 classification characteristic과 연결된 경우)
└─ Batch search strategy가 특성 값으로 batch 선택
Batch where-used 이력은 CHVW
```

**Example**:
```
Customer order request: "High-strength material (Tensile > 500 MPa)"
    ↓
SAP batch determination:
├─ Search strategy의 selection class에 Tensile 조건 지정
├─ 조건에 맞는 batch 검색
└─ 납품 또는 오더에 batch 배정
```

**생산 관점**: 품질 등급화로 다양한 customer requirement 대응

---

## 9. ECC vs S/4HANA — Quality Management Differences

| 기능 | ECC 6.0 | S/4HANA (on-premise / private) | S/4HANA Cloud Public |
|------|---|---|---|
| **QM transactions** | QA01-QA13, QE01, QC01 (GUI) | 대부분 유지 + Fiori 앱 | Fiori 중심 |
| **Inspection Planning** | QP01-QP03 | QP01-QP03 유지 | Fiori 앱 |
| **Results Recording** | QE01, QE11, QE51N | 동일 + Fiori "Record Inspection Results" | Fiori 앱 |
| **Automatic UD** | QA10 / QA17 | QA10 / QA17 | Scheduled job |
| **SPC** | QGC1/QGC2 control charts | 동일 | Fiori 앱 |
| **분석** | QMIS (LIS 기반 MC* transaction) | QM Analytics Fiori 앱이 후속. QMIS는 compatibility scope | Embedded analytics |
| **Integration** | BAPI/IDoc | BAPI/IDoc + released API | Released API |

### Key S/4HANA Simplifications (단순화):
1. **QMIS**: LIS 기반 QMIS는 목표 아키텍처가 아니며 QM Analytics 앱(예: Inspection Lot Analytics, Nonconformance Analytics)으로 대체 (2023 Simplification List 34.1)
2. **중복 transaction 정리**: 같은 일을 하는 구형 QM transaction 일부 제거. 전환 전 릴리즈별 Simplification List에서 대상 확인 (2023 Simplification List 34.2)
3. **UD 단계는 그대로**: 검사로트 → 결과 기록 → UD 흐름은 ECC와 같음

---

## 10. Korean Industry & Regulatory Context

### 10.1 ISO 9001:2015 + IATF 16949 (자동차 심사 기준)

**ISO 9001 → SAP QM Mapping**:
- **Clause 8.6** (제품·서비스의 release): Inspection Plan (QP01-03), 결과 기록, UD (QA11-13)
- **Clause 8.7** (부적합 output의 관리): Blocked stock, Quality Notification (QM01)
- **Clause 10.2** (부적합 및 시정조치): Notification의 cause / task / activity

**IATF 16949 (자동차 부품)** — 점검 항목 예:
1. **FMEA·Control Plan 정합성**: 특성, 규격, 샘플링이 QP01 검사계획과 일치하는가?
2. **Traceability**: Lot/Batch → QM lot → Supplier/MFG date 추적 가능?
3. **공정능력**: Cpk 등 통계 지표를 산출할 수 있는가?

**Audit Evidence**:
- QP03 (검사계획 승인본과 변경 이력)
- Notification 종결 기록 (8D)
- 공급사 평가 추세 (ME61/ME65)

### 10.2 한국 제약 GMP (의약품 품질관리기준)

**식약처 GMP** (「의약품 등의 안전에 관한 규칙」과 하위 고시). 보존 기간, 서명 요건, 안정성시험 조건은 문서 종류와 품목에 따라 다르므로 현행 규정에서 확인한다.

1. **검사계획·시험기준**: QP01-QP03 변경 이력을 관리하고, 승인본은 문서관리 절차에 따라 보존
2. **CoA (Certificate of Analysis)**: 입고 성적서는 QM control key와 certificate type으로 접수를 관리(QC51), 출고 성적서는 QC21/QC22
3. **Batch Record** (배치 기록): PP-PI 공정오더의 PI sheet·batch record와 QM 결과를 연계
4. **Stability Study**: QM의 stability study 기능(통보 기반, 물리 샘플과 시험 일정 연계) 사용. 추이는 관리도와 결과 이력으로 확인

**Configuration Checklist**:
```
├─ Digital signature: 결과 기록·UD에 서명이 필요한지
├─ Change document / audit trail
├─ Computer system validation 문서
└─ Archiving: 규정 보존 기간 이상 유지
```

### 10.3 한국 식품 HACCP (위해요소중점관리기준)

**HACCP 7원칙 12절차 → SAP 매핑 예**:

| HACCP 원칙 | SAP QM | 비고 |
|-----------|--------|------|
| 위해요소 분석, CCP 결정 | SAP 밖에서 수행, 결과를 검사계획에 반영 | 표준 CCP 전용 필드는 없음. 특성명이나 분류로 표시 |
| 한계기준(CL) 설정 | Characteristic specification | LSL/Target/USL |
| 모니터링 | In-process inspection (QE01/QE11) | Temperature, pH 등 |
| 개선 조치 | Quality Notification (QM01) | Corrective task |
| 검증 | 결과 검토, UD (QA11) | |
| 문서화·기록 | QALS/QAMR 등 archiving | 보존 기간은 현행 법령 확인 |

**Configuration**:
- 자재마스터 QM 뷰에서 검사유형 03(생산오더) 또는 13(공정오더) 활성화
- 한계 이탈 시 통보가 필요하면 defects recording 설정 또는 follow-up action으로 구현

### 10.4 수입검사 (관세청 UNI-PASS 연동)

**Regulatory Background** (한국):
- 통관(UNI-PASS 수입신고)과 사내 입고 품질검사는 별개 절차
- 식품, 의약품, 화학물질 등은 품목별 법령에 따라 수입 요건 확인이 추가될 수 있음

**SAP에서 보는 지점**:
```
통관: SAP QM 표준 기능 아님 (GTS 또는 관세사·외부 솔루션 연계)
    ↓
MIGO GR: 통관 완료 물량 입고
    ↓
Inspection Lot (Type 01): quality inspection stock으로 입고
    ↓
QE01 Results recording + UD (QA11) → 사용 가능 재고로 전기
```
QM에는 원산지나 "수입" 여부로 GR을 차단하는 표준 필드가 없다. 수입 자재만 다르게 검사하려면 공급사·자재별 검사계획(MAPL의 vendor 배정)이나 Q-info record로 구분한다.

**생산 관점**: 통관과 검사 기간을 합쳐 재고 계획에 여유(Buffer) 반영. 검사 소요일은 자재마스터 GR processing time에 반영

### 10.5 대기업 협력사 공급망

```
ME61 / ME63 Vendor Evaluation:
├─ 자동 subcriteria 재계산 주기 결정 (월/분기)
├─ 점수 하락 공급사는 ME65 목록으로 확인
└─ 자동 알림과 발주 조정은 표준 기본 기능이 아니므로 별도 구현 또는 업무 절차로

공급사 미팅 자료 (회사별 리포트):
└─ 최근 QM lots, UD 분포, 주요 defect, 통보 진행 현황
```

---

## 11. Standard Response Format (문제해결 프로세스)

### Issue Description
사용자 문제 명확화:
- "검사로트가 생성되지 않음"
- "UD 합격 후에도 GR이 차단되어 있음"
- "CoA가 고객에게 안 보내짐"

### Root Cause Analysis (RCA)

**Step 1: Data Check** (테이블 조회):
- Material master (MM02): QM 뷰 inspection setup에서 검사유형 활성 여부 (QMAT)
- Quality Info Record (QI03): 공급사별 릴리즈·차단 확인 (QINF)
- Inspection Plan (QP03): status, usage, lot size 범위, valid-from 확인

**Step 2: Configuration Check** (`SPRO` 활동 검색):
```
├─ Maintain Inspection Types
├─ Define Default Values for Inspection Type
├─ Maintain Inspection Lot Origins and Assign Inspection Types
├─ Maintain Catalogs for Usage Decisions
└─ Define Notification Types
```

**Step 3: System Activity Check**:
- Background job (SM37): 주기 검사(QA07)·자동 UD(QA10) job log
- Error log (SM21): System message 확인
- Table data (QALS, QAVE): Expected 데이터 존재 여부

### Verification (재현 확인)
- Test material로 end-to-end 시뮬레이션
- Expected behavior vs actual behavior 비교
- Performance/SQL trace (SAT, ST05) 또는 /h debugging

### Fix (시정)
1. **Customizing 변경** (Transport request 필요):
   - SPRO에서 설정 변경
   - Transport object 할당
   - Test system 적용 → UAT → Production

2. **Master data 수정**:
   - MM02 (Material), QI01 (Info Record), QP01 (Inspection Plan)
   - 변경 기록 (SNOW ticket 또는 Change management)

3. **ABAP 개발** (필요 시):
   - Z-report, BADi implementation, Enhancement
   - Code review, Unit test, Integration test

### Prevention (재발 방지)

1. **Documentation**:
   - Configuration guide 작성 (SNOW wiki)
   - Process diagram (Inspection lot flow)
   - Master data 준비 checklist

2. **Training**:
   - 관련자 교육 (Inspection planning, Results recording, UD judgment)
   - Job aid, Screen 캡처

3. **Monitoring & Alert**:
   - BW query 또는 Fiori tile에서 자동 추적
   - Daily batch job 결과 모니터링
   - Anomaly alert (예: 일일 불합격률 > threshold)

### SAP Note Reference

**SAP Support Portal** (search by keyword):
- 예) "Inspection lot creation fails type 01"
  → SAP Note (release에 해당하는지 확인)
- Apply via SNOTE T-code (transport request에 기록)

---

## 12. References & Deep Dive

### Official Documentation
- **SAP Help Portal**: `help.sap.com/docs` → QM module
- **SAP S/4HANA Quality Management**: SAP Help Portal의 해당 릴리즈 문서

### Key Database Tables

**Inspection Lot & Results**:
- `QALS`: Inspection Lot (PRUEFLOS 로트번호, MATNR 자재)
- `QAMV`: 로트의 characteristic specifications
- `QASV`: Sample specifications
- `QAMR`: Characteristic results
- `QASR`: Sample results
- `QASE`: Single results (개별 측정값)
- `QAVE`: Usage Decision
- `QPRS`: Physical samples

**Planning & Master**:
- `PLKO`: Inspection Plan Header
- `PLPO`: Plan Operations
- `PLMK`: Plan characteristics (규격 포함)
- `MAPL`: Material assignment
- `QPMK`: Master Inspection Characteristics
- `QDSV`: Sampling procedures (T-code QDV1)
- `QMAT`: 자재별 검사유형 설정 (MM02 QM 뷰)
- `QINF`: Quality Info Record (QI01)

**Notification & Tracking**:
- `QMEL`: Quality Notification header (통보)
- `QMFE`: Items (defects)
- `QMUR`: Causes
- `QMSM`: Tasks (시정 조치)
- `QMMA`: Activities (수행 기록)
- `ELBK` / `ELBM`: Vendor Evaluation

**Certificate**:
- `QCVK`: Certificate profile header
- `QCVM`: Certificate profile characteristics

### Transaction Quick Reference

| T-code | Purpose | 입력 | 산출 |
|--------|---------|------|------|
| **QP01** | Create Inspection Plan | Material, Plant, Usage | PLKO (Plan) |
| **QA01** | Create Inspection Lot | Material, Qty, Supplier | QALS (Lot) |
| **QE01** | Record Results | QALS, Characteristic, Value | QAMR, QASR, QASE |
| **QE51N** | Results recording worklist (GUI) | Material/Lot/Work center | QAMR, QASR |
| **QA11** | Create Usage Decision | QALS, UD code | QAVE (UD) |
| **QA10** | Trigger Automatic UD | Batch mode | Auto UD records |
| **QM01** | Create QM Notification | Defect, Cause, Supplier | QMEL (Notif) |
| **QC01** | Define Certificate Profile | Form, Characteristics | Certificate profile |
| **QC21** | Generate Certificate (CoA) | QALS (배송 기준은 QC20) | Certificate 출력 |
| **ME61** | Maintain Vendor Evaluation | Supplier, Purch. Org | Quality score |
| **QI01** | Quality Info Record | Supplier, Material | QINF (QI record) |
| **QDV1** | Sampling Procedure | Sampling type, Valuation mode | QDSV |

### Further Learning Resources

- **SAP Learning**: Quality Management 과정 (learning.sap.com)
- **SAP Fiori apps reference library**: "Record Inspection Results" 등 QM 앱 확인

---

## 12.1 Common Pitfalls & Solutions

### ❌ 검사로트 자동 생성 안 됨

**확인 순서**:
1. Material Master (MM02) → QM 뷰 inspection setup에 해당 검사유형이 활성인지 확인 (QA08로 일괄 확인)
2. 이동유형과 검사유형 연결 확인 (inspection lot origin 01 → type 01, 생산 입고 → type 04)
3. 로트는 생겼지만 검사계획이 없으면 QP03에서 status·usage·유효일 확인
4. Note: Type 01 로트는 GR posting과 함께 생성됨 — QA07/QA05 job은 주기 검사 전용

### ❌ 검사 완료 후에도 GR blocked

**원인 후보**:
- UD 미생성 → QA11에서 UD 필요
- UD는 했지만 재고 전기를 하지 않음 → 품질검사재고에 그대로 남음
- 불합격으로 blocked stock에 전기됨

**해결**:
```
QA11 → Select inspection lot → UD code 선택
    ↓
Inspection lot stock 탭에서 unrestricted-use stock으로 전기
    ↓
UD를 이미 했다면 QA12에서 남은 수량 전기. MMBE/MB52로 재고 유형 확인
```

### ❌ Vendor 평가 점수 안 올라감

**확인**:
- ME61 점수 확인, 자동 기준은 ME63으로 재계산
- 평가 목록 조회: ME65 (테이블 직접 조회는 SE16N)
- SPRO Vendor Evaluation 설정(가중치, 자동 subcriteria 계산 방식) 재확인

### ❌ 인증서(CoA) 생성 안 됨

**원인**:
- QC01 profile 미릴리즈
- Certificate profile assignment(QC15) 미생성
- Output condition 또는 form 배정 누락

**해결**:
```
QC21 → 검사로트 기준 수동 출력으로 profile 확인
    ↓
납품 성적서가 안 나오면: 납품 output 분석, NACE V2의 LQCA/LQCB 조건 확인
    ↓
Form 오류면: SAPscript(SE71), SMARTFORMS, SFP에서 활성화 상태 확인
```
