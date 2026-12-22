# CVI DE: 독일 (Germany) 로컬라이제이션

> 세율·요율·기한은 2026년 12월 기준이다. 적용 전에 법령과 세무 자문에서 확인한다. 세금코드는 예시다.

## 개요

| 항목 | 값 |
|------|-----|
| **CVI 코드** | DE |
| **SAP 활성화** | 국가 템플릿 설치 후 회사코드 국가 DE, 세금 절차 할당 (`README.md` 참조) |
| **회계기준** | HGB (Handelsgesetzbuch, 독일 상법) 또는 IFRS (상장사) |
| **회계연도** | 1월 1일 ~ 12월 31일 (표준, 다른 회계연도로 바꾸려면 세무서 동의 필요) |
| **기본 통화** | EUR (유로) |
| **세무 신고** | 연간 (다음 해 7월 31일, 세무 자문 이용 시 연장) |
| **VAT 신고** | 사전신고 월간 또는 분기별 (전년 세액 기준) + 연간 신고 |
| **감시 규정** | GoBD (Digital Tax Records), DSGVO (GDPR), E-Rechnung (B2B 전자 인보이스) |
| **직원 급여** | 보통 월 1회 |

---

## 1. 회계 기준 & 폐쇄

### 1.1 회계연도 설정
```
SAP 메뉴 → 재무 관리 (FI) → 기본 데이터 → 회기 설정
T코드: OB29 (회계연도 변형 정의), OB37 (회사코드에 할당)
```

**독일 표준**:
- 회계연도: 자유 선택 (대부분 1월 1일 ~ 12월 31일)
- 폐쇄 시점: 12월 31일 (또는 분기별)
- 세무 신고: 다음 해 7월 31일까지 (ELSTER 제출)

**제출 기한**:
```
연간 세무 신고: 다음 해 7월 31일
  (세무 자문 이용 시 그다음 해 2월 말. 2025년분은 2027년 3월 1일)
VAT 사전신고 (Umsatzsteuer-Voranmeldung): 신고 기간 다음 달 10일
사회보험료: 해당 월 마지막에서 세 번째 은행 영업일
```

### 1.2 HGB vs IFRS

| 항목 | HGB (독일 상법) | IFRS (국제 회계) |
|------|-----------------|-----------------|
| **대상** | 모든 상인의 개별 재무제표 (Einzelabschluss) | 자본시장 상장 그룹의 연결재무제표 |
| **재고평가** | 선입선출법/평균법/후입선출법 | 평균법/선입선출법만 |
| **감가상각** | 정액법·정률법 등 계획적 상각 | 경제적 효익의 소비 형태를 반영하는 방법 |
| **영업권** | 상각 | 상각하지 않고 매년 손상검사 |
| **SAP 설정** | 원장 또는 계정 방식의 병렬 평가 | 동일 |

**SAP 구성**:
```
T코드: OB59 (외화 평가 방법)
T코드: OADB (감가상각 영역 — HGB/IFRS 구분)
```

---

## 2. VAT (부가가치세, Umsatzsteuer)

### 2.1 세율 분류

| 세율 | 독일명 | 해당 거래 |
|------|--------|---------|
| **19%** | 정상세율 | 대부분 재화/용역 |
| **7%** | 경감세율 | 식품, 도서, 신문, 음식점 식사 (2026년 1월 1일부터, 음료는 19%) |
| **면세 (매입세액 공제 가능)** | 수출·EU 역내 공급 | 요건 충족 시 (USt-IdNr, 증빙) |
| **면세** | 면세 거래 | 금융, 보험, 의료 행위, 교육, 부동산 임대 (의약품은 19%) |

### 2.2 SAP VAT 구성

```
T코드: FTXP (세금 코드 정의)
  - 세금 코드 1: VAT 19% (매입세액)
  - 세금 코드 2: VAT 19% (매출세액)
  - 세금 코드 3: VAT 7% (경감, 식품)
  - 세금 코드 4: 0% (수출, EU 역내 공급)
  - 세금 코드 5: 면세 (금융거래)

T코드: OBQ3 (세금 계산 절차 정의), OBBG (국가에 절차 할당)
```

