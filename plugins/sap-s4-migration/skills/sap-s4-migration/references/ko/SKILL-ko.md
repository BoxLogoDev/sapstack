# SAP S/4HANA Migration 한국어 전문 가이드

> `plugins/sap-s4-migration/skills/sap-s4-migration/SKILL.md`의 한국어 안내입니다. SAP Note 목록은 [`../simplification-items.md`](../simplification-items.md)에 모아 두었습니다.

## 1. 환경 인테이크
- 현재 ECC 릴리스·EhP, DB, Unicode 여부
- 목표 S/4HANA 릴리스 (2022 / 2023 / 2025)
- 배포 모델 (On-Premise / RISE / Cloud PE)
- 커스텀 코드 규모와 실제 사용 이력 유무
- Add-on, Industry Solution, 한국 Localization 의존도
- 클라이언트·회사코드 수, 허용 다운타임

---

## 2. 경로 결정

| 질문 | 답 | 경로 |
|---|---|---|
| 기존 설정과 이력 데이터를 유지하는가? | 전부 유지 | Brownfield (System Conversion) |
| | 새로 시작 | Greenfield (New Implementation) |
| | 일부만 | Selective Data Transition (Bluefield) |
| 목표가 Cloud PE인가? | 예 | Greenfield만 가능 |
| ECC가 non-Unicode인가? | 예 | 2단계: Unicode 변환을 포함한 업그레이드 → S/4HANA 전환 |

| 경로 | 도구 | 주요 리스크 |
|---|---|---|
| Brownfield | SUM (DB도 바꾸면 DMO), 이후 클라이언트별 재무 데이터 마이그레이션 | 다운타임, 커스텀 코드, BP |
| Greenfield | SAP Activate, "Migrate Your Data" 앱 (2020 이전은 LTMC) | 프로세스 결정 지연, 데이터 품질 |
| Selective | SAP 또는 파트너 도구 | 선택 데이터의 정합성, 도구 비용 |

기간과 다운타임은 이 문서에서 추정하지 않습니다. 운영 복사본으로 돌린 샌드박스 전환의 실측값을 씁니다.

---

## 3. 점검 도구 두 가지를 구분

| | SAP Readiness Check | Simplification Item-Check (SI-Check) |
|---|---|---|
| 용도 | 초기 계획용 전체 현황 | 다운타임 전까지 정합성 정리 |
| 실행 | `RC_COLLECT_ANALYSIS_DATA`로 수집 후 업로드 (SAP Note 2913617) | SA38에서 `/SDF/RC_START_CHECK` (SAP Note 2399707, 2502552) |
| 필수 | 아니오 | 예. SUM이 호출 |

- 리턴코드 8·12: 불일치. SUM은 시작 시 12에서, 다운타임 전에는 8 이상에서 멈춥니다.
- 리턴코드 7: 예외 처리 가능. 내용을 읽고 처리합니다. 기록이 남습니다.
- 리턴코드 4: 경고. 커스텀 append 데이터가 옮겨지지 않는 경우도 여기에 나옵니다.
- DEV가 아니라 운영 복사본에서 돌립니다.

한국 추가 확인: 한국 Localization 기능과 전자세금계산서 솔루션의 목표 릴리스 지원 여부. 벤더에게 서면으로 받습니다.

---

## 4. Custom Code Migration (ATC)

1. 운영에서 `SCMON` 수집, `SUSG` 집계. 연말결산 프로그램이 포함되도록 1년 이상.
2. 안 쓰는 코드는 범위에서 제외합니다. 삭제가 먼저입니다.
3. 중앙 점검 시스템에 최신 simplification database를 올립니다 (SAP Note 2241080).
4. ATC variant `S4HANA_READINESS_<릴리스>`로 ECC를 원격 점검합니다.
5. 전환 후 SPDD, SPAU, SPAU_ENH, 이어서 로컬 `S4HANA_READINESS`.

| 패턴 | 방향 |
|---|---|
| 대체된 테이블에 INSERT·UPDATE·MODIFY·DELETE | BSID·FI 합계 테이블은 뷰. MKPF·MSEG·재고 수량 필드는 오류 없이 돌지만 효과가 없음. API·BAPI로 교체 |
| MSEG/MKPF SELECT | `I_MaterialDocumentItem_2` / `I_MaterialDocumentHeader_2` |
| BSEG를 G/L 리포트에 사용 | `I_JournalEntryItem` 또는 `I_GLAccountLineItem` |
| BSEG를 전표 입력 뷰로 사용 | Standard ABAP에서는 유효. 릴리스된 API가 필요하면 `I_OperationalAcctgDocItem` |
| XD01/XK01 배치 인풋 | BP API |
| MATNR 18자리 고정 | DDIC 타입으로 교체, 파일·인터페이스 길이 확인 |

