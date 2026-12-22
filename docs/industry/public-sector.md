# 공공·국방 산업 SAP 운영 가이드

> 중앙정부·지자체·국방·공기업. 공공 조달·예산 회계·감사 추적·망분리 환경 핵심.

## 1. 산업 특성

| 속성 | 공공/국방 |
|---|---|
| **회계** | 정부회계 (Cash + Accrual 혼합), 예산 회계 |
| **조달** | 국가계약법·지방계약법·조달사업법 — 입찰·계약·이행 평가 |
| **규제** | 감사원·국정감사·내부통제 평가 |
| **데이터** | 군사기밀 등급 (Ⅰ급~Ⅲ급), 망분리 |
| **시간** | 회계연도 고정 (한국: 1~12월), 예산 집행 시한 |

## 2. 핵심 SAP 모듈

| 모듈 | 활용 |
|---|---|
| **IS-PS** | Industry Solution Public Sector |
| **PSCD** | Public Sector Collection & Disbursement |
| **FM** | Funds Management — 예산 |
| **GM** | Grants Management |
| **MM** | 공공 조달 (입찰·계약) |
| **PM** | 시설·인프라 유지보수 |
| **HCM** | 공무원 관리 |

## 3. 예산 회계 (FM - Funds Management)

### 3.1 핵심 개념
- **Fund**: 예산 출처 (일반회계·특별회계·기금)
- **Funds Center**: 부서 (조직)
- **Commitment Item**: 비목 (예산 코드)
- **Budget Period**: 회계연도 + 분기

### 3.2 핵심 T-code
- **FMBB**: Budgeting Workbench (예산 입력)
- **FMEDD**: Budget Entry Document Display
- **FMSB / FMSC**: Funds Center 마스터 (변경/표시)
- **FMX1 / FMZ1**: Earmarked Funds (예약/약정)
- **FMAVCCUSTDEF**: Availability Control 설정 점검
- **FMAVCREINIT**: Availability Control 원장 재초기화

### 3.3 흐름
```
1. 예산 편성 (FMBB)
   ↓
2. 예산 배정 (Distribution)
   ↓
3. 약정 (Earmarked Funds, FMZ1)
   ↓
4. 발의 (구매·계약)
   ↓
5. 집행 (PR/PO/Invoice)
   ↓
6. 정산·이월 (Year-End)
```

## 4. 공공 조달

### 4.1 한국 공공조달
- **나라장터** (KONEPS / g2b): 메인 조달 시스템
- **G2B → SAP 연동**: 계약 정보 흡수
- **국가계약법·지방계약법**:
  - 입찰 (전자입찰 의무화)
  - 적격심사·낙찰자 결정
  - 계약·이행 평가

### 4.2 입찰 과정
1. 사양 작성 (Request for Quotation)
2. 공고 (KONEPS)
3. 입찰 접수
4. 적격심사
5. 낙찰자 결정
6. 계약 체결
7. 이행·평가

### 4.3 SAP 지원
- **PR (Purchase Requisition)** 발의
- **RFQ (ME41)**: 견적 요청
- **PO (ME21N)**: 낙찰 후 발주
- **Contract (ME31K)**: 장기 계약

## 5. 국방 (Defense)

### 5.1 특수 요구사항
- **보안 등급**: Ⅰ급·Ⅱ급·Ⅲ급 비밀 분류
- **물자 추적**: 무기·탄약 단위별 추적
- **유지보수**: 군 장비 PM·CS 통합
- **인사**: 군인·군무원·민간 통합

### 5.2 한국 국방
- 국방 재정·군수는 군 자체 정보체계로 운영
- SAP는 공기업·민간 방산 협력사에서 사용
- 망분리 환경 — 외부 통신 강력 통제

## 6. PSCD (Tax & Revenue)

지방세·재산세·과태료 등 정부 수입 관리.

- **FPL9**: Account Balance Display
- **FPVA**: Dunning Proposal
- **FPE1**: Document Posting
- **FPF1**: Reconciliation Key 생성

## 7. 한국 공공 환경

### 망분리 환경
- 외부 인터넷 분리 (DMZ 통제)
- SAP 클라우드 사용 제한 (Private Cloud 검토)
- 외부 RFC: 보안 게이트웨이 경유

### 감사·통제
- **감사원 감사**: 정기 + 수시
- **국정감사**: 국회 (10월~)
- **내부통제평가**: 분기·연
- **내부회계관리제도(K-SOX)**: 외부감사법 적용 대상인 공기업만 해당. 기관별 적용 여부 확인

### 회계 특성
- **현금주의 + 발생주의 혼합**: 정부회계기준
- **예산 우선**: 모든 지출은 예산 통제 우선
- **연말 이월**: 미집행 예산 — 다음해 이월·소멸

## 8. 자주 마주치는 이슈

### 예산 초과 지출 차단
- 정상 차단: 예산 부족. FMAVC 임계값(tolerance limit)에 걸린 것이므로 예산 배정이나 전용으로 처리
- 차단이 안 되는 경우: AVC (Availability Control) 미활성. SPRO에서 AVC 활성 + 임계 설정 → FMAVCCUSTDEF로 점검

### KONEPS 연동 fail
- 원인: 정부 시스템 점검·인증서 만료·포맷 변경
- 해결: 인증서 갱신 + KONEPS 채널 점검

### 예산 이월 불일치
- 원인: Year-End cutoff 잘못
- 해결: FMJ2 (약정 이월) + 결산 절차 재실행

### 감사 대비 trail 누락
- 원인: CDPOS 보존 정책 미흡
- 해결: 기관 기록물 보존기간에 맞춰 보존·아카이빙 정책 수립 + 백업

## 9. 관련 SAP Note

- 이 저장소에 등록된 Note 없음. SAP for Me에서 컴포넌트 PSM-FM, FI-CA로 검색

## 10. 연관 sapstack 모듈

- `sap-fi` — 정부회계·예산
- `sap-mm` — 공공 조달
- `sap-hcm` — 공무원 관리
- `sap-pm` — 시설 유지보수
- `sap-bc` — K-SOX·망분리·전자세금계산서

## 11. Out of Scope

- 군 운영 시스템 (별도 군 자체 시스템)
- 세무 직접 처리 (PSCD 영역 별도)
- 공공기관 인사평가 (외부 시스템 일반적)
- 외교·국방 기밀 (외부 SAP 사용 불가)
