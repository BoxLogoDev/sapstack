# 여신관리(Credit Management) IMG 구성 가이드

## SPRO 경로
**ECC**:
- `SPRO → Enterprise Structure → Definition → Financial Accounting → Define Credit Control Area`
- `SPRO → Sales and Distribution → Basic Functions → Credit Management/Risk Management`

**S/4**: `SPRO → Financial Supply Chain Management → Credit Management`

T-codes: **OB45** (여신관리영역), **OB01** (Risk Category), **OVA8** (자동 여신검사), **FD32** (ECC 고객 한도), **UKM_BP** (S/4 한도)

## 필수 선행 구성
- [ ] 회사코드 및 통화 설정 (OX02)
- [ ] 고객 마스터 — ECC: XD01/XD02, S/4: BP
- [ ] 판매조직 (OVX5) 및 판매영역 (OVXG)

## 핵심 개념: ECC vs S/4 여신관리

```
ECC (FI-AR Credit Management)
├─ 고객 + 여신관리영역(Credit Control Area) 단위로 한도 관리 (FD32)
├─ Risk Category 수동 지정 (고객 + 여신관리영역)
└─ 자동 여신검사 (OVA8)

S/4HANA (FSCM Credit Management)
├─ Business Partner + Credit Segment 단위로 한도 관리 (UKM_BP)
├─ Scoring과 한도 계산 규칙 사용 가능
└─ 자동 여신검사 (OVA8에서 SAP Credit Management 검사 사용)
```

## 구성 단계

### 1단계: Credit Control Area 정의 (OB45)

1. **OB45** — 여신관리영역 정의
   - 통화
   - Update 그룹: 미결 오더·납품·청구 금액을 언제 여신 노출액에 반영할지 결정
   - 신규 고객 기본값: Risk Category, 한도, 담당 그룹
2. **OB38** — 회사코드를 여신관리영역에 할당
3. **OVFL** — 필요 시 판매영역에 여신관리영역 할당

### 2단계: Risk Categories 정의 (OB01)

T-code: **OB01** (여신관리영역별 Risk Category)

| Risk Category | 명칭 (예시) |
|---------------|------------|
| 001 | 우량 |
| 002 | 보통 |
| 003 | 관찰 |

여기서는 코드와 명칭만 정의합니다. 한도는 고객별로(FD32), 검사 방식은 OVA8에서 정합니다.

담당자 그룹은 **OB51** (Credit Representative Group)에서 정의합니다.

### 3단계: 문서유형별 검사 할당

| T-code | 대상 | 내용 |
|--------|------|------|
| **OVAK** | 판매오더 유형 | 검사 방식(자동 검사는 D, S/4는 D만 사용)과 오더용 여신그룹 |
| **OVAD** | 납품 유형 | 납품·출고용 여신그룹 |
| **OVA7** | 항목 카테고리 | 여신 관련 여부 |

### 4단계: Credit Check 활성화 (OVA8)

T-code: **OVA8** (Automatic Credit Control)

`여신관리영역 + Risk Category + 여신그룹` 조합마다 설정합니다.

| 검사 | 내용 |
|------|------|
| Static | 미결 오더 + 미결 납품 + 미결 청구 + 미수금을 한도와 비교 |
| Dynamic | Static과 같지만 기간(horizon) 이후 납품될 오더는 제외 |
| Document value | 문서 1건의 최대 금액 |
| Critical fields (ECC) | 지급조건 등 중요 필드 변경 |
| Oldest open item / Max dunning level | 연체 기간, 독촉 수준 |
| SAP Credit Management (S/4) | UKM_BP의 한도와 검사 규칙으로 검사 |

S/4HANA에서는 OVA8에서 SAP Credit Management 검사를 켜고, 한도 사용률·문서 금액·연체·독촉 수준 검사는 Credit Management의 검사 규칙에서 정합니다.

검사마다 반응(경고 또는 오류)과 여신 차단 상태 설정 여부를 정합니다.

### 5단계: 고객별 Credit Limit 설정

**ECC — FD32** (조회: FD33)

```
고객 + 여신관리영역
├─ Credit limit
├─ Risk category (OB01)
├─ Credit representative group (OB51)
└─ Blocked 표시
```

**S/4 — UKM_BP**

```
Business Partner (Role: SAP Credit Management)
├─ Credit Profile: Scoring 규칙, Risk Class
└─ Credit Segment Data: 한도, 유효기간, 차단 표시
```

### 6단계: 판매오더에서의 신용검증 (VA01)

