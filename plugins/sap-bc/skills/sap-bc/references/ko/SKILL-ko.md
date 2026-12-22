# SAP BC 한국어 전문 가이드 (한국 BC 컨설턴트 특화)

> `plugins/sap-bc/skills/sap-bc/SKILL.md`의 한국어 병렬 버전.
>
> **BC = Basis 한국 버전**입니다. 글로벌 Basis 주제는 `sap-basis` 플러그인, 이 파일은 **한국 현장 특화**를 다룹니다.

## 1. 환경 인테이크

한국 BC 이슈 보고 시 아래를 반드시 수집:

1. **SAP 릴리스** (ECC EhP / S/4HANA 연도)
2. **배포 형태**:
   - On-Premise (100% 사내)
   - RISE with SAP (Private Cloud)
   - **망분리** (폐쇄망, 금융·공공)
3. **DB**: HANA (한국 로케일 확인) / Oracle (NLS_LANG)
4. **SAPGUI 언어**: KO / EN / 혼용
5. **한국 Localization**:
   - 한국 Country Version 활성화 여부
   - 전자세금계산서 연동 (Provider?)
   - 원천세 사용
6. **K-SOX 대상** (상장사 여부)
7. **Solman 연동**: 7.1/7.2, ChaRM

---

## 2. 한국 특화 이슈 Top 15

### 2-1. 한글 덤프 (CONVT_CODEPAGE)
- **증상**: `CONVT_CODEPAGE` ABAP dump
- **원인**: Unicode 변환 실패, non-Unicode 잔재
- **해결**:
  - SAP Note 1929350 확인 (CONVT_CODEPAGE dump after Unicode conversion)
  - 외부 파일·RFC 상대의 코드페이지 일치
  - Oracle `NLS_LANG`은 설치가 정한 값 유지 (임의 변경 금지)
  - 문제 Z-프로그램의 `SE38 → Program Attributes → Unicode` 체크

### 2-2. STMS Import 에러 8
- **원인**: 선행 TR 누락, Dictionary 활성화 오류, 프로그램 구문 오류
- **로그**: `/usr/sap/trans/log/`의 단계별 로그, `ALOG`(단계별 Return Code)
- **해결**:
  - 로그의 오브젝트를 수정한 TR 추가 후 재import
  - 한글 텍스트만 안 보이면 KO 언어 설치(SMLT) 확인
  - tp/R3trans 버전은 커널과 함께 관리

### 2-3. 전자세금계산서 연동 (STRUST)
- 연동 상대 서버의 CA 체인을 STRUST에 등록
- 전자서명용 공동인증서(구 공인인증서) 발급기관 예:
  - **한국정보인증 (KICA)**
  - **코스콤 (KOSCOM)**
  - **한국전자인증 (CrossCert)**
- **TLS 1.2+** 필수 (KISA 가이드)
- Web Dispatcher `ssl/ciphersuites` 강화
- 인증서 유효기간 확인과 사전 갱신

### 2-4. 망분리 환경 Kernel 업그레이드
절차:
1. 외부망 PC에서 SAP Launchpad 접속
2. Note + Kernel 다운로드
3. **SHA256 해시 검증**
4. 정보보호팀 승인 (Ticket)
5. **USB 암호화** 반입
6. 내부망 서버 `/usr/sap/<SID>/SYS/exe/` 교체
7. `sapcontrol -nr <NN> -function StopSystem` → `StartSystem`

### 2-5. SAPGUI 한글 깨짐
- **증상**: Transaction 화면 한글 "??" 또는 `·`
- **원인**:
  - 지원이 끝난 SAP GUI 버전
  - Windows "Language for non-Unicode programs" 미설정
  - 한글을 지원하지 않는 폰트 선택
- **해결**:
  - 지원 중인 SAP GUI (8.x)로 업그레이드
  - Windows OS "Language for non-Unicode programs" = **Korean**
  - SAPGUI i18n font 설정
  - Server-side: `zcsa/installed_languages`에 한국어(3) 포함 확인

### 2-6. K-SOX 권한 재인증
- **정기**(예: 분기) PFCG 롤 리뷰와 증빙 보관
- **SUIM** 활용 Report
- **S_BCE_68001398** — 복합 조건별 사용자 조회
- SoD 매트릭스 관리 (FI/MM 주요)
- 분기별 SoD 위반 리포트

### 2-7. 한국 SAPNet OSS
- SAP for Me에서 케이스 접수 (재현 절차는 영어로도 준비)
- 한국 Localization 이슈는 **한국 지원팀 경유** 권장
- Priority Very High (운영 중단): 24/7 처리 대상
- 한국 파트너 네트워크 (SAP Korea Partner)

### 2-8. ChaRM 한국어 Workflow
- **Urgent Change**는 사유와 사후 승인 증빙 필요
- 승인 경로: 사내 위임전결 규정에 맞춤
- 주말·공휴일 긴급 변경의 승인 대행자 지정
- K-SOX 감사 대상 문서

### 2-9. HANA 한국 로케일
- 기본 정렬은 바이너리(코드포인트) 순서 — 한글·영문·한자가 섞이면 기대와 다를 수 있음
- ABAP에서 `SORT ... AS TEXT` 사용
- CDS 텍스트 뷰: 언어 필드에 `@Semantics.language: true`, 텍스트 필드에 `@Semantics.text: true`
- 텍스트 테이블 언어 키: `SPRAS` / `LANGU`

