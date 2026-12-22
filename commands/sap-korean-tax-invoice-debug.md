---
description: 한국 전자세금계산서(e-Tax Invoice) 연동 오류 체계적 진단. SAP DRC / 이카운트 / 비즈플레이 / SmartBill / 더존 통합 시나리오. STRUST 인증서, 국세청 API, 승인번호 연계 등.
argument-hint: [오류 유형: issuing|receiving|reversal]
---

# 전자세금계산서 디버그 파이프라인

> **파일 경로**: 이 문서의 `plugins/`, `data/`, `docs/`, `schemas/`, `agents/`, `commands/` 경로는 sapstack 설치 루트 `${CLAUDE_PLUGIN_ROOT}` 기준입니다 (변수가 치환되지 않고 그대로 보이면 sapstack 저장소 루트로 읽으세요). `.sapstack/`은 현재 프로젝트 기준입니다.

입력: `$ARGUMENTS`

## 🎯 목표
한국 전자세금계산서 발행·수취·수정발행 오류를 체계적으로 진단합니다. **한국 부가가치세법** 및 **국세청 홈택스 연계** 맥락을 포함합니다.

## 🔒 안전 규칙
- **실제 사업자등록번호 추정 금지** — 사용자가 제공
- **공동인증서(전자세금용) 경로·비밀번호** 절대 예시로 제시 금지
- 운영 환경 STRUST 변경은 변경 승인 후 진행 (PSE는 시스템별로 관리)

---

## Step 1. 증상 분류

질문:
1. **오류 단계**:
   - 발행 (Issuing) — VF01 → Provider 전송
   - 수취 (Receiving) — MIRO → 매입 승인번호 연계
   - 수정발행 (Reversal) — 반품·수정 전자세금계산서
2. **Provider**: SAP DRC / 이카운트 / 비즈플레이 / SmartBill / 더존 / 커스텀
3. **SAP 릴리스**: ECC / S/4HANA
4. **Country Version Korea** 설정 여부

---

## Step 2. 발행 (Issuing) 이슈

### 2-1. VF01 빌링 포스팅 실패
- **VFX3**: 회계 전송이 막힌 빌링 문서 목록
- **EDOC_COCKPIT** (SAP DRC/eDocument 사용 시): 전자문서 생성 여부와 상태
- 승인번호 필드 누락 → 환경 설정 확인

### 2-2. Provider 전송 실패
- **SMICM** (ICM 트레이스), **SM59** 연결 테스트: 외부 호출 상태
- **SMQ1 / SMQ2**: qRFC 큐 점검
- **SXMB_MONI** (PI/PO 경유 시): 메시지 상태
- **CPI Dashboard** (BTP 경유 시): iFlow 상태

### 2-3. 인증서 (STRUST) 문제
- **STRUST**: SSL Client (Standard) 또는 SSL Client (Anonymous)
- **TLS 인증서**: 상대 서버의 루트·중간 인증서가 해당 PSE에 있는지, 유효기간이 남았는지
- **전자서명용 인증서**: 전자세금계산서 서명은 공동인증서(전자세금용 등)로 하며 보통 Provider 쪽에서 관리. 만료일 확인
- **TLS 1.2+** 사용 여부 확인
- `ssl/ciphersuites` 파라미터 확인

### 2-4. 국세청 API 응답 오류
- 승인번호 반환 없음 → 접수 실패
- 사업자등록번호 불일치
- 금액 소수점 오류 (KRW는 0)

---

## Step 3. 수취 (Receiving) 이슈

### 3-1. MIRO 입력 시 승인번호 불일치
- PO 항목의 세금코드와 송장의 세금코드 비교
- 전자세금계산서 솔루션의 필수 필드 누락 여부
- 매입 승인번호 = 매출측 발행번호
- 홈택스에서 승인번호로 발급 사실 조회

### 3-2. 부가세 매입 공제 vs 불공제
- **FTXP**: Tax Code 설정
- 매입세액 공제 대상 여부 (차량·접대비 등 불공제)
- 세금 계정 결정 (**OB40**, 계정 키 VST / 불공제 NVV 등)

### 3-3. 송장 차단
- MRBR 조회 → 차단 사유
- Amount/Quantity/Price tolerance
- **OMR6**: Tolerance 조정