### 2.3 VAT 신고 (Umsatzsteuererklärung)

**사전신고 기간** (전년도 납부세액으로 결정):
- **월간**: 다음 달 10일까지 신고 (세액이 큰 기업)
- **분기별**: 4월 10일, 7월 10일, 10월 10일, 1월 10일 (그 밖의 기업)
- **기한 연장**: Dauerfristverlängerung 신청 시 1개월

**신고 방법**:
```
1. SAP에서 VAT 보고서 생성 (T코드: S_ALR_87012357)
2. 독일 세무서(Finanzamt) 제출
   - 온라인: ELSTER 시스템 (Elektronische Steuererklärung)
   - 인증: ELSTER 인증서

3. 환급 처리 (음수 VAT)
   - 사전신고에서 음수가 나오면 세무서 동의 후 환급
```

**SAP 보고서**:
```
T코드: S_ALR_87012357 (부가세 사전신고, Advance Return for Tax on Sales/Purchases)
또는
T코드: FBL3N (부가세 G/L 계정 개별항목 조회)
```

**역 청구 (Reverse Charge)**:
- 역내 취득, EU 사업자의 용역 등: 매수자가 VAT를 신고하고 매입세액으로 공제
- SAP 설정: T코드: FTXP → 역 청구 코드 (예: RV)

**SAP Note**: SAP for Me에서 컴포넌트 `XX-CSC-DE`, 키워드 "ELSTER", "Umsatzsteuer"로 검색

---

## 3. GoBD (Digital Tax Records)

### 3.1 개요
**Grundsätze zur ordnungsmäßigen Führung und Aufbewahrung von Büchern, Aufzeichnungen und Unterlagen in elektronischer Form sowie zum Datenzugriff** 

→ **핵심**: 전자적으로 생성·수신한 세무 관련 기록은 전자 형태로 변경 불가능하게 보관하고, 세무조사 시 데이터 접근을 보장한다

### 3.2 GoBD 요구사항

| 항목 | 요구사항 |
|------|---------|
| **추적 가능성** (Nachvollziehbarkeit) | 거래에서 신고까지 양방향으로 확인 가능 |
| **완전성·정확성·적시성** | 거래를 빠짐없이, 정확하게, 제때 기록 |
| **불변성** (Unveränderbarkeit) | 변경 시 원래 내용과 변경 내역이 남아야 함 (특정 암호 기술을 정하지 않음) |
| **기계 판독성** (Maschinelle Auswertbarkeit) | 보관 기간 내내 읽고 분석 가능 |
| **절차 문서화** (Verfahrensdokumentation) | 시스템과 절차 설명서 유지 |
| **보관기간** | 장부·재무제표 10년, 회계 증빙(Buchungsbelege, 송장 포함) 8년 (2025년부터), 상업 서신 6년 |

### 3.3 SAP GoBD 대응

**1. 거래 기록 보호**:
```
T코드: FB04 (전표 변경 내역 조회)
  - 모든 거래: 생성일시 + 작업자 ID + 변경내용 기록
  - 수정/삭제: 원본 유지 + 변경 이력 표시

SAP 기본 설정:
  → FI 모듈: 자동 변경 내역 저장
  → 전기된 전표는 삭제하지 않고 역분개(FB08)로 정정
```

**2. 송장/청구서 원본성**:
```
T코드: CV01N (전자 문서 보관)
  - 송장은 받은 형식 그대로 보관 (E-Rechnung은 XML 원본)
  - 변경을 막거나 기록하는 저장소 사용 (WORM은 한 가지 방법)

Module: SAP DMS (Document Management System)
```

**3. 감사 추적 (Audit Trail)**:
```
T코드: SE01 (Change Request 추적)
  - 모든 코드 변경: CAB 승인 + 일자 기록
  - 프로그램 수정: 버전 관리 + 변경자 ID

SAP 표준:
  → 모든 거래는 고유 ID (예: Document Number)로 추적 가능
```