```
예시: 한도 500,000 / 현재 노출액 150,000
├─ 신규 오더 200,000 → 노출액 350,000 → 통과
└─ 신규 오더 400,000 → 노출액 550,000 → 초과
   └─ OVA8 설정에 따라 경고, 오류 또는 여신 차단 상태로 저장
```

**차단 문서 처리 (ECC):** S/4HANA에서는 VKM1~VKM5를 쓸 수 없고 Documented Credit Decision(UKM_MY_DCDS, UKM_CASE)으로 처리합니다.

| T-code | 용도 |
|--------|------|
| VKM1 | 여신 차단된 SD 문서 목록 → 해제 |
| VKM2 | 해제된 문서 목록 |
| VKM3 | 문서번호로 판매오더 조회·해제 |
| VKM4 | 전체 SD 문서 |
| VKM5 | 납품 문서 |

## S/4HANA Credit Management (FSCM)

| T-code | 용도 |
|--------|------|
| UKM_BP | Business Partner 여신 데이터 |
| UKM_MALUS_DSP | 한도 사용률 목록 |
| UKM_COMMITMENTS | 여신 노출액 조회 |
| UKM_MY_DCDS | 여신 차단 문서의 Documented Credit Decision 처리 |

구성은 SPRO에서 Credit Segment 정의 → 여신관리영역에 Credit Segment 할당 → Risk Class와 Scoring 규칙 정의 순서로 진행합니다.

## 구성 검증

### 검증 1: 여신관리영역
- [ ] OB45: 통화, Update 그룹
- [ ] OB38: 모든 회사코드 할당

### 검증 2: Risk Category와 자동 검사
- [ ] OB01: Risk Category 정의
- [ ] OVA8: 사용하는 모든 Risk Category + 여신그룹 조합이 존재

### 검증 3: 고객 신용한도 확인
- [ ] ECC: FD33, 노출 현황은 F.31
- [ ] S/4: UKM_BP, UKM_MALUS_DSP

### 검증 4: 실제 판매오더로 테스트 (VA01)
- [ ] 한도 이내 오더 → 정상 저장
- [ ] 한도 초과 오더 → 설정한 반응 발생, 차단 문서 목록에 표시 (ECC: VKM1, S/4: UKM_MY_DCDS)
- [ ] 차단 해제 후 납품 생성 가능

## 주의사항

### 1. Credit Check 미활성화 → 신용위험 증가
**문제**: OVAK에서 오더 유형에 검사 방식이 지정되지 않음
**해결**: OVAK에서 자동 검사와 여신그룹 지정, OVA8 조합 확인

### 2. Risk Category 미지정 고객 → 검사 누락
**문제**: 고객에 Risk Category가 없어 OVA8의 어떤 조합과도 맞지 않음
**해결**: OB45의 신규 고객 기본값 설정, 기존 고객은 FD32(ECC) 또는 UKM_BP(S/4)에서 보완

### 3. 노출액(Exposure) 불일치 → 잘못된 한도 판단
**문제**: 미결 오더·납품 금액이 실제 문서와 다름
**해결**: OB45의 Update 그룹 확인. ECC는 SA38에서 RVKRED77(여신 데이터 재구성)을 실행하며, 문서 처리가 없는 시간에 테스트 시스템에서 먼저 확인

### 4. 자동블로킹 과도 → 판매 기회 손실
**문제**: 모든 Risk Category에 같은 검사를 적용
**해결**: OVA8에서 Risk Category별로 검사와 반응을 다르게 설정, 해제 권한자와 처리 시간 지정

## ECC vs S/4HANA 차이점

| 항목 | ECC | S/4HANA |
|------|-----|---------|
| 한도 관리 | FD32 | UKM_BP |
| 관리 단위 | 고객 + 여신관리영역 | Business Partner + Credit Segment |
| 신용도 평가 | Risk Category 수동 지정 | Risk Class (Scoring 규칙 사용 가능) |
| 노출 현황 | F.31 | UKM_MALUS_DSP, UKM_COMMITMENTS |
| 자동 검사 | OVA8 | OVA8 + SAP Credit Management 검사 규칙 |
| 차단 문서 해제 | VKM1 ~ VKM5 | Documented Credit Decision (UKM_MY_DCDS) |

## 참고 자료

- **T-codes**: OB45/OB38(여신관리영역), OB01(Risk Category), OVAK/OVAD/OVA7(할당), OVA8(자동 검사), FD32/FD33(ECC 한도), UKM_BP(S/4 한도), VKM1(ECC 차단 해제), UKM_MY_DCDS(S/4 차단 해제)
