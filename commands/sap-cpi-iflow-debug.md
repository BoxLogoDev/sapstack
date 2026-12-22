---
name: sap-cpi-iflow-debug
description: CPI iFlow 디버그 — 트리거·매핑·메모리·인증서·재처리 진단
allowed-tools: Read, Grep, Glob
---

# /sap-cpi-iflow-debug — CPI iFlow 종합 디버그

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

## 사용 시점
- iFlow가 메시지를 처리 안 함
- 매핑 오류로 fail
- 메모리 초과
- 인증서 만료 알림
- 메시지 재처리 필요

## 진단 단계

### Step 1: Sender Adapter
- [ ] Adapter type 정확 (HTTPS·SFTP·OData 등)
- [ ] Polling 스케줄 활성
- [ ] 인증 (OAuth·Basic·Cert) 유효
- [ ] Allowed endpoint URL

### Step 2: 메시지 도착
- Monitor → Messages → 최근 N건
- 다음 분류:
  - Completed (성공)
  - Retry (재시도 중)
  - Failed (영구 실패)
  - Escalated (iFlow가 Escalation 이벤트로 종료)
  - Processing / Cancelled / Discarded / Abandoned

### Step 3: 매핑 검증
- Mapping step에서 실패 시:
  - Source schema 비교 — 모든 필드 존재?
  - Target schema 필수 필드 채움?
  - Type conversion (String → Integer, Date)
  - Groovy script syntax 에러?

### Step 4: 메모리·성능
- 단일 메시지 크기 (예: 10MB+ 시 위험)
- Splitter 추가 권장
- Streaming 모드 활성화

### Step 5: 인증서·연결
- BTP Keystore에서 인증서 만료일 확인
- Cloud Connector GREEN
- Receiver endpoint reachable

### Step 6: 재처리
- 상태가 Retry인 메시지(JMS 큐 등): Monitor 또는 Manage Message Queues에서 Retry
- 상태가 Failed인 메시지: 표준 재처리 없음. 송신 시스템에서 다시 보내거나 iFlow에 JMS 큐·data store 재처리를 설계
- payload 확인이 필요하면 로그 레벨 Trace (10분 후 자동 해제, 개인정보 주의)

## 흔한 패턴

| 증상 | 원인 |
|---|---|
| 메시지 안 도착 | Sender adapter / Polling / Auth |
| 매핑 fail | Schema mismatch / Required field |
| Memory exceeded | Large payload / No splitting |
| Cert expired | BTP Keystore 갱신 안 함 |
| Receiver fail | Cloud Connector / Endpoint |

## Output

```
### iFlow 정보
- iFlow: [name]
- Tenant: [region]
- 실패 메시지 ID: [...]

### 진단 결과
- Stage: [Sender/Mapping/Receiver]
- Root Cause: ...
- Sample error: ...

### 해결책
1. ...
2. ...

### Prevention
- 모니터링 알림 설정
- 인증서 갱신 30일 전 알림
```

## 참조
- `plugins/sap-integration-cloud/skills/sap-integration-cloud/SKILL.md`
- `agents/sap-integration-cloud-consultant.md`
