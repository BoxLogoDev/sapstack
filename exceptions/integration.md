# Integration Exceptions (RFC / IDoc / OData / CPI)

> SAP 통합 시나리오에서 자주 발생하는 오류 카탈로그

## 카테고리

| 영역 | 화면이나 로그에서 보이는 것 |
|------|----------|
| Web Service / Proxy | `CX_AI_SYSTEM_FAULT`, `CX_AI_APPLICATION_FAULT` |
| RFC | `COMMUNICATION_FAILURE`, `SYSTEM_FAILURE`, `RESOURCE_FAILURE` |
| IDoc | 상태 51 (전기 안 됨), 52 (일부만 전기됨), 53 (전기됨), 56 (오류 있는 IDoc) + 메시지 번호 |
| OData | HTTP 4xx/5xx, `/IWBEP/*`, `/IWFND/*` 메시지 |
| CPI | Message Processing Log의 Failed 상태와 오류 문구 |

---

## CX_AI_SYSTEM_FAULT

**카테고리**: ABAP Proxy / Web Service 호출 실패
**SAP 클래스 계층**: CX_ROOT → CX_STATIC_CHECK → CX_AI_SYSTEM_FAULT

**발생 조건**:
- ABAP Proxy나 Web Service 호출에서 기술 오류가 남 (연결 실패, HTTP 오류, 논리 포트 없음, 인증 실패, SSL 인증서 문제)
- 상대 서비스가 정의해 둔 업무 오류를 돌려주면 `CX_AI_APPLICATION_FAULT` 계열이며, 이쪽은 데이터를 봐야 함

**진단**:
- 예외의 오류 텍스트에 HTTP 코드나 SOAP 오류가 있는지 먼저 확인
- T-code: SOAMANAGER (논리 포트 설정과 ping)
- T-code: SRT_UTIL (Web Service 오류 로그와 추적), SRT_MONI (메시지 모니터)
- T-code: SXMB_MONI (PI/PO 경유 Proxy 메시지)
- T-code: SM59 (HTTP destination), STRUST (인증서)

**해결**:
1. 논리 포트가 없거나 기본 포트가 없으면 SOAMANAGER에서 생성/지정 (시스템별 설정)
2. HTTP 401이면 인증 정보, 403이면 권한, 5xx면 상대 시스템 로그 확인
3. SSL 오류면 STRUST에 상대 서버의 인증서 체인 등록과 만료일 확인
4. 망분리 환경: 방화벽에서 대상 호스트와 HTTPS 포트가 열렸는지 확인

**예방**:
- 인증서 만료일을 미리 점검
- 호출 코드에서 `CX_AI_SYSTEM_FAULT`와 업무 오류를 나눠 처리하고 로그를 남김

**Note 검색**: SAP for Me에서 `CX_AI_SYSTEM_FAULT`와 오류 텍스트로 검색

---

## IDoc 상태 51 (Application document not posted)

**카테고리**: IDoc / 적용 오류

**발생 조건**:
- IDoc 수신 후 업무 전표를 전기하는 단계에서 오류
- 마스터 데이터 부족, 권한 부족, 닫힌 기간, 업무 규칙 위반

**진단**:
- T-code: WE05 (IDoc 목록), WE02 (IDoc 표시)
- 상태 51에 붙은 메시지 클래스와 번호가 실제 원인 (테이블 EDIDS의 STAMID, STAMNO). 예: `F5 201`이면 [financial.md](financial.md)의 기간 항목
- 테이블: EDIDC (IDoc Header), EDIDS (Status), EDID4 (Segments)

**해결**:
1. 원인(마스터, 기간, 권한, 설정)을 고치고 BD87로 재처리
2. 데이터 자체가 틀렸으면 송신 쪽에서 고쳐 다시 보내는 것이 원칙. 급하면 WE02에서 세그먼트를 수정하고(수정 이력이 상태로 남음) BD87로 재처리
3. WE19는 기존 IDoc을 본떠 새 테스트 IDoc을 만드는 도구이므로 운영에서 쓰면 전표가 이중 전기될 수 있음
4. 상태 52(일부만 전기됨)는 이미 전기된 부분을 확인한 뒤 처리

**예방**:
- 상태 51, 56 건수를 정기 점검하고 담당자에게 알림
- 송신 쪽에 결과를 돌려주려면 ALEAUD 메시지 구성

**Note 검색**: SAP for Me에서 상태 51에 붙은 메시지 번호로 검색

---

## IDoc 상태 56: E0 332 / B1 031 (Partner Profile 없음)

**카테고리**: IDoc / 수신 설정

**메시지**:
```
E0 332  EDI: Partner profile not available
B1 031  No (active) partner profile: sender & & &, message type &
```

**발생 조건**:
- 보낸 파트너와 메시지 유형의 수신 Partner Profile이 없거나 비활성
- 제어 레코드의 파트너 번호, 유형, 역할, 메시지 변형/기능이 설정과 다름

