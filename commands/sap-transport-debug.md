---
description: STMS Transport 실패 체계적 진단. tp 로그 분석, Return Code 해석, 한글 텍스트 이슈, Cross-client 의존성 추적.
argument-hint: [Transport Request ID (예 DEVK900123)]
---

# STMS Transport 디버그 파이프라인

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 🎯 목표
Transport Request(TR) import 실패 시 체계적으로 원인을 추적하고 수정합니다. 한글 텍스트 이슈부터 cross-client 의존성까지 커버합니다.

## 🔒 안전 규칙
- 운영 환경(PRD)으로 강제 push 금지
- tp force 옵션은 최후의 수단
- 의존 객체 미포함 시 추가 TR 생성 권장

---

## Step 1. TR 상태 확인

1. **STMS → Import Queue → 대상 시스템 선택**
2. 대상 TR 찾기 → 상태 확인:
   - 대기 (queued)
   - 진행 중 (in progress)
   - 실패 (error)
3. **SE09/SE10**: Transport Organizer에서 TR 상세
4. Return Code (RC):
   - 0: 성공
   - 4: Warning (로그 검토)
   - 8: Error (일부 오브젝트 실패, 원인 분석 필수)
   - 12: import 중단 (시스템 점검)
   - 16 이상: tp/R3trans 내부 오류 (수동 개입)

---

## Step 2. tp 로그 분석

위치: `/usr/sap/trans/log/`

| 파일 | 내용 |
|------|------|
| `ALOG…` | 전송 단계별 Return Code |
| `ULOG…` | 실행된 tp 명령 |
| `SLOG…` | 해당 시스템의 import 진행 개요 |
| `<원본SID><단계문자>9<번호>.<대상SID>` | Step별 상세 (예: `DEVA900123.QAS`) |

### 주요 Step 로그
- `H`: Dictionary import
- `A`: Dictionary 활성화
- `I`: 메인 import
- `V`: 버전 관리
- `D`: 응용별 오브젝트 import
- `G`: 프로그램·스크린 생성
- `R`: XPRA / after-import 메서드

### 명령어 (OS 레벨, BC 권한 필요)
```bash
cd /usr/sap/trans/log
ls -lt | head   # 최신 로그
grep -i error <logfile>
```

---

## Step 3. Import 에러 유형별 진단

### Error Type A: DDIC 활성화 실패
- Dictionary 객체 (Table/Structure/Data Element) 의존성 문제
- **SE11**: 해당 객체 활성화 시도
- 의존 객체가 다른 TR에 있으면 순서 조정

### Error Type B: Program Generation 실패
- ABAP 소스 오류
- **SE80**: 객체 열어서 구문 확인
- **SLIN**: Extended program check

### Error Type C: 한글 텍스트 누락·깨짐
- **증상**: import는 끝났는데 한글 텍스트가 없거나 깨짐, 또는 이후 `CONVT_CODEPAGE` 덤프
- 원인:
  - 대상 시스템에 한국어(KO) 언어 미설치
  - Non-Unicode 시스템과 Unicode 시스템 간 이관
  - tp/R3trans 버전이 오래됨
- **해결**:
  - **SMLT**: 언어 설치 상태 확인
  - **SE63 / SE80**: 원본 언어와 번역 텍스트 확인
  - SAP Note **1929350** 확인 (CONVT_CODEPAGE dump after Unicode conversion)
  - tp/R3trans를 포함한 커널 패치 레벨 확인 (Oracle의 `NLS_LANG`은 설치가 정한 값 유지)

### Error Type D: Cross-client 의존성
- 같은 시스템의 다른 client(예: 100 → 200)에 설정이 보이지 않음
- Customizing TR이 Workbench TR과 분리되어 한쪽만 import됨
- **SCC1**: 같은 시스템 안에서 TR 단위로 client 복사

### Error Type E: Object Lock (다른 TR 소유)
- 같은 객체가 다른 TR에 잠김
- **SE03** → 요청/태스크에서 오브젝트 검색으로 소유 TR 확인
- 수정(repair) 중인 오브젝트면 소유자와 조율해 릴리즈한 뒤 재import

---

## Step 4. 복구 옵션

### 4-1. Re-import (동일 TR)
- **STMS → Queue → Request 선택 → Import Again**
- 오류가 해소되었을 경우

### 4-2. Next Level Import (수정 TR 추가)
- 수정한 새 TR 생성
- Queue 뒤에 추가 → 순차 import

### 4-3. Import with Unconditional Modes
- **경고**: 프로덕션 권장하지 않음
- **U0**: import 후에도 버퍼에 남겨 다음에 다시 import
- **U1**: 이미 import된 요청임을 무시하고 다시 import
- **U2**: 원본(original) 오브젝트 덮어쓰기
- **U6**: 확정되지 않은 repair의 오브젝트 덮어쓰기
- **U8**: 테이블 분류에 따른 제한 무시
- 일반 import로 해결이 안 될 때 **책임자 승인 후**

### 4-4. Rollback
- 전송에는 자동 rollback이 없음
- 개발 시스템에서 이전 버전으로 되돌린 새 TR을 만들어 import

---

## Step 5. 한국 현장 체크리스트

- [ ] Unicode 변환 완료됐나? (ECC → S/4 마이그레이션 중이면 특히)
- [ ] 대상 시스템에 KO 언어 설치? (SMLT)
- [ ] Transport sequence 지켜졌나? (Dev → QAS → PRD)
- [ ] ChaRM (Solman) 프로세스 우회 금지 (대기업 표준)
- [ ] K-SOX: 운영 transport 승인 문서화
- [ ] tp/R3trans 패치 레벨 확인

---

## Step 6. 재발 방지

1. **CTS (Change and Transport System) 표준화**
2. Pre-transport lint: SLIN, ATC
3. DEV → QAS test 환경 강제
4. **SAP Solution Manager ChaRM** 워크플로 활용
5. 커널 업데이트 때 tp/R3trans 버전 함께 관리

---

## 📤 출력 형식

```
## 🔍 TR 진단
- TR ID: 
- Target: (DEV/QAS/PRD)
- Return Code: 
- 발생 시간:

## 🧠 Root Cause
1. (가장 가능성 높은 원인)
2. ...

## 🛠 Fix
1. (단계별 수정)

## 🛡 재발 방지
- (프로세스 개선)

## 📖 관련 SAP Note
- (data/sap-notes.yaml 매칭 시)
```

## 🤖 위임
- Kernel/OS 레벨 → `sap-basis-consultant`
- 한국 Unicode 이슈 → `sap-bc` 플러그인
- ABAP 구문 오류 → `sap-abap-developer`

## 참조
- `plugins/sap-basis/skills/sap-basis/SKILL.md`
- `plugins/sap-bc/skills/sap-bc/SKILL.md` — 한국 특화
- `data/sap-notes.yaml` — 1929350 등
