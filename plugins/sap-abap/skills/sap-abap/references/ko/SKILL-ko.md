# SAP ABAP 한국어 전문 가이드

> `plugins/sap-abap/skills/sap-abap/SKILL.md`의 한국어 안내입니다. 코드 예제는 두 벌로 두지 않습니다. 코드는 [`../../SKILL.md`](../../SKILL.md) 3·4장을 그대로 쓰고, 여기서는 판단 기준과 현장 주의점을 다룹니다.

## 1. 환경 확인 — 코드 작성 전

```
□ SAP_BASIS 릴리스? (시스템 → 상태)
□ 패키지의 ABAP 언어 버전? (Standard ABAP / ABAP for Cloud Development)
□ Clean core 목표 레벨? (A 릴리스된 API만 / B classic API 허용 / 없음)
□ 패키지·명명 규칙? (Z* / Y*)
□ 트랜스포트 경로? (DEV → QAS → PRD)
□ 배포 모델? (On-Premise / RISE / Cloud PE)
```

| SAP_BASIS | 제품 | 기억할 문법 한계 |
|---|---|---|
| 702 ~ 731 | ECC EhP5 ~ EhP6 | 인라인 선언, `NEW`, `@` 호스트 변수 불가 |
| 740 | ECC EhP7 | 인라인 선언·생성자 표현식 가능, SP05·SP08에서 확대 |
| 750 | ECC EhP8 | RAP 불가 |
| 755 / 756 / 757 / 758 | S/4HANA 2020 / 2021 / 2022 / 2023 | CDS view entity는 755부터 |
| 816 | S/4HANA 2025 | ABAP Platform 2025 |

릴리스를 모르면 7.40에서 도는 코드로 쓰고, 그렇게 했다고 밝힙니다.

---

## 2. Enhancement — 결정 테이블

위에서부터 보고, 요구사항이 해결되는 첫 줄에서 멈춥니다.

| 순서 | 방법 | 조건 | Clean core 레벨 |
|---|---|---|---|
| 1 | 컨피그 또는 key-user 확장 (커스텀 필드·로직) | S/4HANA, 지원되는 필드·이벤트 | A |
| 2 | On-stack ABAP Cloud (릴리스된 BAdI·API, RAP) | S/4HANA On-Premise·RISE, developer extensibility가 있는 Cloud PE | A |
| 3 | SAP BTP side-by-side | 별도 수명주기·UI·사용자 | A |
| 4 | 릴리스 계약이 없는 BAdI, customer exit (SMOD/CMOD), BAPI | On-Premise / RISE / ECC, 릴리스된 대안 없음 | B |
| 5 | SAP이 만든 explicit enhancement point / section | On-Premise / RISE / ECC | ATC로 확인 |
| 6 | Implicit enhancement, 모디피케이션, SAP 테이블 직접 쓰기 | 최후 수단. 승인과 제거 계획 필수 | D |

- User exit는 S/4HANA On-Premise·RISE에서도 동작합니다. ECC 전용이 아닙니다.
- Cloud PE도 스택 위 커스텀 ABAP이 됩니다. 단, ABAP Cloud와 릴리스된 오브젝트만 씁니다.
- 현장에서 "CBO"는 커스텀 개발 전체를 뜻하고, SAP 앱의 CBO는 Custom Business Object입니다. 어느 쪽인지 먼저 확인합니다.

---

## 3. 코드 패턴에서 자주 틀리는 것

| 패턴 | 주의 |
|---|---|
| BAdI | 구현은 인터페이스 메서드를 채우는 일입니다. `GET BADI`는 내 프로그램이 BAdI를 제공할 때 씁니다. |
| BAPI | `RETURN`의 E·A·X를 확인하고 에러면 `BAPI_TRANSACTION_ROLLBACK`을 부릅니다. 메시지는 전부 넘깁니다. |
| Exit·BAdI·RAP 안 | `COMMIT WORK` / `ROLLBACK WORK` 금지. LUW 주인은 호출한 쪽입니다. |
| ALV | `CL_SALV_TABLE`은 조회용입니다. |
| CDS | `#CHECK`만으로는 권한이 걸리지 않습니다. DCL role을 같이 만듭니다. |
| RAP | UUID 키에는 `numbering : managed`. `create` 권한은 `global`에서만 걸립니다. |
| ABAP Unit | `exp`와 `act`의 타입을 맞춥니다. 변경 전에는 실패하고 변경 후에는 통과해야 합니다. |

---

## 4. 성능·덤프

### Short Dump (ST22)