**4. 세무조사 데이터 접근 (Datenzugriff)**:
```
T코드: FTW0 (세무 데이터 보관·보고), FTW1A (데이터 추출)
  - Z1: 조사관이 시스템에서 직접 조회 (읽기 전용)
  - Z2: 회사가 조사관 요청대로 조회·분석
  - Z3: 데이터를 기계 판독 가능한 형태로 제출
  - 제출 기한은 조사관이 정한다
```

**SAP Note**: SAP for Me에서 키워드 "GoBD", "GDPdU", "Data Retention Tool"로 검색

---

## 4. 전자 서명 & 보안

### 4.1 독일 전자 서명 법 (eIDAS Verordnung)

**요구사항**:
- **청구서**: 전자 서명은 의무가 아니다. 진위와 무결성은 내부 통제 절차로도 보장할 수 있다
- **E-Rechnung** (국내 B2B): 2025년 1월부터 수신 의무. 발행은 전년 매출 800,000 EUR 초과 기업은 2027년, 그 밖의 기업은 2028년부터. 형식은 EN 16931 (XRechnung, ZUGFeRD)
- 소액 청구서 등 예외가 있다

### 4.2 SAP 전자 서명 설정

```
T코드: STRUST (서명·TLS 인증서 관리, 회사가 서명을 쓰기로 한 경우)

E-Rechnung: SAP DRC(eDocument) 또는 외부 솔루션으로 XML 생성·수신
  → SAP 표준 청구서가 자동으로 서명되지는 않는다
```

**SAP Note**: SAP for Me에서 키워드 "E-Rechnung", "XRechnung", "digital signature SSF"로 검색

---

## 5. SEPA (통합 유로 결제) 표준

### 5.1 SEPA 표준 형식

| 형식 | 용도 | 상태 |
|------|------|------|
| **SEPA Credit Transfer** (SCT) | 유로 이체 | 2014년부터 기존 국내 방식 대체 |
| **SEPA Direct Debit** (SDD) | 직불 (Core / B2B, 위임장 필요) | 2014년부터 기존 국내 방식 대체 |
| **SEPA Instant** (SCT Inst) | 즉시 이체 | 은행 지원 확인 |

### 5.2 ISO 20022 XML 형식

**SAP에서 SEPA 파일 생성**:
```
T코드: F110 (자동 지급 운영)
  → 파일 생성 형식:
    1. pain.001.001.03 / pain.001.003.03 (이전 버전)
    2. pain.001.001.09 (ISO 20022 2019 버전)
    3. pain.008 (SEPA 직불)
  → 은행이 받는 버전과 전환 기한은 은행에서 확인
```

**SEPA 파일 구성**:
```
<?xml version="1.0" encoding="UTF-8"?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pain.001.001.09">
  <CstmrCdtTrfInitn>
    <GrpHdr>
      <MsgId>20260415-001</MsgId>
      <CreDtTm>2026-04-15T14:00:00</CreDtTm>
      <InitgPty>
        <Nm>Example GmbH</Nm>
      </InitgPty>
    </GrpHdr>
    <PmtInf>
      <PmtInfId>20260415-P001</PmtInfId>
      <PmtMtd>TRF</PmtMtd>
      <CdtTrfTxInf>
        <!-- 개별 거래 -->
      </CdtTrfTxInf>
    </PmtInf>
  </CstmrCdtTrfInitn>
</Document>
```

**SAP 설정**:
```
T코드: FBZP (지급방법, 은행 결정)
  - 통화: EUR
  - IBAN: 국제 표준 (예: DE89370400440532013000)
  - BIC: EEA 내 이체는 보통 생략 가능
  - 수취인: IBAN + 이름 (SEPA 허용 문자)
```

**SAP Note**: SAP for Me에서 컴포넌트 `FI-AP-AP-PT`, 키워드 "SEPA", "pain.001"로 검색

---

## 6. DATEV 연계

### 6.1 DATEV 개요
**DATEV eG**: 독일 세무사·회계사·변호사의 협동조합이자 회계 소프트웨어 회사

