# Vietnam SAP Localization (CVI VN)

> 세율·규정은 2026년 12월 기준. 세금코드는 예시.

## 개요
- **Country Version**: VN
- **회계연도**: 1월~12월 (표준), 4월·7월·10월 시작도 가능 (세무 당국 통지)
- **통화**: VND (Vietnamese Dong, 소수점 없음, 천 단위 표기 일반적)

## 세무

### VAT
- 일반 세율: 10%
- 경감 세율: 8% (한시 적용, 2026년 12월 31일까지. 제외 업종 있음), 5% (생필품)
- 영세율: 0% (수출)
- SAP: V1 (10%), V2 (8%), V3 (5%), V0 (면세)

### PIT (Personal Income Tax)
- 거주자 급여소득 5~35% 누진세 (2026년부터 5단계: 5/10/20/30/35%)
- 거주자/비거주자 구분
- 본인 공제 15.5M VND/월, 부양가족 1인당 6.2M VND/월 (2026년부터)

### CIT (Corporate Income Tax)
- 표준 20%
- 소기업 (2025년 10월 1일부터): 연 매출 30억 VND 이하 15%, 30억 초과 500억 VND 이하 17%
- 특정 산업/지역 우대 세율 별도

## 전자세금계산서 (e-Invoice)

- 세무국(Cục Thuế, 구 GDT) 시스템 연동 의무
- Decree 123/2020, 개정 Decree 70/2025 (2025년 6월 1일 시행)
- 모든 거래 e-Invoice 발행 의무화 (2022년 7월 완료)
- SAP 연동: 인증된 ISP (FPT, VNPT, Misa) 통한 발행

## 사회보험 (3종)

1. **SI (Social Insurance, BHXH)** — 8% (직원), 17.5% (회사)
2. **HI (Health Insurance, BHYT)** — 1.5% / 3%
3. **UI (Unemployment Insurance, BHTN)** — 1% / 1%

## 은행

- 중앙은행: SBV (State Bank of Vietnam)
- 주요 은행: Vietcombank, BIDV, VietinBank, Agribank
- NAPAS 국가 결제 시스템

## SAP 특수 사항

- Country Version VN 설정 (`README.md` 참조)
- 세금 절차: 국가 VN에 할당된 절차를 OBBG에서 확인
- 회계연도 변형: K4 (1~12월)
- e-Invoice 통합: ABAP custom 또는 third-party adapter

## 한국 기업 진출 시 주의사항

- 합작 vs 100% 외국인 투자 구분
- 이전가격 (Transfer Pricing) 의무 보고
- 한-베트남 FTA 활용 (VKFTA)

## 주요 SAP Notes
- 등록된 확인 번호 없음. SAP for Me에서 컴포넌트 `XX-CSC-VN`과 키워드로 검색한다.
- 키워드: "Vietnam e-invoice", "Vietnam localization"