| 런타임 에러 | 의미 | 수정 방향 |
|-----------|-----------|-----------|
| TIME_OUT ("Time limit exceeded") | 다이얼로그 스텝이 제한 시간을 넘김 | SAT·ST05로 비용 위치 확인 → SQL·중첩 루프 수정 → 대량 처리는 백그라운드·패키지로. 파라미터만 늘리면 원인이 가려짐 |
| TSV_TNEW_PAGE_ALLOC_FAILED | 인터널 테이블 메모리 부족 | 행·컬럼 축소, SQL 집계, `PACKAGE SIZE` |
| MEMORY_NO_MORE_PAGING | SAP paging 영역 부족 | ST02 paging 사용량 확인 |
| UNCAUGHT_EXCEPTION | 클래스 예외를 아무도 잡지 않음 | 대응 가능한 위치에서 해당 클래스만 처리 |
| RAISE_EXCEPTION | `EXCEPTIONS`에 없는 classic 예외 | 예외 추가 후 `sy-subrc` 확인 |
| COMPUTE_INT_ZERODIVIDE 계열 | 0으로 나눔 | 0일 때 업무 의미를 정하고 분기 |
| OBJECTS_OBJREF_NOT_ASSIGNED(_NO) | 초기 참조로 메서드 호출 | 왜 생성되지 않았는지 확인. `IS BOUND`만 넣으면 누락이 숨을 수 있음 |
| CONVT_CODEPAGE | 문자 변환 실패 | 파일의 실제 인코딩을 `OPEN DATASET`에 지정 |
| MESSAGE_TYPE_X | 프로그램이 의도적으로 중단 | 덤프의 메시지 클래스·번호·변수 확인 |

`CHECK sy-tabix MOD 100 = 0.`은 해결책이 아닙니다. 100건 중 99건을 건너뛰어 결과가 틀립니다.

### SQL

- 자재 내역 `MAKTX`는 `MARA`가 아니라 `MAKT`에 있고 언어별로 한 줄씩입니다.
- `FOR ALL ENTRIES`는 기준 테이블이 비면 전체를 읽습니다. `IS NOT INITIAL` 체크가 필수입니다.
- `FOR ALL ENTRIES`는 중복 행을 지웁니다. 건수·금액이 중요하면 전체 키를 SELECT합니다.
- `ORDER BY`가 없으면 순서는 보장되지 않습니다.

---

## 5. S/4HANA 테이블 → 릴리스된 CDS

출처: SAP Cloudification Repository (S/4HANA 2022·2023·2025).

| 테이블 | 후속 CDS | 비고 |
|-----------|----------|------|
| ACDOCA | `I_JournalEntryItem`, `I_GLAccountLineItem` | |
| BKPF / BSEG | `I_JournalEntry` / `I_OperationalAcctgDocItem` | BSEG는 계속 쌓이지만 예외가 있음. 1809부터 감가상각 실행은 BSEG를 갱신하지 않음(SAP Note 2383115). G/L 전체는 ACDOCA나 그 뷰에서 읽음 |
| BSID·BSAD·BSIK·BSAK | SAP이 지정한 후속 없음 | 이제 테이블이 아니라 뷰. `I_CustomerLineItem`·`I_SupplierLineItem`은 릴리스 목록에 없음 |
| MKPF / MSEG | `I_MaterialDocumentHeader_2` / `I_MaterialDocumentItem_2` | `_2` 필수. 테이블에 쓰면 오류 없이 돌지만 효과가 없음 |
| MARA / MAKT | `I_Product` / `I_ProductText`·`I_ProductDescription` | MAKT는 직접 후속 지정 없음 |
| KNA1 / LFA1 | `I_Customer` / `I_Supplier` | 생성·변경은 BP |
| VBAK / VBAP | `I_SalesDocument` / `I_SalesDocumentItem` | |
| EKKO / EKPO | `I_PurchaseOrderAPI01` / `I_PurchaseOrderItemAPI01` | |

쓰기 전에 ADT → Properties → API State로 자기 릴리스에서 확인합니다.

---

## 6. 코드 리뷰

[`../code-review-checklist.md`](../code-review-checklist.md)를 씁니다. 한국 현장에서 추가로 볼 것:

- K-SOX 대상 트랜잭션: 변경 이력(change document)이 남는가. 개발자와 승인자가 분리되어 있는가.
- 개인정보보호법: 주민등록번호·연락처가 로그, 메시지, 엑셀 다운로드에 그대로 나오지 않는가.
- KRW는 소수점이 없습니다. 금액을 직접 100으로 나누거나 곱하는 코드를 확인합니다.
- 한글 파일 인터페이스: 상대 시스템이 UTF-8인지 CP949인지 확인하고 인코딩을 명시합니다.
- 명명 규칙은 고객사 표준 문서를 받아서 따릅니다. 추측하지 않습니다.

---

## 7. 관련 자료

- `../clean-core-patterns.md` — clean core 레벨, 확장 방법, CDS 권한
- `../code-review-checklist.md` — 전체 코드 리뷰 체크리스트
- `../abaplint/README.md` — ECC 7.40, S/4HANA 2023, ABAP Cloud용 abaplint 설정
- `quick-guide.md` — 한국어 퀵가이드
- `/agents/sap-abap-developer.md` — ABAP 리뷰 서브에이전트
- `/commands/sap-abap-review.md` — 코드 리뷰 슬래시 커맨드