### 2-10. Code Page
- 한국은 Unicode (UTF-8/UTF-16) 표준
- S/4HANA와 NetWeaver 7.50 이상은 Unicode 전용
- **SPUMG (Unicode Conversion 준비)** — 레거시 변환
- ECC → S/4 마이그레이션 시 Unicode 선행 필수

### 2-11. 한국 SaaS 연동
- **이카운트 ERP** (중소기업)
- **비즈플레이** (경비지출관리)
- **더존 Smart A/iCUBE** (ERP/그룹웨어)
- **SmartBill** (전자세금계산서)
- 대부분 **커스텀 RFC 또는 REST** 연동

### 2-12. 한국 은행 연동
- **펌뱅킹 API** (은행별)
- 국내 은행은 **MT940** 대신 펌뱅킹 고정길이 전문 등 은행별 형식이 많음
- 외국계 은행·글로벌 계좌는 MT940 / camt.053 가능
- **금융결제원(KFTC)** 공동망 형식 일부 사용
- DMEE Tree가 은행별로 다름
- 자동이체 (CMS), 가상계좌 발급 커스텀 다수

### 2-13. 4대보험 EDI
- **국민연금공단**
- **국민건강보험공단**
- **근로복지공단** (고용·산재)
- **연말정산 간소화** (국세청)
- 표준 EDI 형식, 한국 지정 프로토콜

### 2-14. KISA 보안 가이드
- **TLS 1.2 이상** 필수
- **암호화**: KISA 권고 알고리즘 (AES, SEED, ARIA 등)
- **접속기록 보관**: 1년 이상, 5만 명 이상·고유식별정보·민감정보 처리 시 2년 이상
- **개인정보 마스킹**: 주민번호 등
- 정기 모의해킹

### 2-15. 금융권 추가 규제
- **전자금융거래법** 준수
- **금융보안원** 가이드
- **이중화·장애대응** 요구
- **외부위탁** 보고 의무

---

## 3. 자주 쓰는 T-code

| T-code | 용도 |
|--------|------|
| **STRUST** | SSL 인증서 관리 (CA 체인 관리) |
| **SMICM** | ICM (HTTP) 모니터 |
| **STMS** | Transport 관리 |
| **PFCG** | Role 관리 (K-SOX) |
| **SUIM** | User Information System |
| **SU53** | 권한 실패 추적 |
| **SM59** | RFC Destination |
| **SM21** | System Log (한국 시간대 확인) |
| **ST22** | 덤프 분석 (한글 덤프 빈번) |
| **RZ20** | CCMS (모니터링) |
| **SE16** | 테이블 조회 (K-SOX: 편집 금지) |
| **SCC4** | Client 설정 |
| **SNOTE** | Note 적용 (망분리: offline) |

---

## 4. 한국 현장 운영 체크리스트

### 월간
- [ ] STMS Queue 정리
- [ ] Transport 승인 문서화
- [ ] Backup 검증
- [ ] Patch Note 리뷰
- [ ] Performance 리포트

### 분기별
- [ ] **PFCG 롤 재인증** (K-SOX)
- [ ] SoD 위반 점검
- [ ] 공동인증서·SSL 인증서 만료 체크
- [ ] 재해복구 훈련
- [ ] Audit Trail 리포트

### 연간
- [ ] **K-SOX 평가**
- [ ] **외부 감사 대응**
- [ ] Kernel Upgrade 계획
- [ ] 용량 계획 (Capacity)
- [ ] 재해복구 훈련 (전면)

---

## 5. 표준 응답 형식

```
## Issue
## Root Cause
## Check (T-code + Table.Field)
## Fix (한국 현장 제약 고려)
## Prevention
## SAP Note (data/sap-notes.yaml 확인)
```

---

## 6. 글로벌 sap-basis와의 관계

**BC = Basis 한국 버전**임을 다시 강조:

| 차원 | `sap-basis` | `sap-bc` |
|------|------------|----------|
| 기능 영역 | Basis 공통 | **동일** |
| 언어 | 영문 | 한국어 + 영문 키워드 |
| 추가 주제 | - | **한국 특화 15개 + Korean OSS** |

**두 플러그인은 보완재** — 한국 프로젝트는 **둘 다 설치** 권장.

---

## 7. 자주 참조하는 SAP Note

- **2447563** — Basic check points for Garbled Characters issue in SAPGUI
- **1929350** — CONVT_CODEPAGE dump after Unicode conversion
- **2738889** — Request for activation of South Korea
- **2780200** — No ETax Invoice Created for South Korea
- **2253549** — The SAP Security Baseline Template

한국 원천세·사업장·연말정산, STMS, PFCG 관련 Note는 SAP for Me에서 "Korea"와 업무 키워드, 또는 오류 메시지로 검색합니다.

## 8. 관련

- `quick-guide.md` — 퀵가이드
- `/plugins/sap-basis/skills/sap-basis/SKILL.md` — 글로벌 Basis 베이스라인
- `/agents/sap-basis-consultant.md` — 장애 라우팅
- `/commands/sap-transport-debug.md` — STMS 디버그
- `/commands/sap-korean-tax-invoice-debug.md` — 전자세금계산서
- `/commands/sap-performance-check.md` — 성능 점검