G/L 라인 조회를 ACDOCA 기준으로 바꾼 예:

```abap
SELECT FROM i_journalentryitem
  FIELDS companycode, fiscalyear, accountingdocument, ledgergllineitem, glaccount
  WHERE sourceledger = @lv_ledger
    AND ledger       = @lv_ledger
    AND companycode  = @lv_bukrs
    AND fiscalyear   = @lv_gjahr
  INTO TABLE @DATA(lt_items).
```

- 원장(ledger) 조건이 없으면 병렬 원장 금액이 합산됩니다.
- 필드명은 ADT에서 목표 릴리스 기준으로 확인합니다.

---

## 5. Business Partner 전환 (CVI)

ECC에서, SUM 전에 끝냅니다.

1. **분석**: Readiness Check의 CVI 분석, CVI Cockpit (`CVI_COCKPIT`, 릴리스에 따라 다름)
2. **정제**: 중복, 잘못된 사업자등록번호·우편번호·이메일. 현업이 ECC에서 수정
3. **커스터마이징**: BP 번호 범위·그룹핑, BP role 매핑, tax category, 필드 속성
4. **동기화**: `MDS_LOAD_COCKPIT`으로 고객 → BP, 벤더 → BP. 테스트 클라이언트 먼저
5. **완료 증명**: `CVI_CUST_LINK`, `CVI_VEND_LINK`에 없는 고객·벤더가 0건

`FLBPD1`은 고객 → BP, `FLBPC1`은 벤더 → BP를 한 건씩 만듭니다. 대량 처리용이 아닙니다.

| Role | 용도 |
|---|---|
| FLCU00 | 고객 회사코드 데이터 (FI) |
| FLCU01 | 고객 영업 데이터 (SD) |
| FLVN00 | 벤더 회사코드 데이터 (FI) |
| FLVN01 | 벤더 구매 데이터 (MM) |

한국 주의점:
- 사업자등록번호는 BP에서 tax category별 번호로 관리됩니다. `STCD1`·`STCD2`에 무엇을 넣어 왔는지 먼저 조사합니다.
- 개인사업자·개인 고객의 주민등록번호가 들어 있으면 법적 근거와 마스킹 방안을 정한 뒤 옮깁니다.
- 고객이면서 벤더인 거래처를 BP 하나로 합칠지 먼저 결정합니다. 나중에 바꾸기 어렵습니다.

---

## 6. Simplification Items — 한국 현장에서 자주 걸리는 것

| 주제 | 확인할 것 |
|---|---|
| Credit Management | FD32·VKM1 관련 커스텀 → SAP Credit Management (SAP Note 2270544) |
| Asset Accounting | New Asset Accounting 필수, 상각영역과 병렬 원장 구성 |
| Material Ledger | 재고 평가에 필수. Actual costing은 선택 |
| New G/L | 선행 조건이 아님. Classic G/L에서 바로 전환 가능하지만 document splitting은 자동으로 켜지지 않음 |
| Compatibility scope | 사용권 기한이 있음 (SAP Note 2269324). 계약과 대조 |
| HCM | H4S4 범위와 라이선스를 별도로 확인 (SAP Note 3091160) |

---

## 7. Cutover

- 리허설 최소 2회. 최종 런북 그대로, 시간을 측정합니다.
- go / no-go 시점과 복원 절차를 문서로 정합니다. 사용자가 S/4HANA에서 전기한 뒤의 복원은 데이터 손실을 뜻합니다.
- 일정: 월·분기·연말결산, 부가세 신고 기간, 설·추석 물류 피크를 피합니다.
- 전자세금계산서: 전환 중 발행 중단 시간과 재개 순서를 거래처·솔루션 벤더와 합의합니다.
- K-SOX: 전환 절차, 검증 증적, 승인 기록을 감사 대응용으로 보관합니다.

---

## 8. 전환 후 검증

1. 전환 전후 같은 리포트를 비교합니다: 시산표, 미결 항목, 자산, 재고 수량·금액. SAP Data Transition Validation (SAP Note 3117879)을 쓸 수 있습니다.
2. ST22, SM21, SM13, SMQ1/SMQ2, WE02를 리허설 결과와 비교합니다.
3. 느린 SQL은 SQLM과 ST05로 찾습니다. ATC는 정적 점검이라 실행 시간을 재지 않습니다.
4. 첫 월결산이 끝날 때까지 hypercare를 유지합니다.

## 9. 관련
- `quick-guide.md` — 퀵가이드
- `../simplification-items.md` — Simplification 상세와 SAP Note
- `/agents/sap-s4-migration-advisor.md` — 경로 추천 에이전트
- `/commands/sap-s4-readiness.md` — Readiness 평가 커맨드
- `/plugins/sap-abap/skills/sap-abap/references/ko/SKILL-ko.md` — Custom Code 대응
