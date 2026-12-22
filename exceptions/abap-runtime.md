# ABAP Runtime Exception Classes (시스템/기술)

ABAP 덤프(ST22)에서 자주 만나는 런타임 오류와, 그에 대응하는 예외 클래스들. 타입 불일치, 처리되지 않은 예외, SQL, 변환, 캐스팅, RFC가 중심입니다.

> ST22 덤프 첫 화면의 **Runtime Error**(예: `CONVT_NO_NUMBER`)와 **Exception**(예: `CX_SY_CONVERSION_NO_NUMBER`)은 서로 다른 이름입니다. 검색할 때는 둘 다 쓰세요. 대응 관계는 ABAP Keyword Documentation 기준입니다.

---

## CX_SY_DYN_CALL_ILLEGAL_TYPE
**카테고리**: ABAP Runtime / 호출 파라미터  
**클래스 계층**: CX_ROOT → CX_DYNAMIC_CHECK → CX_SY_DYN_CALL_ERROR → CX_SY_DYN_CALL_PARAMETER_ERROR → CX_SY_DYN_CALL_ILLEGAL_TYPE

**런타임 오류 이름** (호출 방식에 따라 다름):

| 호출 | Runtime Error |
|------|---------------|
| CALL FUNCTION | `CALL_FUNCTION_CONFLICT_TYPE`, `CALL_FUNCTION_CONFLICT_LENG`, `CALL_FUNCTION_CONFLICT_GEN_TYP` |
| PERFORM | `PERFORM_CONFLICT_TYPE`, `PERFORM_CONFLICT_TAB_TYPE` |
| 동적 CALL METHOD | `DYN_CALL_METH_PARAM_TYPE` |

**발생 조건**:
- 실제 파라미터의 타입이나 길이가 호출되는 모듈의 인터페이스와 다름
- 호출되는 함수/서브루틴의 인터페이스가 바뀌었는데 호출 프로그램을 고치지 않음
- Transport가 일부만 이관되어 두 쪽의 버전이 어긋남

**진단**:
1. **ST22**: 덤프에서 호출한 프로그램과 라인, 문제가 된 파라미터 이름 확인
2. **SE37**: Function Module의 현재 인터페이스와 비교
3. **SE10 / STMS**: 최근 이관된 관련 요청 확인

**해결**:
```abap
" 인터페이스와 같은 타입의 변수에 담아 넘긴다
DATA lv_matnr TYPE matnr.
lv_matnr = lv_input.

CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
  EXPORTING
    input        = lv_matnr
  IMPORTING
    output       = lv_matnr
  EXCEPTIONS
    length_error = 1
    OTHERS       = 2.
```

**예방**:
- SLIN(Extended Program Check)과 ATC는 정적 호출의 인터페이스 불일치를 미리 잡음
- 인터페이스를 바꿀 때는 Where-Used List로 호출처를 함께 고침

**Note 검색**: SAP for Me에서 런타임 오류 이름과 프로그램명으로 검색

---

## CX_SY_NO_HANDLER
**카테고리**: ABAP Runtime / 예외 처리  
**클래스 계층**: CX_ROOT → CX_NO_CHECK → CX_SY_NO_HANDLER  
**런타임 오류 이름**: `UNCAUGHT_EXCEPTION`

**발생 조건**:
- 예외가 발생했는데 어디에서도 CATCH되지 않으면 덤프로 끝남
- 프로시저 인터페이스(RAISING)에 선언하지 않은 예외가 밖으로 나가면 호출 지점에서 `CX_SY_NO_HANDLER`로 바뀜. 원래 예외는 `PREVIOUS` 속성에 있음

**진단**:
1. **ST22**: 덤프의 Exception에서 원래 예외 클래스와 발생 위치 확인
   - `CX_SY_NO_HANDLER`라면 PREVIOUS의 예외가 진짜 원인
2. 원래 예외의 텍스트와 속성으로 업무 원인을 먼저 찾음 (예외 처리 추가는 그다음)

**해결**:
```abap
TRY.
    lo_service->process( ).
  CATCH cx_sy_no_handler INTO DATA(lx_no_handler).
    " 인터페이스에 선언되지 않은 예외: 원래 예외를 꺼낸다
    DATA(lx_cause) = lx_no_handler->previous.
    IF lx_cause IS BOUND.
      MESSAGE lx_cause->get_text( ) TYPE 'I'.
    ENDIF.
ENDTRY.
```
- 근본 해결은 프로시저 안에서 처리하거나 RAISING에 선언하는 것
- `CATCH cx_root`로 모두 잡고 넘어가면 원인이 숨으므로 최상위에서 로그를 남길 때만 사용

