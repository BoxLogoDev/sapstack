# GL 계정결정(GL Account Determination) IMG 구성 가이드

> 계정번호, 조직 코드, 자산클래스 번호는 모두 예시다.

## SPRO 경로
```
계정결정은 한 곳에 모여 있지 않다. 모듈별 T-code로 들어간다:
MM = OBYC, SD = VKOA, AA = AO90, 세금 = OB40, FI 거래별 = 4절
```

## 필수 선행 구성
- [x] Chart of Accounts (T-code: OB13) — 계정과목표 생성 완료
- [x] Account Groups (T-code: OBD4) — 계정그룹 정의 완료
- [x] G/L 계정 마스터 (T-code: FS00) — 대상 계정 생성 완료

## 구성 단계: 자동 계정결정 주요 T-codes

### 1. MM(Inventory Management) — OBYC

**SPRO 경로**: `SPRO → Materials Management → Valuation and Account Assignment → Account Determination → Account Determination Without Wizard → Configure Automatic Postings`

**목적**: 재고 거래(입고/출고/이동)의 GL 계정 자동 결정

**계정을 정하는 요소**:

| 요소 | 설명 | 예시 |
|------|------|------|
| Chart of Accounts | 계정과목표 | 회사코드에서 결정 |
| Valuation Grouping Code | 평가영역 그룹 | 공장별 구분 |
| Transaction Key | 거래 키 | BSX(재고), WRX(GR/IR), GBB(재고 상대계정), PRD(가격차이), UMB(재평가) |
| General Modification | GBB 등의 세부 구분 | VBR(내부 소비), VAX(원가요소가 아닌 매출원가), VAY(원가요소인 매출원가) |
| Valuation Class | 평가클래스 (자재마스터 회계 뷰, MBEW-BKLAS) | 3000(원재료), 7900(반제품), 7920(제품) |

자재유형(ROH, HALB, FERT 등)은 OBYC의 키가 아니다. 자재유형은 쓸 수 있는 평가클래스를 정한다.

**계정 매핑 예시**:
```
Trans.Key | Modif. | Val.Class | G/L Account
BSX       |        | 3000      | 132000 (원재료)
BSX       |        | 7900      | 131000 (반제품)
BSX       |        | 7920      | 130000 (제품)
GBB       | VBR    | 3000      | 530000 (재료비)
GBB       | VAX    | 7920      | 510000 (매출원가)
```

**구성 검증**: MIGO 전기 → MB03 자재전표 → 회계전표에서 계정 확인

**ECC vs S/4**: OBYC 구조는 같다. S/4HANA에서는 재고 평가에 Material Ledger를 쓰고 결과는 ACDOCA에 기록된다.

---

### 2. SD(Sales & Distribution) — VKOA

**활동명**: `Prepare Revenue Account Determination` (또는 `Assign G/L Accounts`)

**목적**: 대금청구 전표의 매출·할인·운임 계정 자동 결정

**계정을 정하는 요소**:

| 요소 | 설명 | 예시 |
|------|------|------|
| Application / Condition type | V / KOFI(CO 배정 없음), KOFK(CO 배정 있음) | V / KOFI |
| Chart of Accounts | 계정과목표 | |
| Sales Organization | 판매조직 | 1000 |
| Account Assignment Group – Customer | 고객 계정지정그룹 (KNVV-KTGRD) | 01 국내, 02 해외 |
| Account Assignment Group – Material | 자재 계정지정그룹 (MVKE-KTGRM) | 01 제품 |
| Account Key | 가격결정 절차의 계정 키 | ERL(매출), ERS(매출 차감), ERF(운임) |

**계정 매핑 예시**:
```
SalesOrg | 고객 그룹 | 자재 그룹 | Acct Key | G/L Account
1000     | 01        | 01        | ERL      | 400000 (국내매출)
1000     | 02        | 01        | ERL      | 400200 (수출매출)
1000     | 01        | 01        | ERS      | 400100 (매출할인)
```

