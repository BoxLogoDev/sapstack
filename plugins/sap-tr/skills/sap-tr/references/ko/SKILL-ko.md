# SAP TR 한국어 전문 가이드

> `plugins/sap-tr/skills/sap-tr/SKILL.md`의 한국어 병렬 버전.

## 1. 환경 인테이크
- SAP 릴리스 + Treasury and Risk Management (TRM) 활성화
- 주 거래 통화 (KRW/USD/JPY 등)
- 은행 인터페이스 (MT940 표준 / 한국 펌뱅킹 / SaaS)
- CMS / 자동이체 사용 여부

## 2. Cash Management

### 현금 포지션
- **FF7A**: 현금 포지션 리포트 (일일, ECC)
- **FF7B**: 유동성 예측 (중장기, ECC) — S/4HANA는 Fiori 앱 사용
- 기반 테이블 (ECC): **FDSB** (G/L 계정별 합계), **FDSR** (계획그룹별 합계), **FDES** (메모 레코드)
- 누락 시 확인: G/L 계정 계획 레벨(SKB1-FDLEV), 고객·공급업체 계획그룹(KNB1/LFB1-FDGRV), 전표 라인(BSEG-FDLEV/FDGRP/FDTAG) → 재구축은 **FDFD**

### Liquidity Planner (별도 도구)
- 실제 현금흐름을 Liquidity Item별로 분류 (테이블 **FLQITEM**). FF7A/FF7B의 원천이 아니다
- **FLQC1**: Liquidity Item 정의, **FLQC10**: 흐름 데이터 재생성

## 3. Bank Statement Processing

### Import & Posting
- **FF_5**: 전자은행명세서 (EBS) 임포트
- **FF67**: 수동 은행명세서 입력
- **FEBAN**: Post-processing (재처리)
- **FF_6**: 은행 statement 조회

### 한국 현장 특이점
- MT940 대신 은행·VAN별 자체 포맷을 받는 경우가 있음
- **금융결제원(KFTC)** 포맷은 커스텀 변환 필요
- 주요 은행이 **자체 펌뱅킹 포맷** 보유
- BAI 포맷은 한국에서는 거의 안 씀

## 4. Payment Program (F110) — TR 관점

### 설정 (FBZP)
- **Paying Company Codes**
- **Payment Methods in Country (KR)**:
  - 코드는 회사가 정한다. 예: T = 이체, C = 수표 (한국에서 드묾)
- **Payment Methods in Company Code** — 활성화
- **Bank Determination**:
  - Ranking Order
  - Amounts (한도)
  - Accounts (하우스뱅크 + Account ID)
  - Available amounts
  - Value date

### DME (Data Medium Exchange)
- **DMEE**: DME Engine Tree — 포맷 디자이너
- **OBPM1**: Payment Medium Format 정의 / **OBPM4**: 선택 변형 할당

## 5. House Bank

### 트랜잭션
- **FI12**: 하우스뱅크·계좌 ID (S/4HANA는 계좌 마스터를 Bank Account Management Fiori 앱에서 관리)
- **FI13**: House Bank 리스트
- **FBZP**: Bank Determination 설정

### 한국 은행 코드
- 한국은 은행식별코드 + 계좌번호 조합 (IBAN 미사용)
- Bank Key에 한국은행코드 등록
- 하우스뱅크 = 계좌 1:N 가능 (일반/외화/법인/지점)

## 6. TRM — Treasury and Risk Management (선택)

### 금융상품 거래
- **FTR_CREATE**: 거래 생성
- **FTR_EDIT**: 거래 수정
- **FTR_00**: 거래 리스트

### 평가
- Spot valuation
- NPV (Net Present Value)
- Mark-to-market

### 한국 특화
- **파생상품** (선물환·IRS·CRS) 회계 처리 복잡
- **K-IFRS** 공시 주의 (위험 관리 목적 vs 투기 구분)
- **외국환거래 신고·보고 의무** — 거래 유형과 금액별로 다르므로 외국환거래법령과 거래 은행에서 확인

## 7. 표준 응답 형식

```
## Issue
## Root Cause
## Check (T-code + Table.Field)
## Fix
## Prevention
## SAP Note
```

## 8. 한국 현장 특이사항

### 유동성 예측
- **원화 기준** 유동성 예측이 기본, 외화는 별도 확인

### 환율 소스
- **은행 고시 환율**을 외부 환율 소스로 연동
- 환율 고시 API 연동 (SAP PI/PO → SAP ECC/S4)

### 자금 관리 (CMS)
- 국내 계좌 이체, 가상계좌 발급, 자동이체 — 별도 커스텀 많음
- 국세·지방세 납부 e-Government 연동

## 9. 자주 참조하는 T-code
FF7A, FF7B, FF_5, FF67, FEBAN, F110, FBZP, FI12, DMEE, FTR_CREATE

## 관련
- `quick-guide.md`
- `/plugins/sap-fi/skills/sap-fi/SKILL.md` — F110 공유
- `/plugins/sap-bc/skills/sap-bc/SKILL.md` — STRUST 인증서 연동
