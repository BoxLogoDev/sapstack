# Security Exceptions (권한/감사)

> SAP 권한 및 보안 관련 오류 카탈로그

## 카테고리

| 영역 | 화면이나 로그에서 보이는 것 |
|------|----------------|
| 트랜잭션 권한 | `00 172`, SU53 결과 |
| 업무 데이터 권한 | `F5 083`, `M7 120`, `TB 105` 등 모듈별 메시지 |
| 프로그램 내 권한 | `CX_SY_AUTHORIZATION_ERROR` |
| 로그온 | `00 152` |
| K-SOX, 감사 | 메시지로 나오지 않음. 맨 아래 문서 참고 |

---

## 00 172: 트랜잭션 실행 권한 없음

**카테고리**: 권한 / Authorization missing

**메시지**:
```
00 172  You are not authorized to use Transaction &
00 149  No authorization for object &
```

**발생 조건**:
- 사용자 역할(PFCG)에 해당 T-code(S_TCODE)가 없음
- 역할은 있지만 프로파일이 생성되지 않았거나 사용자 비교가 안 됨
- 역할 배정의 유효기간이 지남

**진단**:
- T-code: **SU53** (해당 사용자의 최근 권한 점검 실패 표시)
- T-code: **STAUTHTRACE** (SU53만으로 부족할 때 권한 추적)
- T-code: **SUIM** (사용자 정보 시스템 — 역할/권한 분석)
- T-code: **PFCG** (역할과 프로파일 상태 확인)

**해결**:
1. 오류 직후 같은 사용자가 SU53 실행 → 결과 캡처
2. 요청이 업무에 맞는지 확인하고 적정 역할을 배정하거나 보안 담당이 PFCG에서 역할을 보완
3. **K-SOX 환경**: 권한 부여 워크플로(요청-승인-부여-검증) 준수
4. 다시 로그온한 뒤 재확인

**예방**:
- 신규 사용자 온보딩 체크리스트
- 정기적인 사용자 권한 재인증 (User Access Review)

**Note 검색**: SAP for Me에서 SU53에 나온 권한 객체명으로 검색 (컴포넌트 BC-SEC-AUT)

---

## F5 083 / M7 120 / TB 105: 데이터 범위 권한 없음

**카테고리**: 권한 / 조직 단위, 문서 유형, 테이블

트랜잭션은 열리지만 특정 회사코드, 플랜트, 테이블에서 막히는 경우입니다.

| 메시지 | 문구 | 먼저 볼 권한 객체 |
|--------|------|------------------|
| `F5 083` | You have no authorization for posting in company code & | F_BKPF_BUK |
| `F5 087` | You have no authorization for posting with document type & | F_BKPF_BLA |
| `F5A 094` | No authorization for posting period & & | F_BKPF_BUP |
| `M7 120` | You have no authorization for this transaction in plant & | M_MSEG_WWA, M_MSEG_WWE |
| `M7 121` | You have no authorization for this transaction with movement type & | M_MSEG_BWA, M_MSEG_BWE |
| `TB 105` | No display authorization for Table & | S_TABU_DIS, S_TABU_NAM |

**진단**:
- 실제로 실패한 객체와 값은 SU53 또는 STAUTHTRACE로 확인 (위 표는 출발점)

**해결**:
1. PFCG에서 역할의 조직 레벨(회사코드, 플랜트)이나 필드 값 확인
2. 업무 범위에 맞으면 해당 조직의 파생 역할을 배정. 기존 역할에 `*`를 넣지 않음

---

## CX_SY_AUTHORIZATION_ERROR

**카테고리**: ABAP 런타임 / 권한 체크 실패
**SAP 클래스 계층**: CX_ROOT → CX_NO_CHECK → CX_SY_AUTHORIZATION_ERROR

**발생 조건**:
- 프로그램이 `CALL TRANSACTION ... WITH AUTHORITY-CHECK`로 다른 트랜잭션을 부르는데 사용자에게 권한이 없음
- `AUTHORITY-CHECK OBJECT` 문은 예외를 내지 않음. 결과는 sy-subrc로만 나오므로, 확인하지 않으면 권한 없이도 그대로 진행됨

**진단**:
- ST22: 예외를 잡지 않았으면 덤프에서 호출한 프로그램과 트랜잭션 확인
- SU53으로 실패한 권한 객체 확인

**해결**:
1. 정당한 사용 케이스: PFCG 역할 보강
2. 코드 쪽: 예외를 잡아 사용자에게 권한 없음 메시지를 보여 주도록 수정
3. 부정한 접근 시도로 보이면: 보안 감사 로그(SM20) 검토

```abap
TRY.
    CALL TRANSACTION 'MM03' WITH AUTHORITY-CHECK AND SKIP FIRST SCREEN.
  CATCH cx_sy_authorization_error.
    MESSAGE e172(00) WITH 'MM03'.
ENDTRY.
```

---

## 00 152: 로그온 실패

**카테고리**: 로그온 / 사용자 상태

**메시지**:
```
00 152  Name or password is incorrect (repeat logon)
```

**진단**:
- T-code: **SU01**, **SUIM**에서 잠금 여부, 유효기간, 비밀번호 상태 확인
- RFC/인터페이스 사용자면 SM59의 저장된 로그온 정보와 [abap-runtime.md](abap-runtime.md)의 RFC 항목 확인
- 반복 실패는 SM20(보안 감사 로그)에서 어느 단말/시스템에서 오는지 확인

**해결**:
1. 본인 확인 후 보안 담당이 잠금 해제 또는 비밀번호 초기화
2. 통신 사용자는 옛 비밀번호를 쓰는 곳을 모두 고친 뒤 잠금을 풂 (그러지 않으면 다시 잠김)

---

## 메시지로 나오지 않는 통제 항목

직무 분리(SoD) 충돌, 업무 시간 외 중요 T-code 실행, 감사 로그 누락은 SAP가 화면에 오류로 띄우지 않습니다. 정기 분석으로 찾습니다.

| 항목 | 확인 방법 | 문서 |
|------|----------|------|
| SoD 충돌 | SUIM, GRC Access Control이 있으면 Risk Analysis | `docs/best-practices/authorization-governance.md` |
| 중요 T-code 실행 | SM20 (새 릴리스는 RSAU_READ_LOG) | `docs/compliance/audit-trail.md` |
| 감사 로그 누락 | SM19 필터 설정, 로그 파일 용량과 외부 보관 | `docs/compliance/audit-trail.md` |

**관련 SAP Note**: 539404 (FAQ: Answers to questions about the Security Audit Log)

---

## 한국 특수 사항

### 망분리 환경 권한 처리
- 망마다 SAP 시스템이나 계정이 따로 있으면 어느 시스템의 오류인지 먼저 구분
- 망간 데이터 이동은 회사의 승인 절차를 따름

### 개인정보보호법 대응
- 주민번호 등 고유식별정보는 접근 권한을 분리하고 화면에서 가림 처리
- 개인정보처리시스템 접속기록은 1년 이상 보관. 고유식별정보나 민감정보를 처리하는 등 기준에 해당하면 2년 이상 (개인정보의 안전성 확보조치 기준 제8조)
