---
name: sap-bc
description: >
  This skill handles SAP BC (Basis Component) tasks from the Korean consulting
  field perspective. Use when the user mentions BC, 베이시스, Solution Manager Korea,
  HANA locale, 한국 세금계산서, e-Document, 망분리, KISA, 공인인증서, 공동인증서, 전자서명,
  한국 특수 STMS, PFCG 한국 권한, SM50/SM66 한국어 환경, 한국어 SAPGUI, Unicode
  변환, 한국 고객지원 OSS, 한국 SAP BTP 리전, local 코드 페이지, NLS 설정, SAP
  한국법인 SAPNet. Covers classic Basis topics (STMS, PFCG, SM50, ST22, SM21, SM36,
  performance, authorization, transports) with Korean enterprise specifics layered
  on top — Solman 연동, HANA 한국 로케일, 국내 CDN 연동, 망분리·폐쇄망 배포,
  한국 전자세금계산서 규제, 개인정보보호법 준수, 한국 SAP 계정 SAP OSS 사용법.
allowed-tools: Read, Grep
---

# SAP BC — 한국 BC 컨설턴트 가이드

> **대상 독자**: 한국 SI 현장의 SAP BC(Basis) 컨설턴트, 운영 DBA, 인프라 엔지니어
>
> **글로벌 Basis 주제**는 `sap-basis` 플러그인을 사용하세요. 이 플러그인은 **한국 현장
> 특화 이슈**(망분리, 전자세금계산서, 공인인증, KISA 보안, 한국어 환경)에 집중합니다.

---

## 1. 환경 인테이크 체크리스트

BC 이슈 보고 시 답변 전 아래 항목을 반드시 수집하세요.

| # | 항목 | 질문 예시 |
|---|------|----------|
| 1 | **SAP 릴리스** | ECC 6.0 EhP? / S/4HANA 릴리스 (1909/2020/2021/2022/2023/2025)? |
| 2 | **배포 모델** | On-Premise / RISE / Public Cloud / Private Cloud |
| 3 | **DB 종류** | HANA / Oracle / DB2 / MSSQL (S/4는 HANA 전용) |
| 4 | **OS** | Linux (SLES/RHEL) / Windows / AIX |
| 5 | **SAPGUI 언어 설정** | KO / EN / DE (한글 깨짐 이슈 시 필수) |
| 6 | **네트워크 환경** | 인터넷 연결 가능 / 망분리(폐쇄망) / DMZ 경유 |
| 7 | **Solman 버전** | 7.1 / 7.2 / ChaRM 활성화 여부 |
| 8 | **한국 규제 관련** | 전자세금계산서 / e-Document / 개인정보 마스킹 적용 여부 |

---

## 2. 시스템 관리 (System Administration)

### 프로세스 모니터링 — SM50/SM66

**증상: DIA 프로세스 Long Running**
- SM50 → Process Type = DIA → Status = Running → Time 확인
- 장시간 걸리는 트랜잭션은 ST05 SQL Trace로 원인 파악
- SM50의 Table·Action 컬럼으로 대기 대상 테이블을 확인

**Work Process Dump 분석 (ST22)**
- 한국어 환경에서 자주 발생하는 덤프:
  - `CONVT_CODEPAGE` — 한국어 Unicode 변환 오류 (SAP Note 1929350)
  - `MESSAGE_TYPE_X` — 프로그램이 의도적으로 중단한 덤프. 메시지 클래스·번호와 호출 스택으로 원인 확인 (번역 문제가 아님)
  - `DBIF_RSQL_SQL_ERROR` — DB가 반환한 SQL 오류. 덤프 안의 DB 오류 코드 확인

### 백업/복구 (한국 현장 특화)
- BR*Tools (Oracle)는 한국 대형 금융·제조 현장에 여전히 광범위
- HANA는 Backint 연동 (Commvault·Veeam·IBM Spectrum Protect 국내 리셀러 경유)
- **망분리 환경**: 백업 테이프 반출입 신청 프로세스, 백업 파일 암호화 (KISA 암호모듈 인증)

