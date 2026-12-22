# 시나리오 5 — 한글 Unicode 변환 덤프 (CONVT_CODEPAGE)

## 🎬 상황
레거시 ECC 6.0 (non-Unicode)을 Unicode로 변환한 뒤 S/4HANA 2023으로 가는 프로젝트. S/4HANA는 Unicode만 지원하므로 Unicode 변환이 먼저다. 한글 Short Text가 포함된 Custom Z-프로그램에서 `CONVT_CODEPAGE` 덤프 빈번. 망분리 환경, 한국 금융권.

## 💬 사용자 질문
```
Unicode 변환 후 일부 Z-프로그램에서 한글 덤프가 납니다.
CONVT_CODEPAGE 에러인데, 망분리 환경이라 SAP Support Portal 접근이 어렵습니다.
```

## 🤖 추천 위임
**sap-bc 플러그인**이 자동 활성화 (키워드: 한글, 망분리, 덤프)
또는 `sap-basis-consultant` 에이전트 덤프 플로우.

### 한국 특화 진단

```markdown
## 🔍 Issue
Non-Unicode → Unicode 변환 후 한글 Short Text 처리 코드에서 CONVT_CODEPAGE

## 🧠 Root Cause
1. **Z-프로그램의 string/C 타입 혼용** — Unicode 환경에서 불일치
2. **OPEN DATASET의 코드페이지 불일치** — 기존 EUC-KR 파일을 UTF-8로 읽는 경우 등
3. **Character vs Byte length 가정** — 한글 2바이트 가정 코드
4. **외부 시스템(RFC·파일) 코드페이지** vs 서버 불일치

## ✅ Check
1. **ST22** → 덤프 선택 → Source line + Active callstack
2. **SE80** → 문제 Z-프로그램 → Unicode checkbox 확인 (Program Attributes)
3. **SCP** → Code page 설정 (4110 = UTF-8, 4102/4103 = UTF-16)
4. `disp+work -v` → Kernel Unicode 상태
5. OS: `echo $NLS_LANG` (Oracle 기반인 경우)

## 🛠 Fix — 한국 망분리 환경

### Offline Note 확보 (망분리 핵심)
1. **외부망 PC**에서 SAP for Me 접속
2. Note **1929350** (Unicode 변환 후 CONVT_CODEPAGE 덤프) 다운로드
3. Oracle 기반이면 `NLS_LANG Oracle`로 추가 검색
4. SHA256 해시 검증
5. USB 암호화 반입 → 내부 **SNOTE**에 수동 업로드

### Code Fix 패턴
```abap
" 나쁜 예 (non-Unicode 가정)
DATA: lv_text(80) TYPE C.    " Unicode에서는 80바이트가 아니라 80문자
OPEN DATASET file FOR INPUT IN TEXT MODE ENCODING DEFAULT.
READ DATASET file INTO lv_text.    " 파일이 EUC-KR이면 CONVT_CODEPAGE

" 좋은 예 (파일의 실제 인코딩을 지정)
DATA: lv_text TYPE STRING.
OPEN DATASET file FOR INPUT IN TEXT MODE ENCODING UTF-8.
IF sy-subrc = 0.
  READ DATASET file INTO lv_text.
  CLOSE DATASET file.
ENDIF.
" 기존 한글 코드페이지 파일은 IN LEGACY TEXT MODE CODE PAGE로 연다
```

### 시스템 레벨 설정
1. **RZ10** → DEFAULT profile → 언어 파라미터 확인:
   ```
   zcsa/installed_languages = 3E    (3 = Korean, E = English)
   zcsa/system_language = E
   ```
2. 재시작 (망분리 승인 필수)

### SAPGUI 클라이언트
- SAP이 지원하는 SAPGUI 버전 사용
- Windows OS "Language for non-Unicode programs" = Korean
- Fonts: i18n font 설정

## 🛡 Prevention

### 개발 단계
1. 모든 Z-프로그램은 **Unicode checkbox 활성화** 강제
2. ATC (ABAP Test Cockpit)에 Unicode check 포함
3. Code review 시 `C` type + 고정 길이 패턴 금지

### 마이그레이션 프로세스
1. **SPUMG**로 변환 전 스캔 (다국어 코드페이지 할당), 변환 후 **SUMG**로 보정
2. **UCCHECK**로 Z-프로그램 Unicode 구문 점검
3. DEV → QAS 단계별 검증 (운영 직전 발견 금지)

### 망분리 운영 체크리스트
- [ ] Offline Note 라이브러리 내부 유지 (월간 업데이트)
- [ ] Kernel 업그레이드 SOP 문서화
- [ ] 한글 로케일 파라미터 기준 문서
- [ ] KISA 가이드 준수 확인

## 📖 SAP Note (data/sap-notes.yaml)
- **1929350** — CONVT_CODEPAGE dump after Unicode conversion
- **2447563** — Basic check points for Garbled Characters issue in SAPGUI
```

## 📚 배운 것
- **sap-bc 플러그인의 가치**: 글로벌 영문 sap-basis에 없는 **한국 특화 망분리·한글·Offline Note 프로세스**
- **ABAP 코드와 Basis 설정 동시 고려** — 한 레이어 수정만으론 부족
- **망분리는 기술이 아닌 프로세스** — SAP Note offline 워크플로 중요
- **Kernel 파라미터 변경은 승인 경로 필수** (대기업 표준)

## 🔗 관련
- `plugins/sap-bc/skills/sap-bc/SKILL.md` — 한국 현장 전체
- `/agents/sap-basis-consultant.md` — 덤프 분석
- `/agents/sap-abap-developer.md` — Unicode 코드 패턴 검토
- `/commands/sap-transport-debug.md` — 한글 Short Text 이슈
