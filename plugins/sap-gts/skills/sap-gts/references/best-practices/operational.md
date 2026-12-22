# GTS 일상 운영 (Tier 1) Best Practice

## 적용 범위
- **GTS On-Premise**: ✓
- **SAP GTS, edition for SAP HANA**: ✓
- **한국 특화**: ✓ (수출입통관·FTA)

## 일간 운영

### Compliance Management
- [ ] **Sanction Party List Screening** — 일간 자동 실행
- [ ] **Embargo Check** — 금수국 거래 차단
- [ ] **License Determination** — 라이선스 적용 거래

### Customs Management
- [ ] **Customs Declaration** — 한국 관세청 연동
- [ ] **Tariff Classification** — HS 코드 정확성
- [ ] **Customs Document** — 신고서 작성·전송

### Trade Preference (FTA)
- [ ] **Preference Determination** — 원산지 결정
- [ ] **Long-term Vendor Declaration** — 공급자 신고서
- [ ] **Certificate of Origin** — 원산지 증명서

## 주간

### 모니터링
- [ ] 제재 리스트 업데이트 (UN/OFAC/EU)
- [ ] HS 코드 변경 추적
- [ ] FTA 협정 갱신 알림

### 인터페이스
- [ ] **ERP ↔ GTS** 동기화 상태
- [ ] **관세청 EDI** 통신 정상
- [ ] **외부 라이선스 시스템** 연동

## 한국 특화

- 관세청 (UNI-PASS) 직접 연동 또는 관세사 경유
- FTA 협정: 한·미, 한·EU, 한·중, 한·아세안, RCEP 등
- 원산지 증명서: 협정별 기관 발급 또는 자율 증명 서식
- 전자상거래 통관 (목록통관)

## 연관 문서
- `period-end.md`, `governance.md`
