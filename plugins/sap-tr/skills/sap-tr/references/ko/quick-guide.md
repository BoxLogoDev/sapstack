# sap-tr 한국어 퀵가이드

## 🔑 환경 인테이크
1. SAP 릴리스 + TRM(Treasury and Risk Management) 활성화 여부
2. 거래 통화 (KRW/USD/JPY ...)
3. 은행 인터페이스 방식 (MT940 / H2H / SaaS)

## 📚 핵심

### Cash Management
- **FF7A** (ECC): 현금 포지션
- **FF7B** (ECC, S/4HANA는 Fiori 앱): 유동성 예측
- **FDSB / FDSR**: FF7A / FF7B의 합계 테이블 (ECC) — 계획 레벨 SKB1-FDLEV, 계획그룹 LFB1/KNB1-FDGRV
- Bank Statement: 업로드 **FF_5**, 후처리 **FEBAN**

### Payment
- **F110**: 지급실행 (FI와 공유)
- **DMEE**: 지급 매체 포맷 (한국 은행별)
- **FI12 / BAM (S/4)**: House Bank 관리

### 한국 은행 연동
- 주요 은행 **자체 펌뱅킹 포맷** 존재
- MT940 대신 은행·VAN별 자체 포맷을 받는 경우가 있음
- **금융결제원(KFTC)** 전자금융 표준 참고
- 자동이체(CMS), 가상계좌 발급은 별도 커스텀 다수

### TRM (선택적)
- **FTR_CREATE**: 금융상품 거래 생성
- 파생상품(선물환, IRS, CRS) 회계 처리 복잡 — K-IFRS 공시 주의

## 🇰🇷 특화
- **원화 유동성 예측**이 가장 흔한 use case
- **은행 고시 환율**을 외부 환율 소스로 연동
- **외국환거래 신고·보고**: 거래 유형·금액별 의무는 외국환거래법령과 거래 은행에서 확인

## ⚠️ 주의
- 운영 환경 House Bank 변경은 반드시 Transport + 시뮬레이션
- MT940 테스트 환경 필수 — 실 운영 first try 금지
