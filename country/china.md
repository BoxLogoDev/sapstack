# China SAP Localization (CVI CN)

> 세율·규정은 2026년 12월 기준. 세금코드는 예시.

## 개요
- **Country Version**: CN
- **회계연도**: 1월~12월 (법정)
- **통화**: CNY (Chinese Yuan)

## 세무

### 증치세 (VAT, 增值税)
- 증치세법(增值税法) 2026년 1월 1일 시행
- 일반 세율: 13% (재화 판매 등), 9% (운송/건설/부동산/농산물 등), 6% (서비스)
- 소규모 납세자: 징수율 3% (한시 감면은 현행 공고 확인)
- SAP 세금코드: V1 (13%), V2 (9%), V3 (6%), V0 (면세)

### Golden Tax System (金税三期/四期)
- 모든 VAT 인보이스를 정부 시스템에서 발행
- 완전 디지털 전자 Fapiao(数电发票)를 2024년 12월 1일부터 전국에 정식 적용
- 종류:
  - 普通发票 (Common Fapiao)
  - 增值税专用发票 (Special VAT Fapiao)
  - 数电发票 (완전 디지털 e-Fapiao)
- SAP 연동: Golden Tax 인터페이스 또는 SAP DRC, third-party 솔루션 (SAP GTS는 무역 관리 제품으로 무관)

## 외환 관리 (SAFE)

- 국가외환관리국 (SAFE) 신고 의무
- 국제수지 신고, 대외 송금 시 거래 코드와 증빙 제출

## 사회보험 (5종)

1. 양로보험 (양로 / Pension)
2. 의료보험 (Medical)
3. 실업보험 (Unemployment)
4. 산재보험 (Work Injury)
5. 출산보험 (Maternity, 의료보험과 통합 징수)

+ 주택공적금 (Housing Provident Fund)

## 은행

- 중앙은행: 중국인민은행 (PBOC)
- 주요 은행: 工商, 建设, 农业, 中国银行
- CNAPS (China National Advanced Payment System) 결제망

## SAP 특수 사항

- Country Version CN 설정 (`README.md` 참조)
- 세금 절차: TAXCN
- 회계연도 변형: K4
- 추가 솔루션의 라이선스 필요 여부는 SAP에 확인
- 중국 회계기준 (CAS)와 그룹 기준이 다르면 병렬 원장으로 처리

## 데이터 거주성 (Data Residency)

- 사이버보안법 (CSL, 2017)
- 개인정보보호법 (PIPL, 2021)
- 데이터보안법 (DSL, 2021)
- 중국 내 저장 의무는 핵심정보인프라 운영자, 중요 데이터, 일정 규모 이상의 개인정보 등에 적용. 국외 이전은 유형별 절차 확인

## 주요 SAP Notes
- 등록된 확인 번호 없음. SAP for Me에서 컴포넌트 `XX-CSC-CN`과 키워드로 검색한다.
- 키워드: "Golden Tax", "Fapiao", "China localization"