---

## Step 4. 수정발행 (Reversal) 이슈

### 4-1. 수정세금계산서 발행
- 반품 프로세스 (VA01 Return Order + VF01 Credit Memo)
- **당초 승인번호 참조** 필수
- 수정 사유: 기재사항 착오정정, 공급가액 변동, 환입, 계약의 해제, 내국신용장 사후개설, 착오에 의한 이중발급 등. 사유별로 작성일자와 발급 장수가 다르다

### 4-2. 역발행과 매입자발행 (한국 특수)
- **역발행**: 매입자가 작성하고 공급자가 승인·서명해 발급하는 실무 방식. 발급 주체는 공급자
- **매입자발행세금계산서**: 공급자가 발급하지 않을 때 매입자가 관할 세무서장의 확인을 받아 발행하는 별도 제도 (건당 공급대가 5만 원 이상, 과세기간 종료일부터 1년 이내 신청)
- 솔루션과 SAP이 지원하는 범위는 Provider·릴리스별로 확인

---

## Step 5. 통합 시나리오별 가이드

### 5-1. SAP DRC (Document and Reporting Compliance)
- 전자문서(eDocument) 프레임워크 기반. 한국 시나리오의 지원 릴리스와 Note는 SAP for Me에서 확인
- **트랜잭션**: EDOC_COCKPIT
- 설정: SPRO에서 'eDocument' 활동 검색
- 외부 전송에 필요한 통신 구성과 라이선스 확인

### 5-2. 3rd-party Provider (이카운트·비즈플레이·SmartBill)
- RFC 또는 REST API 연동
- **SM59**: RFC Destination 확인
- **WE02**: IDoc 기반인 경우 IDoc 상태
- Provider dashboard에서 국세청 전송 상태 확인

### 5-3. 더존 / 커스텀 XI 기반
- **PI/PO** 또는 **CPI iFlow**
- Message monitoring (SXMB_MONI)
- XML 매핑 오류 추적

---

## Step 6. 법적/규정 체크리스트

### 한국 부가가치세법
- [ ] 발급 기한: 공급 시기에 발급이 원칙, 월합계 등 특례는 **공급 시기가 속한 달의 다음 달 10일**까지
- [ ] 전송 기한: 발급일의 다음 날까지 국세청 전송
- [ ] 의무 대상 확인 (법인 전체, 개인사업자는 직전 연도 공급가액 합계 8,000만 원 이상)
- [ ] 가산세 리스크 (미발행·지연발행)

### 국세청 신고
- [ ] **부가세 신고** 법인 분기, 개인 반기 원칙 — 매출세액·매입세액
- [ ] 홈택스 연계 자동화

### 개인정보보호
- [ ] 주민등록번호로 발급한 건의 로그 마스킹
- [ ] 대표자 성명 노출 주의

---

## 📤 출력 형식

```
## 🔍 Issue
- 단계: (발행/수취/수정발행)
- Provider:
- 오류 메시지:

## 🧠 Root Cause
1. 
2.

## ✅ Check
1. [T-code] — 
2. [파일/로그] —
3. [외부 시스템] —

## 🛠 Fix
1. 단계별

## 🛡 Prevention
- (SAP 설정 / 프로세스)
- (법적 대응)

## 📖 SAP Note
- 2780200 (No ETax Invoice Created for South Korea) — ECC
- 2753199 (Missing Customer invoices in Tax Return - South Korea) — ECC
- 그 외는 SAP for Me에서 "eDocument South Korea" 또는 오류 메시지로 검색
```

## 🤖 위임
- STRUST 인증서 → `sap-basis-consultant` or `sap-bc`
- FI 계정 결정 → `sap-fi-consultant`
- MIRO 송장 → `sap-mm-consultant`
- RFC/IDoc/CPI → `sap-integration-advisor`

## 참조
- `plugins/sap-bc/skills/sap-bc/SKILL.md` — 한국 특화 Basis
- `plugins/sap-fi/skills/sap-fi/references/ko/SKILL-ko.md` — FI 한국어
- `plugins/sap-mm/skills/sap-mm/references/ko/SKILL-ko.md` — MM 한국어
- `data/sap-notes.yaml` — 한국 특화 Note