---

## 3. Transport 관리 (STMS)

### 한국 SI 프로젝트 표준 Landscape
```
DEV (100) → QAS (200) → STG (300) → PRD (400)
```
- DEV: 개발
- QAS: 단위/통합 테스트
- STG: 실사용자 UAT (한국 대기업 표준)
- PRD: 운영

### Transport Release 이슈
**증상: STMS에서 Import가 에러 8로 멈춤**
- tp 로그(`ALOG`, `SLOG`, 단계별 로그) 확인 — `/usr/sap/trans/log/`
- 흔한 원인:
  - 선행 TR 미import로 참조 오브젝트 누락
  - Dictionary 활성화 오류
  - 프로그램 생성 시 구문 오류
- 한글 텍스트만 안 보이면 대상 시스템의 KO 언어 설치(SMLT)를 확인

### ChaRM (Solman)
- 한국어 Workflow 승인 루틴 커스터마이징 사례 많음
- Urgent Change는 사유와 사후 승인 증빙을 남김 (내부회계관리제도 대응)

---

## 4. PFCG 권한 관리 — 한국 특화

### 한국 상장사 내부통제 (K-SOX) 요구사항
- **SoD (Segregation of Duties)**: FI 분개 입력자 ≠ 승인자, 마스터 생성 ≠ 승인
- **권한 Recertification**: 정기(예: 분기) PFCG 롤 재검토
- 관련 T-code: SUIM (사용자 정보), S_BCE_68001398 (복합 조건별 사용자 조회)

### 자주 쓰는 권한 객체
| 객체 | 설명 | 한국 특이점 |
|------|------|------------|
| S_TCODE | T-code 실행 권한 | MIRO·F110은 승인자만 |
| F_BKPF_BUK | 회사코드별 FI 문서 | 한국 법인은 BUKRS=KR01 등 분리 |
| P_ORGIN | HR 인포타입 | 주민번호 마스킹 필수 |
| S_TABU_DIS | 테이블 조회 | SE16N 운영 금지(표준) |

### SU53 분석 요청 시
- 사용자에게 "권한 실패 직후 즉시 /nSU53" 안내
- 캡처 이미지 요청 — 한글 권한 객체 이름은 스크린샷이 가장 정확

---

## 5. 한국 전자세금계산서 / e-Document 연동

### 배경
- 한국은 2011년부터 법인 전자세금계산서 의무화 (부가가치세법)
- SAP 운영 현장에서는 **SAP DRC (Document and Reporting Compliance)** 또는 **국내 전자세금계산서 중계 서비스(예: SmartBill)** 연동

### BC 관점 이슈
- 인증서 저장소: 연동 상대 서버의 CA 체인은 STRUST에 등록. 전자서명용 공동인증서(구 공인인증서, 한국정보인증·코스콤·한국전자인증 등)는 연동 솔루션의 보관 방식을 따름
- **TLS 1.2 이상** 필수 (KISA 가이드) — SAP Web Dispatcher `ssl/ciphersuites` 조정
- XML 전자서명 오류 → SMICM 로그 + SSFA(SSF 애플리케이션 설정)·STRUST 인증서 확인

**SAP Note 참조 키워드**
- Korea e-Tax Invoice, KR Tax Invoice, Country Version Korea
- 관련 Note: **2738889** (Request for activation of South Korea), **2780200** (No ETax Invoice Created for South Korea)

---

## 6. 망분리 / 폐쇄망 환경

### 한국 금융·공공 현장의 제약
- **SAP Marketplace/Support Portal 접근 불가** → Offline Note 다운로드 필요
- SNOTE에서 온라인 다운로드가 안 되면 디지털 서명된 Note 파일(SAR)을 받아 업로드
- SUM/SWPM 미디어를 USB·내부 파일서버 경유 반입

