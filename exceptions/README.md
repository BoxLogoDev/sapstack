# SAP Exception Class Catalog (sapstack Operations)

## 목적

사용자가 화면이나 로그에서 본 오류를 메시지 번호나 런타임 오류 이름으로 찾아, 확인할 T-code와 테이블, 해결 절차로 이어 주는 카탈로그입니다. Evidence Loop에서 근본 원인(RCA, Root Cause Analysis)을 좁힐 때 씁니다.

본 카탈로그는:
- **ABAP 개발**이 아니라 **ERP 운영/시스템 진단**을 대상으로 합니다
- 메시지 클래스, 번호, 문구 또는 예외 클래스가 공개 자료로 확인된 항목만 담습니다
- 각 항목마다 **발생 조건 → 진단 방법 → 해결 절차**를 적습니다

---

## 무엇으로 찾나

| 사용자가 본 것 | 무엇인가 | 예시 |
|---------------|---------|------|
| 화면 아래 메시지, 메시지 상세의 `Message no. F5201` | T100 메시지. 앞이 메시지 클래스, 뒤 세 자리가 번호 | `F5 201`, `M7 021`, `VL 150` |
| 덤프 화면 (ST22) | 런타임 오류 이름과 예외 클래스 | `CONVT_NO_NUMBER` / `CX_SY_CONVERSION_NO_NUMBER` |
| IDoc 상태 | 상태 코드 + T100 메시지 | 상태 51 + `F5 201` |

FI, MM, SD의 전통적인 트랜잭션은 T100 메시지를 띄웁니다. `CX_*` 예외 클래스는 주로 ABAP 덤프와 통합/프로그램 오류에서 보입니다. 메시지 원문은 SE91이나 테이블 T100에서 확인할 수 있습니다.

---

## SAP 예외 분류 체계 (CX_* Hierarchy)

모든 예외 클래스의 최상위는 `CX_ROOT`이고, 바로 아래 세 클래스가 예외를 어떻게 선언하고 검사하는지를 정합니다:

```
CX_ROOT
├─ CX_STATIC_CHECK   처리(CATCH)하거나 RAISING에 선언해야 함. 구문 검사가 미리 확인하고 경고
│  └─ CX_AI_SYSTEM_FAULT
│
├─ CX_DYNAMIC_CHECK  밖으로 내보내려면 RAISING에 선언해야 함. 구문 검사가 아니라 실행 중에 확인
│  ├─ CX_SY_CONVERSION_ERROR
│  │  └─ CX_SY_CONVERSION_NO_NUMBER
│  ├─ CX_SY_DYN_CALL_ERROR
│  │  └─ CX_SY_DYN_CALL_PARAMETER_ERROR
│  │     └─ CX_SY_DYN_CALL_ILLEGAL_TYPE
│  ├─ CX_SY_SQL_ERROR
│  │  └─ CX_SY_OPEN_SQL_ERROR
│  │     └─ CX_SY_OPEN_SQL_DB
│  └─ CX_SY_MOVE_CAST_ERROR
│
└─ CX_NO_CHECK       항상 선언된 것으로 봄. 어느 프로시저에서나 밖으로 나올 수 있음
   ├─ CX_SY_NO_HANDLER
   └─ CX_SY_AUTHORIZATION_ERROR
```

선언하지 않은 예외가 프로시저 밖으로 나가면 `CX_SY_NO_HANDLER`로 바뀌고, 끝까지 잡지 않으면 `UNCAUGHT_EXCEPTION` 등의 덤프가 됩니다.

---

## 카탈로그 구조

본 디렉토리의 파일 구성:

| 파일 | 항목 수 | 내용 |
|------|--------|------|
| `financial.md` | 8 | FI 메시지: 번호범위, 기간, 계정, 중복, 계정결정, 원가센터, 회사간 거래 |
| `logistics.md` | 7 | MM/SD 메시지: 자재, 저장위치, 검사재고, 재고 부족, 유효기한, 신용, 납품 |
| `abap-runtime.md` | 6 | ABAP 런타임 오류와 예외 클래스 (ST22 단기 덤프) |
| `integration.md` | 6 | Web Service, IDoc, RFC, OData, CPI |
| `security.md` | 4 | 권한, 로그온 메시지와 K-SOX 문서 안내 |

---

## sapstack Evidence Loop에서의 활용

예를 들어 사용자가 "FB01에서 전표 입력 안 됨"이라고 보고하면:

1. **번호 확인**: 화면 캡처나 문구에서 메시지 번호를 찾음 → `F5 150`
2. **카탈로그 조회**: `exceptions/financial.md`의 `F5 150` 항목
3. **진단 제시**:
   - T-code: FBN1 (전표 번호범위 정의), OBA7 (전표유형)
   - 테이블: NRIV (OBJECT = `RF_BELEG`)
   - 가능한 원인: 해당 회계연도 번호범위 구간 없음
4. **확인**: 담당자가 FBN1에서 직접 확인한 뒤 조치

번호가 없으면 번호부터 요청합니다. 메시지를 더블클릭하면 상세 화면에 메시지 클래스와 번호가 나옵니다.

---

## 예외 항목 포맷 (Template)

```markdown
## F5 150: 전표 번호범위 없음
**카테고리**: FI / 전표 관리

**메시지**: 메시지 클래스 + 번호 + 영문 원문 (덤프면 런타임 오류 이름과 예외 클래스, 클래스 계층)

**발생 조건**: 어떤 데이터나 설정에서 나오는지

**진단**: 확인할 T-code, 테이블, 필드

**해결**: 단계별 절차

**예방**: 재발 방지

**Note 검색**: 번호를 확인하지 못한 Note는 적지 않고 검색어를 적음
```

---

## 유지보수

### 기여 방법
새 항목을 추가할 때:
```
1. 메시지 원문을 SE91/T100 또는 공개 자료에서 확인 (확인하지 못한 번호, 클래스 이름은 넣지 않음)
2. 해당 카테고리 파일에 항목 추가 (발생 조건, 진단 T-code, 해결 절차)
3. 원인 비율 같은 숫자는 출처가 있을 때만 적음
4. Pull Request 생성 → Review → Main 병합
```

---

## 참고 자료

### SAP 공식
- [ABAP Keyword Documentation - Exception Categories](https://help.sap.com/http.svc/rc/abapdocu_752_index_htm/7.52/en-US/abenexception_categories.htm)

### sapstack 관련
- `AGENTS.md` — 진단 에이전트 능력
- `hooks/` — 자동 감지 훅 설정

---

**Last Updated**: 2026-12-22  
**License**: MIT (sapstack v2.0.0+)
