# USA SAP Localization (CVI US)

> 세율·규정은 2026년 12월 기준. 주별 규정은 해당 주에서 확인.

## 개요
- **Country Version**: US
- **회계연도**: 자유 선택 (1~12월이 가장 많음)
- **통화**: USD (US Dollar)

## 세무

### Sales Tax (No Federal VAT)
- 주(State) + 시(City) + 군(County) 세율 합산
- 주별 세율 다름 (Alaska, Delaware, Montana, New Hampshire, Oregon은 주 단위 sales tax 없음. Alaska는 지방세가 있을 수 있음)
- Use Tax: 판매자가 sales tax를 걷지 않은 과세 구매를 구매자가 신고
- SAP 연동: Vertex, Avalara, Sovos (third-party tax engine)

### Income Tax
- 연방 + 주 + 시 (NYC, Philadelphia 등)
- Federal: 21% (corporate)
- 주별 다양. Texas·Florida는 개인 소득세가 없지만 법인에는 Texas franchise tax, Florida corporate income tax가 있음

### 1099 Reporting
- 외주/프리랜서 지급 시 1099-MISC, 1099-NEC 발행
- 1099-NEC, 1099-MISC(임대료 등) 기준: 2026년 지급분부터 연 2,000 USD 이상 (2025년 지급분까지 600 USD). 항목별 예외 확인
- IRS 전자 신고

## SOX (Sarbanes-Oxley Act)

- 상장사 의무
- ITGC + 업무처리통제 + 재무공시 통제
- 외부감사인 (PCAOB 기준 감사, 404(b)는 대상 기업만)
- 한국 K-SOX의 모태

## 은행

- ACH (Automated Clearing House) 결제망
- 미국 표준 NACHA 형식
- Wire Transfer (Fedwire, CHIPS)
- 지급 파일: ACH(NACHA) 포맷, wire는 은행 포맷 또는 pain.001

## SAP 특수 사항

- Country Version US 설정 (`README.md` 참조)
- 세금 절차: TAXUS, TAXUSJ (with jurisdiction), TAXUSX (외부 세금 엔진)
- 회계연도 변형: K4 (1~12월), V6 (7~6월), V9 (10~9월) 등
- Tax Jurisdiction Code 필수 (Vertex/Avalara 연동 시)

## Form 처리

- W-2 (Employee earnings)
- W-9 (Vendor TIN)
- 1099-NEC, 1099-MISC, 1099-INT
- 일정 건수 이상이면 IRS 전자 신고 의무

## 데이터 보호

- HIPAA (의료 정보)
- GLBA (금융)
- 주별 개인정보 보호법 (CCPA - California, BIPA - Illinois)
- 연방 통합법 부재

## 주요 SAP Notes
- 등록된 확인 번호 없음. SAP for Me에서 컴포넌트 `XX-CSC-US`와 키워드로 검색한다.
- 키워드: "1099 reporting", "1099-NEC", "tax jurisdiction"