**예방**:
- `CX_STATIC_CHECK` 계열은 구문 검사가 경고하므로 무시하지 않음
- 배치 프로그램은 최상위에서 예외를 잡아 Application Log(SLG1)에 남김

**Note 검색**: SAP for Me에서 덤프에 나온 원래 예외 클래스명으로 검색

---

## CX_SY_OPEN_SQL_DB
**카테고리**: ABAP Runtime / Database  
**클래스 계층**: CX_ROOT → CX_DYNAMIC_CHECK → CX_SY_SQL_ERROR → CX_SY_OPEN_SQL_ERROR → CX_SY_OPEN_SQL_DB  
**런타임 오류 이름**: `DBIF_RSQL_SQL_ERROR` (일반 DB 오류), `DBIF_RSQL_INVALID_RSQL` 등

**발생 조건**:
- DB가 SQL 실행 중 오류를 돌려줌 (DB lock 대기 시간 초과, 교착상태, 공간 또는 메모리 부족, 연결 끊김)
- 내부 테이블로 INSERT할 때 키가 중복됨 (ACCEPTING DUPLICATE KEYS 없이)
- SAP 잠금(SM12의 enqueue)은 다른 개념. 이 예외가 아니라 "사용자 &가 처리 중" 같은 메시지로 나타남

**진단**:
1. **ST22**: 덤프의 Database error text와 SQL 코드, 테이블명 확인 (원인은 거의 여기에 있음)
2. **SM21**: 같은 시각의 DB 관련 시스템 로그 확인
3. **DBACOCKPIT / DB02**: 공간, 대기 중인 트랜잭션 확인
4. HANA 메모리 부족이면 HANA 쪽 out-of-memory 덤프도 확인

**해결**:
```
1. DB lock / 교착상태: DBACOCKPIT에서 막고 있는 트랜잭션 확인 → 해당 작업 담당자와 협의 후 종료
2. 공간 부족: DBA에 확장 요청
3. 메모리 부족이나 너무 큰 문장: 선택 조건을 좁히거나 PACKAGE SIZE로 나눠 읽기
4. 키 중복: 중복 데이터를 정리하거나 INSERT 전에 확인
```

```abap
TRY.
    INSERT zexample FROM TABLE @lt_rows.
  CATCH cx_sy_open_sql_db INTO DATA(lx_sql).
    ROLLBACK WORK.
    MESSAGE lx_sql->get_text( ) TYPE 'E'.
ENDTRY.
```

**예방**:
- 대량 변경 작업은 커밋 단위를 나누고 온라인 시간대를 피함
- 자주 쓰는 WHERE 조건은 ST05로 실행 계획을 확인

**관련 Note**: 2000000 (FAQ: SAP HANA Performance Optimization), 2399990 (How-To: Analyzing ABAP Short Dumps in SAP HANA Environments) — HANA DB인 경우

---

## CX_SY_CONVERSION_NO_NUMBER
**카테고리**: ABAP Runtime / 타입 변환  
**클래스 계층**: CX_ROOT → CX_DYNAMIC_CHECK → CX_SY_CONVERSION_ERROR → CX_SY_CONVERSION_NO_NUMBER  
**런타임 오류 이름**: `CONVT_NO_NUMBER`

**발생 조건**:
- 문자 필드를 숫자 타입(i, p, decfloat 등)에 대입하거나 계산에 쓸 때 숫자로 해석되지 않는 값
  - 예: `ABC123`, 천 단위 구분자가 있는 `1,234`, 소수점이 쉼표인 `12,5`
- 공백만 있는 필드는 0으로 처리되므로 이 오류가 나지 않음
- NUMC(n) 타입으로의 대입은 숫자가 아닌 문자를 버릴 뿐 이 예외를 내지 않음 → 덤프 없이 값이 틀어질 수 있음

**진단**:
1. **ST22**: 덤프에서 변환하려던 값과 소스 라인 확인
2. **데이터 소스 확인**
   - File upload (서버 파일은 AL11): 해당 행의 값, 구분자, 헤더 행 포함 여부
   - 사용자 설정: SU01/SU3의 소수점 표기와 파일 형식이 다른지

**해결**:
```abap
DATA lv_amount TYPE p LENGTH 13 DECIMALS 2.

" 예: 파일 형식이 1,234.56 이라고 약속된 경우 천 단위 구분자를 먼저 제거
REPLACE ALL OCCURRENCES OF ',' IN lv_input WITH ''.

TRY.
    lv_amount = lv_input.
  CATCH cx_sy_conversion_no_number cx_sy_conversion_overflow INTO DATA(lx_conv).
    " 0으로 바꿔 넘어가지 말고 오류 행으로 남긴다
    APPEND lx_conv->get_text( ) TO lt_errors.
ENDTRY.
```

