---
description: SAP 연결산(연말결산) 파이프라인. 잔액 이월, 자산 연말 마감, 법인세 충당, K-IFRS 공시, K-SOX 감사 대응까지 통합. Q4 분기 결산과 연결.
argument-hint: [회사코드] [회계연도]
---

# SAP 연결산 파이프라인

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 🎯 목표
연말결산을 **7 Phase**로 진행하며, 재무제표 확정·법인세·K-IFRS 공시·외부 감사 대응을 포함합니다. 한국 12월 결산 법인 기준.

이 문서의 "연결산"은 연말결산을 뜻한다. 그룹 연결(Consolidation)은 6-4에서 다룬다.

## 🔒 안전 규칙
- 모든 단계 **Test Run 우선**
- 연말 실행은 되돌리기 어려우니 백업·승인 필수
- K-SOX + 외부 감사 이중 검증

---

## Phase 1 — 선행 확인 (12월 초~중순)

### 질문
1. SAP 릴리스 + Controlling Area
2. 회사코드 + 회계기준 (K-IFRS / 일반기업회계기준 / 다중)
3. 상장사 여부 (DART 공시 대상)
4. 감사법인 (Big 4 또는 중견)
5. 연결재무제표 작성 대상 여부

### 사전 점검
- **OB52**: 12월 기간 정상 오픈
- 3분기 결산과 10·11월 월결산 완료 여부
- 누적 조정 전표 리스트
- Non-GAAP 조정 내역

---

## Phase 2 — Sub-Ledger 마감 (12월 말)

### 2-1. AP
- **F110** 12월 지급 완료
- **F-44** 수동 청산 필요 건
- **FBL1N**: Vendor Open Items 최종 점검

### 2-2. AR
- **F150** 최종 독촉
- **FBL5N**: Customer Open Items
- 의심채권 — 충당금 추산 준비

### 2-3. AA (자산)
- **AFAB** 12월 감가상각 — **Test Run 필수**
- 자본화 대기 AuC 전환
- **AJAB** 실행 전 감가상각 완료 확인
- 자산 실사 (회사 내부통제 기준 주기)

### 2-4. MM
- **MMPV**: 12월 기간 닫기
- **MI01** 실사 전표 → **MI04** 수량 입력 → **MI07** 차이 전기 (**MI20** 차이 목록)
- **MR11**: GR/IR 청소
- **MB52**: 기말 재고 검증

### 2-5. CO
- **KSU5** / **KSV5** 연말 배부
- **KO88** 내부주문 정산 (누적)
- **KKS1** / **KKS5**: Variance 계산 (로트별 / 기간별 제품원가)
- **CKMLCP**: Actual Costing Run (실제원가 사용 시, ECC·S/4 공통)

---

## Phase 3 — GL 연말 조정

### 3-1. 외화평가 (연말 환율)
- **FAGL_FC_VAL**: 연말 환율로 재평가
- 연말 환율은 회사 정책 환율(매매기준율 등)로 OB08에 등록

### 3-2. 계정 재분류
- 장기 → 단기 부채 재분류 (**FAGLF101**, 차입금은 수동)
- Deferred/Prepaid 재분류
- 수동 조정 전표 (FB50)

### 3-3. Accrual 반영
- 연말 accrual — **FBS1**
- 차년도 첫 달 자동 역분개 — **F.81**
- 예시: 미지급 이자, 미지급 급여, 미수수익

### 3-4. 이연법인세 (IFRS IAS 12)
- 임시차이 계산
- 이연법인세자산/부채 인식
- 이연법인세자산의 실현가능성 평가

### 3-5. 법인세 충당 (한국)
- 과세표준 구간별 법인세율 적용 (`country/korea.md` 참조, 지방소득세 별도)
- 과세표준 확정
- 추가납부/환급 구분

---

## Phase 4 — 자산회계 연말 마감

### 4-1. AJAB — 자산회계 연말 마감
- S/4HANA 1909부터는 **FAA_CMP** 사용
- 닫힌 연도 추가 포스팅 차단
- **Test Run** 필수
- 마감 취소: ECC는 OAAQ, S/4HANA 1909부터는 FAA_CMP

### 4-2. AJRW — 새 회계연도 열기
- ECC: 필수 — 차년도 포스팅 전
- S/4HANA: 불필요 — FI 잔액 이월(FAGLGVTR)이 자산 연도도 함께 엶
- 병렬 원장은 원장별 이월 상태를 확인

---

## Phase 5 — 잔액 이월

### 5-1. Balance Carry Forward
- **ECC**: **F.16** (Retained Earnings)
- **S/4**: **FAGLGVTR** (Universal Journal)
- 이익잉여금 계정으로 P&L 이월

### 5-2. CO Carry Forward
- **KSCF**: 원가센터 약정(Commitment) 이월 (약정 관리 사용 시)
- **2KES**: PCA carry forward (ECC EC-PCA)

---

## Phase 6 — 재무제표 확정 & 공시

### 6-1. Preview & 검증
- **F.01** or **S_ALR_87012284**: 재무상태표·손익계산서
- 전기 대비 분석
- Non-recurring items 분리

### 6-2. 감사 지원
- 감사법인 자료 제공, 외부 서비스 제공자가 있으면 통제 보고서(ISAE 3402 / SOC 1) 확보
- 조정 전표 사유서
- 시산표 (**F.08**) 주기별 비교
- Transaction sample pull

### 6-3. 공시 준비 (상장사)
- **DART 사업보고서** (사업연도 경과 후 90일 이내)
- 감사보고서 첨부
- 내부회계관리제도 평가 보고서 (K-SOX)
- 연결재무제표 (그룹사)

### 6-4. 연결 (Group Consolidation)
- **ECC**: EC-CS (CX20)
- **S/4**: Group Reporting
- 회사 간 내부거래 제거
- 환산 조정 (외화 자회사)

---

## Phase 7 — K-SOX 감사 대응

### 내부통제 평가
- 주요 통제 설계·운영 효과성
- 감사위원회 보고서
- 대표이사·내부회계관리자 운영실태 보고

### 외부 감사 (Big 4)
- PBC 리스트 제공
- Walkthrough 지원
- Control testing sample
- Management letter 대응

### 감사 흔적
- **S_ALR_87012287**: Document Journal (전표 저널)
- 변경 문서 분석 (테이블 CDHDR / CDPOS, 전표는 FB04)
- 보안 감사 로그 (RSAU_READ_LOG, 구버전 SM20)

---

## 📤 각 Phase 완료 시 출력

```
✅ Phase N 완료
- 수행: 
- 이슈:
- 승인자 (K-SOX):
- 감사 대응 문서 업데이트 여부:
- 다음 단계 진행? (yes/no)
```

## 🤖 위임
- 복잡 FI 이슈 → `sap-fi-consultant`
- CO 원가 조정 → `sap-co-consultant`
- 자산 전문 → `sap-fi-consultant` (AA)
- 감사 대응 ABAP 추적 → `sap-abap-developer`

## 참조
- `/commands/sap-fi-closing.md` — 월결산
- `/commands/sap-quarter-close.md` — 분기 결산
- `plugins/sap-fi/skills/sap-fi/references/closing-checklist.md`
- `plugins/sap-fi/skills/sap-fi/references/ko/SKILL-ko.md`