고객 계정그룹(KTOKD, OBD2)은 번호범위와 화면을 정하는 것이고 매출 계정결정과는 다르다.

**구성 검증**: VF01 → VF03에서 회계전표와 계정결정 분석 확인

---

### 3. 자산 계정결정 — AO90

**활동명**: `Assign G/L Accounts`

**계정을 정하는 요소**: 계정과목표 + 계정결정 키(자산클래스에 할당, OAOA) + 감가상각 영역

**계정 예시** (계정결정 키 "건물", 영역 01):
```
취득가액             100000
감가상각누계액       160000
감가상각비           510000
처분·폐기 손실       515000
처분이익             450000
```

자세한 내용은 `asset-accounting.md` 참조.

---

### 4. 기타 자동 계정결정 — 거래유형별 T-code

| 거래유형 | T-code | 비고 |
|---------|--------|---------|
| 외화평가 손익 | OBA1 | 거래 키 KDB(잔액), KDF(미결항목) |
| 현금할인 | OBXI(제공)/OBXU(수취) | 매출할인 / 매입할인 |
| 지급차이 | OBXL | 사유 코드별 구분 가능 |
| 선급금 (공급업체) | OBYR | 특수원장 대체 재집계 계정 |
| 선수금 (고객) | OBXR | 특수원장 대체 재집계 계정 |
| 세금 | OB40 | 계정 키 MWS(매출), VST(매입) 등 |
| 회사 간 청산 | OBYA | 회사코드 쌍별 |
| 자동반제 기준 | OB74 | 계정이 아니라 반제 기준 필드 |

---

## 계정결정 규칙 검증 및 트러블슈팅

### 검증 도구

1. **OBYC → Simulation**: 공장·자재·이동유형별로 결정될 계정 확인
2. **VF03 → Environment → Account determination analysis**: SD 계정결정 단계 추적
3. **VFX3**: 회계 이전이 막힌 대금청구 전표 조회

### 일반적 오류 및 해결책

| 오류 | 원인 | 해결책 |
|------|------|--------|
| **계정결정 항목 없음** (예: M8147) | 거래 키·평가클래스 조합에 계정 없음 | OBYC에서 해당 조합 추가 |
| **매출 계정결정 실패** | 계정지정그룹 또는 계정 키 누락 | 고객·자재 마스터의 계정지정그룹, 가격결정 절차의 계정 키, VKOA 확인 |
| **권한 없음** | 사용자 권한 부족 | SU53으로 실패한 검사 확인 후 PFCG에서 역할 조정 |
| **필수 필드 누락** | 필드 상태 설정 | 계정의 필드상태그룹(OBC4) 확인 |

---

## 주의사항

1. **필드상태그룹**: 자동 전기 계정에 사용자가 채울 수 없는 필드를 필수로 두면 전기가 실패한다
2. **재집계 계정**: 자동 계정결정에 고객·공급업체 재집계 계정을 넣지 않는다
3. **자산 계정**: OADB에서 전기하는 영역마다 AO90 계정이 있어야 한다
4. **S/4HANA**: New G/L 기반의 Universal Journal을 쓴다. BSIS/BSAS 등 인덱스 테이블은 호환 뷰로 조회된다
5. **테스트**: 거래유형마다 테스트 전표를 만들고 FBL5N(AR), FBL1N(AP), MB51(재고)로 확인한다

---

## 관련 트랜잭션

| T-code | 기능 | 용도 |
|--------|------|------|
| **OBYC** | MM 자동 전기 | 계정 설정, 시뮬레이션 |
| **VKOA** | SD 매출 계정결정 | 계정 설정 |
| **AO90** | 자산 계정결정 | 계정 설정 |
| **VF03** | 계정결정 분석 | 오류 진단 (SD) |
| **OBC4** | 필드상태 | GL 계정 필드 제어 |
| **MM02** | 자재마스터 | 평가클래스, 계정지정그룹 입력 |
| **XD02** | 고객 변경 (S/4HANA는 BP) | 계정지정그룹 입력 |