- **사용자**: 많은 독일 세무사 사무소와 그 고객사
- **용도**: SAP 전표 데이터를 세무사의 회계 소프트웨어로 전달
- **형식**: DATEV-Format (세미콜론 구분 CSV, EXTF 헤더)

### 6.2 SAP → DATEV 연계

```
1. SAP에서 월별 거래 데이터 추출
   T코드: FBL3N (G/L 계정 개별항목)
   T코드: FBL5N / FBL1N (채권/채무 개별항목)

2. DATEV 형식으로 변환
   도구: 프로젝트에서 도입한 DATEV 인터페이스 프로그램
   - 파일명: EXTF_로 시작하는 .csv (예: EXTF_Buchungsstapel.csv)
   - 형식: DATEV-Format (세미콜론 구분)

3. 세무사 회계 소프트웨어(예: DATEV Rechnungswesen)로 Import
   - 자동 거래 인식 및 검증
```

**DATEV 파일 구조** (간략화한 예시, 전체 열은 DATEV 문서 참조):
```
1행: "EXTF";버전;데이터 유형;"Buchungsstapel";...
2행: Umsatz;Soll/Haben-Kennzeichen;...;Konto;Gegenkonto;...;Belegdatum;Belegfeld 1;...
3행~: 전표 데이터
```

**SAP Note**: SAP for Me에서 컴포넌트 `XX-CSC-DE`, 키워드 "DATEV"로 검색

---

## 7. DSGVO (GDPR) & 개인정보 보호

### 7.1 DSGVO 개요
**Datenschutz-Grundverordnung**: EU 개인정보보호규정

**SAP 맥락**:
- 직원 급여 정보 (민감 정보)
- 고객 거래 정보 (개인사업자의 경우)
- 납품업체 연락처

### 7.2 SAP DSGVO 대응

**1. 접근 권한 제한**:
```
T코드: SUIM (사용자 권한)
  - HR 정보 접근: HR 담당자만
  - 급여 정보: 급여 관리자만
  - 고객 정보: 영업팀만

SAP GRC (Governance, Risk, Compliance)
  → 주기적 권한 감사 (분기별)
```

**2. 데이터 암호화**:
```
T코드: STRUST (TLS 인증서 설정)
  - 전송: TLS/SSL (최소 TLS 1.2)
  - 저장: DB·볼륨 암호화 (위험 평가에 따라)
  - 백업: 암호화된 미디어 저장

HANA data-at-rest encryption 또는 사용 중인 DB의 암호화 기능
```

**3. 데이터 삭제 요청 (Right to Erasure)**:
```
T코드: SARA (데이터 아카이빙), ILM_DESTRUCTION (데이터 폐기)
  - 목적이 끝난 데이터는 삭제하되 법정 보관 기간 중에는 차단(Blocking) 후 보관
  - 데이터 유형별 보관 기간은 세법·상법·노동법 기준으로 회사가 정한다
  - 삭제 로그: 감시 추적으로 기록

Module: SAP HR → Archiving
```

**4. 감시 추적 (Audit Log)**:
```
T코드: SRALMANAGER (읽기 접근 로그 설정), SRALMONITOR (로그 조회)
  - 누가, 언제, 어떤 개인정보를 열람했는가 기록
  - 보관 기간은 목적에 맞게 회사가 정한다
```

**SAP Note**: SAP for Me에서 키워드 "GDPR", "SAP ILM blocking deletion"으로 검색

---

## 8. 급여 및 사회보험

### 8.1 사회보험 종류

| 보험 | 기여율 (직원) | 기여율 (사업자) | 월 납기 |
|------|---------------|-----------------|--------|
| **Rentenversicherung** (노령) | 9.3% | 9.3% | 아래 참조 |
| **Krankenversicherung** (건강) | 7.3% + 추가보험료 절반 | 7.3% + 추가보험료 절반 | 아래 참조 |
| **Pflegeversicherung** (간호) | 1.8% (자녀 수에 따라 가감) | 1.8% | 아래 참조 |
| **Arbeitslosenversicherung** (실업) | 1.3% | 1.3% | 아래 참조 |