### Kernel 업그레이드 절차 (망분리)
1. 외부망 PC에서 SAP Launchpad → Kernel Download
2. 해시 검증 (SHA256)
3. 보안 승인 (정보보호팀)
4. 내부망 반입 (USB 암호화)
5. `/usr/sap/<SID>/SYS/exe/` 교체 → `sapcontrol -nr <NN> -function StopSystem` / `StartSystem`

---

## 7. HANA DB 한국 로케일 이슈

### 한글 정렬(Collation)
- HANA 기본 정렬은 바이너리(코드포인트) 순서. 한글 음절끼리는 가나다순과 같지만 영문·한자·기호가 섞이면 기대와 다를 수 있음
- 해결: ABAP에서 `SORT ... AS TEXT` (로그온 언어 기준 정렬)

### Code Page
- S/4HANA와 NetWeaver 7.50 이상은 Unicode 전용. 비-Unicode는 구버전 ECC에만 남아 있음
- 레거시 비-Unicode ECC → S/4 마이그레이션 시 **Unicode Conversion (SPUMG)** 선행 필요

### SAPGUI 한글 깨짐
- **증상**: Transaction 화면 한글이 "??" 또는 `·`
- 원인:
  - 지원이 끝난 SAP GUI 버전
  - SAP GUI 폰트 설정이 한글 미지원
  - Windows OS 지역 설정 (`Korean (Korea)`) 미적용
- 해결: 지원 중인 SAP GUI(8.x), 한글 지원 폰트, Windows OS "Language for non-Unicode programs" = Korean

---

## 8. 자주 쓰는 T-code Quick Reference

| T-code | 용도 |
|--------|------|
| SM50 | Work Process 모니터 |
| SM66 | Global Work Process 모니터 |
| ST22 | ABAP Runtime Error (덤프) |
| SM21 | System Log |
| SM36/SM37 | Job 스케줄/모니터 |
| STMS | Transport Management System |
| SCC4 | Client 설정 |
| STRUST | SSL 인증서 |
| STMS_IMPORT | Transport Import Queue |
| SU01/SU10 | User 생성/대량 관리 |
| PFCG | Role 관리 |
| SUIM | 권한 정보 시스템 |
| ST05 | SQL Trace |
| ST06 | OS 리소스 모니터 |
| SMICM | ICM (HTTP) 모니터 |
| SMGW | Gateway 모니터 |
| SM59 | RFC Destination |
| BD54 | Logical System |
| SWPM (T-code 아님) | Software Provisioning Manager, OS에서 실행 |
| SUM (T-code 아님) | Software Update Manager (업그레이드), OS에서 실행 |

---

## 9. 표준 응답 형식

BC 이슈 답변은 반드시 다음 구조를 따릅니다 (루트 원칙 — 글로벌 sap-basis와 동일):

**Issue → Root Cause → Check (T-code + Table/Field) → Fix (Steps) → Prevention → SAP Note**

예시:
- **Issue**: 레거시 인터페이스 실행 중 `CONVT_CODEPAGE` 덤프
- **Root Cause**: 외부 파일의 문자가 지정한 코드페이지로 변환되지 않음
- **Check**: ST22의 소스 위치와 변환 코드페이지, 파일의 실제 인코딩, `OPEN DATASET ... ENCODING` 지정
- **Fix**: 파일 인코딩과 프로그램의 코드페이지를 일치시키고 재처리
- **Prevention**: 인터페이스 표준을 UTF-8로 통일
- **SAP Note**: 1929350 (CONVT_CODEPAGE dump after Unicode conversion)

---

## 10. 관련 참고 자료

- `references/ko/quick-guide.md` — 이 모듈 한국어 퀵가이드
- `sap-basis` 플러그인 — 글로벌 영문 Basis 주제 (본 플러그인과 상호 보완)
- `sap-abap` 플러그인 — ABAP 성능·덤프 분석 (BC가 같이 다루는 영역)
- `sap-s4-migration` 플러그인 — Unicode 변환, Kernel 업그레이드, Simplification