**예방**:
- 업로드 프로그램은 전기 전에 전체 행을 검증하고 오류 행 목록을 보여 줌
- 파일의 소수점과 천 단위 표기를 인터페이스 명세에 적음

**Note 검색**: SAP for Me에서 `CONVT_NO_NUMBER`와 프로그램명으로 검색

---

## CX_SY_MOVE_CAST_ERROR
**카테고리**: ABAP Runtime / 참조 할당  
**클래스 계층**: CX_ROOT → CX_DYNAMIC_CHECK → CX_SY_MOVE_CAST_ERROR  
**런타임 오류 이름**: `MOVE_CAST_ERROR`, `MOVE_CAST_ERROR_DYN`

**발생 조건**:
- down cast(`?=` 또는 `CAST`)에서 실제 객체가 대상 클래스나 인터페이스가 아님
- 참조가 아닌 일반 변수의 타입 불일치는 대부분 구문 오류이거나 자동 변환이며, 이 예외가 아님

**진단**:
1. **ST22**: 캐스팅 라인과 실제 객체의 클래스 확인
2. 객체를 만드는 쪽(팩토리, BAdI 구현 등)이 예상한 클래스를 돌려주는지 확인

**해결**:
```abap
" IS INSTANCE OF는 ABAP 7.50 이상
IF lo_parent IS INSTANCE OF zcl_child.
  lo_child = CAST zcl_child( lo_parent ).
ENDIF.

" 7.50 미만
TRY.
    lo_child ?= lo_parent.
  CATCH cx_sy_move_cast_error.
    CLEAR lo_child.
ENDTRY.
```

**예방**:
- 캐스팅이 필요 없도록 공통 인터페이스의 메서드를 사용

**Note 검색**: SAP for Me에서 런타임 오류 이름과 프로그램명으로 검색

---

## RFC 호출 실패 (SYSTEM_FAILURE / COMMUNICATION_FAILURE)
**카테고리**: ABAP Runtime / RFC 호출

RFC 오류는 `CX_*` 클래스가 아니라 미리 정의된 고전 예외 두 개로 처리합니다.

| 예외 | 의미 |
|------|------|
| `COMMUNICATION_FAILURE` | 연결을 맺거나 통신하는 중 실패 |
| `SYSTEM_FAILURE` | 상대 시스템에서 실행 중 덤프나 A/E/X 메시지 발생 |

**런타임 오류 이름** (잡지 않았거나 잡을 수 없는 경우): `CALL_FUNCTION_REMOTE_ERROR`, `CALL_FUNCTION_NO_DEST`(Destination 없음), `CALL_FUNCTION_SIGNON_REJECTED`(로그온 거부), `CALL_FUNCTION_SINGLE_LOGIN_REJ`(Trusted 로그온 거부), `RFC_NO_AUTHORITY`(RFC 권한 없음)

**진단**:
1. **SM59**: Destination의 Connection Test와 Authorization Test
2. **상대 시스템의 ST22**: SYSTEM_FAILURE면 원인은 상대 시스템에 있음
3. **SM21, SMGW**: 통신 오류 시각의 게이트웨이 상태
4. **ST05 (RFC Trace)**: 재현 중에만 켜서 확인

**해결**:
```abap
DATA lv_msg TYPE c LENGTH 255.

CALL FUNCTION 'RFC_PING' DESTINATION lv_dest
  EXCEPTIONS
    communication_failure = 1 MESSAGE lv_msg
    system_failure        = 2 MESSAGE lv_msg
    OTHERS                = 3.
IF sy-subrc <> 0.
  " lv_msg를 로그에 남긴다
ENDIF.
```
- 로그온 거부면 통신 사용자의 잠금, 비밀번호, 유효기간 확인
- 권한이면 상대 시스템에서 S_RFC 확인 (Trusted 연결은 S_RFCACL)

**예방**:
- 모든 RFC 호출에 두 예외를 MESSAGE와 함께 받음
- 데이터를 변경하는 호출은 단순 재시도하면 이중 처리될 수 있으므로 bgRFC/tRFC나 중복 방지 키를 사용

**Note 검색**: SAP for Me에서 런타임 오류 이름으로 검색 (컴포넌트 BC-MID-RFC)

---

**Last Updated**: 2026-12-22  
**Total Entries**: 6  
**Maintenance Cycle**: Semi-annual (ST22 dump analysis)
