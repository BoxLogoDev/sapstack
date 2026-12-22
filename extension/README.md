# sapstack for VS Code (v0.1 beta)

> **상태**: Evidence Loop 세션 관리 기능이 `src/`에 구현된 베타입니다.
> **VS Code 마켓플레이스에는 아직 없습니다.** 아래 방법으로 소스에서 빌드해 설치합니다.
> 이 문서의 동작 설명은 소스 코드를 읽고 정리한 것이며, VS Code에서 실행해 확인한 결과가 아닙니다.

Evidence Loop는 파일 시스템(YAML)에 모든 세션 상태를 저장합니다. 그래서 이 확장은
**백엔드 서비스 없이** 워크스페이스의 `.sapstack/sessions/` 파일을 읽고 쓰는 얇은
레이어입니다. AI를 호출하지 않으므로 가설과 판정은 CLI에서 만듭니다.

---

## 📦 설치 (소스 빌드)

```bash
cd extension
npm install
npm run compile
npm run package
```

만들어진 `.vsix`를 VS Code의 **Extensions: Install from VSIX...** 로 설치합니다.

---

## 🎯 명령

### 🔁 Evidence Loop 명령 (10개)

아래 명령은 모두 핸들러가 구현되어 있습니다. `start`와 `resume`을 뺀 나머지는 현재 세션
(`sapstack.currentSessionId`)이 정해져 있어야 합니다.

| 명령 ID | 실제 동작 |
|---|---|
| `sapstack.session.start` | 증상·역할·언어를 입력받아 세션 폴더와 `state.yaml` 생성 |
| `sapstack.session.resume` | 세션을 골라 현재 세션으로 지정하고 `state.yaml` 열기 |
| `sapstack.session.viewEvidence` | `bundles/`의 YAML을 골라 에디터로 열기 |
| `sapstack.session.addEvidence` | 파일 선택 → 해시 계산 → Bundle YAML 생성 (앞 200자 미리보기 포함) |
| `sapstack.session.nextTurn` | `state.yaml`에 다음 턴과 상태만 기록 (가설·판정 생성 없음) |
| `sapstack.session.showFollowup` | `requests/`의 YAML 열기 |
| `sapstack.session.showVerdict` | `verdicts/`의 YAML 열기 |
| `sapstack.session.handoff` | 세션 ID와 `state.yaml` 경로를 JSON으로 클립보드에 복사 |
| `sapstack.session.exportBundle` | 세션의 YAML·MD 파일을 마크다운 파일 하나로 저장 |
| `sapstack.session.openInWeb` | `sapstack.webViewerUrl`에 세션 ID를 붙여 브라우저로 열기 (세션 파일은 전송하지 않음) |

### 📚 유틸리티 명령 (4개)

| 명령 ID | 상태 |
|---|---|
| `sapstack.listPlugins` | 워크스페이스 `plugins/` 폴더의 목록 표시 |
| `sapstack.resolveNote` | 미구현 — 안내 메시지만 표시 |
| `sapstack.checkTcode` | 미구현 — 안내 메시지만 표시 |
| `sapstack.runQualityGates` | 미구현 — 안내 메시지만 표시 |

---

## 🌲 Tree View

- **Active Sessions** (`sapstack.sessions`) — 세션과 턴 목록을 상태와 함께 표시합니다. 턴을 클릭해도 파일은 열리지 않습니다.
- **Pending Follow-ups** (`sapstack.followups`) — `awaiting_evidence` 상태이고 `pending_followup_request_id`가 있는 세션의 체크 항목을 표시합니다. 읽기 전용이라 체크로 완료 처리할 수 없습니다.
- **Installed Plugins** (`sapstack.plugins`) — 워크스페이스 `plugins/` 폴더의 플러그인 목록을 표시합니다.

세션 YAML이 바뀌면 앞의 두 뷰가 자동으로 새로고침됩니다. 단, 확장이 켜질 때
`.sapstack/sessions/` 폴더가 이미 있어야 합니다.

---

## ⚙️ 설정

`sapstack.webViewerUrl`(openInWeb 대상)만 코드에서 사용합니다. 나머지 설정
(`sapstackPath`, `language`, `country`, `sessionsRoot`, `defaultRelease`,
`showInStatusBar`, `autoOpenFollowup`, `piiScanEnabled`)은 `package.json`에 선언만 있고
아직 동작에 반영되지 않습니다. 세션 폴더는 항상 `.sapstack/sessions/`입니다.

---

## ⚠️ 알려진 한계

- **현재 세션 저장** — 코드는 `sapstack.currentSessionId` 설정에 현재 세션을 저장하지만 이 설정이 `package.json`에 선언되어 있지 않습니다. VS Code는 선언되지 않은 설정의 저장을 거부하므로 `start`와 `resume`이 이 단계에서 오류를 낼 수 있습니다. 그때는 `.vscode/settings.json`에 `"sapstack.currentSessionId": "sess-..."`를 직접 넣으세요.
- **SKILL.md 열기** — `skills/fi`처럼 접두사를 뺀 경로를 찾기 때문에 실제 경로(`skills/sap-fi`)의 파일을 열지 못합니다.
- **PII 스캔** — 구현되지 않았습니다. 증거 파일을 추가하기 전에 개인정보를 직접 지우세요.
- **YAML 검증** — `package.json`에 스키마 연결은 있지만 스키마가 GitHub Pages에 게시되어 있지 않아 동작하지 않습니다.
- **웹 뷰어** — `sapstack.webViewerUrl`의 기본 주소는 아직 게시되어 있지 않습니다. `openInWeb`을 쓰려면 직접 띄운 뷰어 주소로 바꾸세요.
- **스니펫** — `abap.code-snippets`만 있습니다. 선언된 `sapstack-schemas.code-snippets` 파일은 없습니다.
- **테스트** — 자동 테스트가 없습니다.

---

## 🔒 보안 설계 원칙

1. **외부 전송 금지** — 증거 파일을 어떤 클라우드에도 업로드하지 않음
2. **로컬 YAML만** — 세션 상태는 워크스페이스 파일 시스템에만 존재
3. **CLI와 호환** — IDE가 저장한 YAML을 CLI가 읽을 수 있어야 함 (스키마 준수)
4. **최소 권한** — 네트워크는 `openInWeb`이 브라우저를 여는 데만 사용

---

## 📖 관련 문서

- `package.json` — 매니페스트 (명령·설정 선언)
- `plugins/sap-session/skills/sap-session/SKILL.md` — Evidence Loop 규약
- `schemas/session-state.schema.yaml` — 세션 상태 스키마
- `aidlc-docs/sapstack/escalation-flow.md` — 표면 간 이동 규약
- `web/session.html` — Surface C read-only viewer (VS Code IDE가 피벗해도 됨)
