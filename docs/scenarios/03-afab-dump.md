# 시나리오 3 — AFAB 감가상각 실행 중 ABAP 덤프

## 🎬 상황
월결산 중 AFAB 실행 → `DBIF_RSQL_SQL_ERROR` 덤프 발생. S/4HANA 2023, HANA DB. 재실행해도 같은 에러.

## 💬 사용자 질문
```
AFAB test run에서 DBIF_RSQL_SQL_ERROR 덤프가 납니다.
회사코드 전체 자산 감가상각인데 특정 자산만 문제인 것 같아요.
```

## 🤖 추천 위임
**2개 에이전트 병렬**:
- `sap-basis-consultant` — 덤프 분석 레이어
- `sap-fi-consultant` — AFAB 설정 레이어

또는 명시적:
```
ST22로 덤프를 읽고 원인을 식별해줘. sap-basis-consultant 플로우 사용.
```

### 체계적 진단

```markdown
## 🔍 Issue
AFAB Test Run 중 DBIF_RSQL_SQL_ERROR — 대상 자산 접근 실패

## 🧠 Root Cause
1. **DB 계층 SQL 오류** — ST22의 SQL 오류 코드와 메시지로 구분 (메모리, plan cache 등)
2. **특정 자산 데이터 불일치** — ANLA/ANLB 참조 끊김
3. **DB 객체 불일치** — SE14로 테이블과 DB 정의 일치 확인
4. **Parallel ledger** (S/4) — ACDOCA 불일치

## ✅ Check
1. **ST22 → 덤프 선택**
   - Source position (ABAP 라인)
   - SQL 문
   - 어떤 자산 번호에서 실패?
2. **ST05** — AFAB 재실행 중 SQL trace (Test Run만)
3. **SE16 → ANLA**: 문제 자산의 마스터
4. **SE16 → ANLB**: Depreciation area 존재 여부
5. **AW01N**: 평가영역(원장)별 값 비교 (S/4)

## 🛠 Fix
### Case A: HANA plan cache (SQL 오류가 plan cache로 확인된 경우만)
```
ALTER SYSTEM CLEAR SQL PLAN CACHE
```
→ Basis팀 지원 필요 (DB 권한)

### Case B: 문제 자산 격리
1. AFAB Test Run의 자산 선택 조건으로 문제 자산을 좁힘
2. 문제 자산은 **AW01N**로 개별 조사
3. 감가상각 영역이 자산에 없으면 **AFBN**(영역 사후 추가) 검토
4. 데이터 불일치는 테이블을 직접 고치지 않고 SAP 지원에 문의

### Case C: Parallel Ledger 불일치
1. AW01N에서 평가영역(원장)별 감가상각 값 비교
2. 불일치 항목 확인
3. 조정 가이드: SAP Note 2270388

## 🛡 Prevention
- 월결산 전 **sandbox test run** (PRD 영향 전에 조기 탐지)
- Asset 자동 검증 배치 job
- HANA statistics refresh 스케줄

## 📖 SAP Note
- **2399990** — How-To: Analyzing ABAP Short Dumps in SAP HANA Environments
- **2270388** — S4TWL - Asset Accounting: Parallel Valuation and Journal Entry
- **3332871** — Central KBA Depreciation calculation / How-to scenarios, standard behavior and guides
```

## 📚 배운 것
- **덤프는 Basis가 아닌 Application 문제일 수 있음** — 계층 넘어 진단
- **Test Run의 가치** — 운영 데이터 영향 없이 진단 반복 가능
- **SAP Note 데이터셋** 여러 Note가 매칭 — `./scripts/resolve-note.sh` 활용
- **병렬 에이전트 위임** — 한 이슈에 여러 관점 동시 분석

## 🔗 관련
- `/agents/sap-basis-consultant.md` — 덤프 분석 플로우
- `/agents/sap-fi-consultant.md` — AFAB 전용
- `data/sap-notes.yaml` — dump 카테고리