2026년 요율. 평균 추가보험료는 2.9%이고 실제 값은 보험조합마다 다르다. 작센주는 간호보험 분담이 다르다. 납기는 해당 월 마지막에서 세 번째 은행 영업일이다.

### 8.2 SAP HCM 급여 모듈 설정

```
T코드: SPRO → IMG → Human Resources → Payroll → [국가 DE]
```

**필수 설정 항목**:

1. **회사별 보험 설정** (SPRO → Payroll: Germany → 사회보험)
   - 사회보험 기여율
   - 세금 공제 설정

2. **급여 규칙** (T코드: PE02 계산 규칙, PU30 임금유형)
   - 기본급 (Grundgehalt)
   - 상여금 (Bonus)
   - 휴가 수당

3. **세금 공제** (SPRO → Payroll: Germany → 세금)
   - 기본 공제 (Grundfreibetrag) 2026년 €12,348 (독신)
   - 자녀 공제 (Kinderfreibetrag)

4. **연금 보험료** (SPRO → Payroll: Germany → 사회보험)
   - 법정 노령 보험 (Rentenversicherung)
   - 임의 추가 보험

**급여 처리 프로세스**:
```
1. 근태 입력 (T코드: PA61)
   - 결근, 연차, 병가, 육아 휴직

2. 급여 계산 (T코드: PC00_M01_CALC)
   - 기본급 + 수당 - 공제

3. 사회보험료 계산 (자동)
   - 4가지 보험료 계산

4. 세금 계산 (자동)
   - 소득세 (Lohnsteuer)
   - 연대세 (Solidaritätszuschlag, 일부만)
   - 교회세 (Kirchensteuer, 해당 종교단체 소속인 경우)

5. 급여 지급 (T코드: PC00_M01_CDTA — 급여 이체 준비 프로그램)
   - SEPA 이체

6. 사회보험료 납부 (T코드: F110)
   - 마지막에서 세 번째 은행 영업일까지 Krankenkasse로 납부
```

### 8.3 연차/휴가 관리

**법정 휴가**:
- **연차**: 최소 4주 (주 6일 근무 24일, 주 5일 근무 20일)
- **병가**: 같은 질병에 대해 사업자가 6주까지 급여 지급, 이후 Krankengeld
- **육아 휴직**: 자녀당 최대 3년 (Elterngeld는 별도 국가 급여)

**SAP 설정**:
```
T코드: SPRO → Time Management → Absences (휴가 유형)
T코드: PT_QTA00 (휴가 할당량 생성)
```

---

## 9. 세무 신고 및 보고

### 9.1 연간 세무 신고 (Steuererklärung)

**신고 항목**:
1. **Körperschaftsteuer** (법인세)
2. **Gewerbesteuer** (영업세)
3. **Umsatzsteuer** (연간 VAT 신고)
4. **E-Bilanz** (전자 재무제표 제출)

이미 낸 Vorauszahlungen(선납세금)을 차감한다.

**신고 기한**: 다음 해 7월 31일까지, 세무 자문 이용 시 그다음 해 2월 말까지

**SAP 보고서**:
```
T코드: F.01 (재무제표 — 손익계산서·재무상태표)
T코드: F.08 (G/L 계정 잔액)
```

### 9.2 VAT 신고 (Umsatzsteuererklärung)

위의 **섹션 2.3** 참조.

### 9.3 연대세 신고 (Solidaritätszuschlag)

- **세율**: 소득세·법인세액의 5.5%
- **대상**: 법인은 전부, 개인은 소득세액이 €20,350(2026년, 독신)을 넘는 경우 (초과 직후는 완화 구간)
- **신고**: 소득세와 통합 신고

---

## 10. SAP 체크리스트 (월/분기/연)

### 월별
- [ ] 급여 처리 완료 (T코드: PC00_M01_CALC)
- [ ] 사회보험료 지급 (마지막에서 세 번째 은행 영업일)
- [ ] VAT 월간 사전신고 (다음 달 10일, 해당 시)
- [ ] 미수금/미지급금 대사

