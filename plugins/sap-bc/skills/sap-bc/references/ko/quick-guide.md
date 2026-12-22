# sap-bc 한국어 퀵가이드

> 한국 현장 BC 컨설턴트 특화. 글로벌 영문 Basis 주제는 `sap-basis` 참조.

## 🔑 환경 인테이크 (한국 현장 우선)
1. 배포 형태: On-Prem / RISE / 망분리(폐쇄망)
2. 한국 Localization: 한국 Country Version / 전자세금계산서 / e-Document
3. DB: HANA (한국 로케일 설정 확인) / Oracle (NLS_LANG)
4. SAPGUI 언어: KO / EN / 혼용

## 🇰🇷 한국 특화 이슈 Top 10

### 1. 한글 덤프 (CONVT_CODEPAGE)
- 증상: `CONVT_CODEPAGE` ABAP dump
- 원인: Unicode 변환 실패 (레거시 non-Unicode 시스템)
- 해결: SAP Note 1929350 확인, 파일·RFC의 코드페이지 일치. Oracle `NLS_LANG`은 설치가 정한 값 유지

### 2. STMS Import 에러 8
- 원인: 선행 TR 누락, Dictionary 활성화 오류, 구문 오류
- 로그: `/usr/sap/trans/log/`의 단계별 로그, `ALOG`
- 해결: 원인 오브젝트 수정 후 재import. 한글 텍스트만 안 보이면 KO 언어 설치(SMLT) 확인

### 3. 전자세금계산서 연동 (STRUST)
- 연동 상대 서버의 **CA 체인** 등록
- 전자서명용 공동인증서(구 공인인증서) 발급기관: 한국정보인증 / 코스콤 / 한국전자인증 등
- **TLS 1.2+ 필수** (KISA 가이드)
- Web Dispatcher `ssl/ciphersuites` 강화

### 4. 망분리 환경 Kernel 업그레이드
1. 외부망에서 SAP Launchpad 다운로드
2. SHA256 해시 검증
3. 정보보호팀 승인
4. USB 암호화 반입
5. 내부망 `/usr/sap/<SID>/SYS/exe/` 교체

### 5. SAPGUI 한글 깨짐
- 지원 중인 SAP GUI (8.x)
- Windows "Language for non-Unicode programs" = Korean
- SAP GUI 폰트가 한글을 지원하는지 확인

### 6. K-SOX 권한 재인증
- 정기(예: 분기) PFCG 롤 리뷰와 증빙 보관
- SUIM / S_BCE_68001398 활용
- SoD 매트릭스 관리 (FI/MM)

### 7. 한국 SAPNet OSS
- SAP for Me에서 케이스 접수 (재현 절차는 영어로도 준비)
- 한국 로컬라이제이션 이슈는 한국 지원팀 경유 권장
- Priority Very High (운영 중단)는 24/7 처리 대상

### 8. HANA 한국 로케일
- 정렬은 ABAP `SORT ... AS TEXT` 사용
- CDS 텍스트 뷰는 `@Semantics.language`, `@Semantics.text` 지정
- SAPGUI vs Fiori 한글 표기 차이 주의

### 9. ChaRM 한국어 Workflow
- Urgent Change는 사유와 사후 승인 증빙 필요
- 승인 경로 한국 조직도 매핑 (파트장→팀장→본부장)
- 주말/공휴일 긴급 변경의 승인 대행자 지정

### 10. 한국 SaaS 연동
- 이카운트/비즈플레이/더존 — 레거시 커넥터 다수
- 고객 보안 정책에 맞춘 방화벽/IP 화이트리스트
- Proxy 경유 시 SMICM로그 확인

## 📚 자주 쓰는 T-code
| T-code | 용도 |
|--------|------|
| STRUST | SSL 인증서 관리 |
| SMICM | ICM (HTTP) 모니터 |
| STMS | Transport 관리 |
| PFCG | Role 관리 |
| SUIM | 권한 정보 시스템 |
| SU53 | 권한 실패 추적 |
| SM59 | RFC Destination |
| SM21 | System Log |
| ST22 | 덤프 분석 |
| RZ20 | CCMS (모니터링) |

## ⚠️ 금지 사항
- ❌ 운영 환경 SE16N 직접 편집 (K-SOX 위반)
- ❌ STMS 강제 import (tp unconditional mode 남용)
- ❌ 인증서 개인키를 보호 없이 OS 파일로 저장
- ❌ Kernel 업그레이드 without 백업 + 재시작 테스트

## 📖 관련
- `../../SKILL.md` — 상세 본문
- `sap-basis` — 글로벌 Basis 주제
- `sap-s4-migration` — Kernel/Unicode 변환