**진단**:
- T-code: WE02에서 제어 레코드의 송신 파트너 값 확인
- T-code: WE20에서 같은 값의 수신 파라미터가 있는지 확인 (테이블 EDP21)

**해결**:
1. WE20에 수신 파라미터(메시지 유형, 프로세스 코드)를 추가하거나 송신 쪽의 파트너 값을 고침
2. BD87로 재처리

**Note 검색**: SAP for Me에서 `E0 332`로 검색

---

## RESOURCE_FAILURE / RFC 자원 부족

**카테고리**: RFC / 자원 부족

**발생 조건**:
- 병렬 RFC(aRFC)를 보내는데 서버 그룹에 쓸 수 있는 대화 작업 프로세스가 없음 → 예외 `RESOURCE_FAILURE`
- 동기 RFC가 몰려 대화 작업 프로세스가 모두 사용 중이면 응답이 느려지거나 시간 초과

**진단**:
- T-code: SM50, SM66 (Work Process 상태, 어떤 사용자/프로그램이 잡고 있는지)
- T-code: ST06 (시스템 부하)
- T-code: SM58 (tRFC), SMQ1/SMQ2 (qRFC), SBGRFCMON (bgRFC) 적체

**해결**:
1. 원인이 되는 대량 작업을 멈추거나 병렬 수를 줄임
2. SM50에서 멈춘 프로세스는 원인을 확인한 뒤 Basis가 종료
3. 병렬 처리용 RFC 서버 그룹의 한도 조정. 작업 프로세스 수(rdisp/wp_no_dia)는 메모리와 함께 검토

**예방**:
- 병렬 프로그램은 `RESOURCE_FAILURE`를 받으면 기다렸다가 다시 보내도록 작성
- 부하 분산 (로그온 그룹)

**Note 검색**: SAP for Me에서 `RESOURCE_FAILURE`로 검색 (컴포넌트 BC-MID-RFC)

---

## /IWBEP/CM_MGW_RT 053: OData $batch Changeset 오류

**카테고리**: OData / Batch 요청 실패

**메시지**:
```
/IWBEP/CM_MGW_RT 053  Default changeset implementation allows only one operation
/IWBEP/CM_MGW_RT 050  Rejected because of error during changeset processing
```

**발생 조건**:
- 한 Changeset에 변경 작업을 여러 개 넣었는데 서비스가 기본 구현을 그대로 씀 (053)
- Changeset은 전부 성공하거나 전부 취소되므로, 한 작업이 실패하면 같은 Changeset의 나머지도 거부됨 (050)
- 취소 범위는 그 Changeset까지. $batch 안의 다른 Changeset과 조회는 따로 처리됨

**진단**:
- T-code: /IWFND/ERROR_LOG (Gateway 에러 로그)
- T-code: /IWFND/TRACES
- 응답 본문의 부분별 상태 확인. OData V2의 $batch는 전체가 202로 와도 안쪽 작업이 실패했을 수 있음

**해결**:
1. 053: 함께 묶을 필요가 없으면 작업마다 Changeset을 나눔. 묶어야 하면 데이터 제공 클래스(DPC_EXT)에서 `CHANGESET_BEGIN`, `CHANGESET_END` 메서드를 재정의
2. 050: 같은 Changeset에서 처음 실패한 작업의 메시지를 찾아 해결
3. 요청 전체가 403이면 권한이나 CSRF 토큰, 400이면 요청 형식 확인

**예방**:
- 함께 성공해야 하는 작업만 한 Changeset으로 묶음

**Note 검색**: SAP for Me에서 `/IWBEP/CM_MGW_RT 053`으로 검색

---

## CPI iFlow Processing Error

**카테고리**: SAP Cloud Integration / 메시지 처리 실패

**발생 조건**:
- 메시지 매핑 실패 (매핑, XSLT, Groovy 오류)
- Receiver 시스템 응답 없음 또는 HTTP 오류
- 자격증명이나 인증서 만료

**진단**:
- Web UI: Monitor → Message Processing에서 Failed 메시지와 오류 문구 확인
- 로그 레벨: 운영은 Info. Trace는 메시지 내용까지 남기며 켠 뒤 10분이 지나면 이전 레벨로 돌아감

**해결**:
1. 실패 메시지의 오류 문구와 실패한 단계(Step)를 확인
2. 매핑 오류: 테스트 환경에서 Trace를 켜고 단계별 메시지 내용을 비교
3. Receiver의 401/403: Security Material의 자격증명과 상대 시스템 권한 확인
4. 연결 오류: Connectivity Tests로 호스트, 인증서 확인

**예방**:
- 실패 메시지 알림 구성
- 재처리해도 이중 전기되지 않도록 메시지 ID 기준으로 중복을 막음

**Note 검색**: SAP for Me에서 Message Processing Log의 오류 문구로 검색 (컴포넌트 LOD-HCI-PI)