### 분기별 (분기 종료 후)
- [ ] VAT 분기 사전신고 (다음 달 10일, 해당 시)
- [ ] 분기 재무제표 확정
- [ ] DATEV 데이터 내보내기 (세무사 전달)

### 연간 (12월 20일 ~ 2월 28일)
- [ ] 회계 폐쇄 (결산)
  - T코드: OB52 (기간 마감), AJAB (자산 연도 마감, S/4HANA 1909부터 FAA_CMP)
  - 고정자산 감가상각 완료
  - 미결 거래 정리
- [ ] 세무 신고 준비 (Steuererklärung)
  - 재무제표 확인
  - VAT 조정
  - E-Bilanz 제출 준비
- [ ] GoBD 준수 확인
  - 거래 기록 완전성 검증
  - 절차 문서(Verfahrensdokumentation) 갱신
  - 감사 추적 검토
- [ ] SEPA 결제 기록 정리
- [ ] 현금/재고 실사

---

## 11. 주요 SAP Note

공개 출처로 번호와 제목을 확인한 독일 전용 Note는 아직 없다. SAP for Me에서 아래 키워드로 검색한다.

| 해당 분야 | 컴포넌트 | 검색 키워드 |
|---------|---------|----------|
| 독일 로컬라이제이션 | XX-CSC-DE | Germany localization |
| VAT 신고 | XX-CSC-DE | ELSTER, Umsatzsteuer |
| 디지털 세무 기록 | - | GoBD, GDPdU |
| SEPA 표준 | FI-AP-AP-PT | SEPA, pain.001 |
| 세무사 연계 | XX-CSC-DE | DATEV |
| DSGVO 준수 | - | GDPR, SAP ILM |
| 급여·사회보험 | PY-DE | payroll Germany |

---

## 12. 자주 묻는 질문 (FAQ)

**Q1. GoBD를 준수하려면 특별한 SAP 제품이 필수인가?**
A: 아니오. GoBD는 제품 인증이 아니라 회사의 기록 절차에 대한 요구다. SAP 표준 기능에 문서 보관(ArchiveLink/DMS)과 절차 문서화를 함께 갖춘다.

**Q2. DATEV 세무사가 아니면 SAP 사용 불가능한가?**
A: 아니오. DATEV는 세무사를 통해 이용하는 옵션일 뿐. SAP 자체로 전체 회계·세무를 관리 가능. 다만, 독일 중소기업 문화상 세무사 활용이 일반적.

**Q3. SEPA 형식 변경(pain.001.001.03 → pain.001.001.09)이 필수인가?**
A: 은행이 정한 전환 기한에 따른다. 거래 은행별로 지원 버전을 확인하고 DMEE/DMEEX 트리를 준비한다.

**Q4. GoBD 감시 추적을 위해 추가 비용이 드나?**
A: SAP 표준 기능(변경 문서, FB04 조회)은 포함. 첨부 문서 보관 저장소와 외부 아카이브 솔루션은 별도 비용이 들 수 있음.

**Q5. 원격 근무자 급여(세금 소재)는 어떻게 처리하나?**
A: 국경을 넘는 원격 근무는 근무지, 거주지, 조세조약, EU 사회보험 규정에 따라 과세국과 보험국이 달라진다. 개별 사안을 세무 자문에서 확인한 뒤 급여 마스터를 설정한다.

---

## 참고 자료

- [독일 연방중앙세무청 (Bundeszentralamt für Steuern)](https://www.bzst.bund.de)
- [독일 연방재무부 (GoBD 문서는 "GoBD"로 검색)](https://www.bundesfinanzministerium.de)
- [DATEV 연계 가이드](https://www.datev.de)
- [BSI](https://www.bsi.bund.de)
- SAP Support Portal → Notes (검색: "DE", "Germany", "GoBD")

---

**마지막 업데이트**: 2026-04-15 | **버전**: v2.1.0
