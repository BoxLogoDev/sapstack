# 재무회계(FI) IMG 구성 가이드 — 개요

## SPRO 경로
```
SPRO → Financial Accounting (FI)
```

## FI IMG 주요 영역

### 1. 기본 설정 (Basic Settings)
- **회사코드 정의** (T-code: OX02)
- **회계연도 변형** (T-code: OB29)
- **통화 정의** (T-code: OY03)

### 2. 총계정원장(GL) 설정
- **GL 계정 차트** (T-code: OB13)
- **계정 결정** (T-code: OBYC, VKOA, AO90)
- **필드상태그룹** (T-code: OBC4)
- **전기키** (T-code: OB41)

### 3. 채권/채무 회계
- **거래처 계정그룹** (T-code: 고객 OBD2, 공급업체 OBD3)
- **채권·채무 조정계정 정의** (T-code: FS00)
- **자동 반제 기준** (T-code: OB74, 실행은 F.13)

### 4. 자산회계(AA)
- **자산클래스** (T-code: OAOA, 클래스별 감가상각 영역은 OAYZ)
- **감가상각 영역** (T-code: OADB)
- **자산 계정결정** (T-code: AO90)

### 5. 세금 구성
- **세금코드 정의** (T-code: FTXP)
- **세금 절차** (T-code: OBQ3 정의, OBBG 국가 할당)
- **세금 계정결정** (T-code: OB40)

### 6. 기간 제어
- **기간 열기/닫기** (T-code: OB52)
- **특별기간 정의** (T-code: OB29)

### 7. 환율 관리
- **환율 유형** (T-code: OB07)
- **환율 정의** (T-code: OB08)
- **환율 손익 계정** (T-code: OBA1)

### 8. 송금 관리(Treasury)
- **하우스뱅크** (T-code: FI12)
- **은행명세서** (T-code: FF_5)
- **지급 프로그램** (T-code: FBZP)

## 구성 순서 (권장)

```
1단계 기본설정
  ├─ OB29: 회계연도 변형
  ├─ OY03: 통화
  └─ OX02: 회사코드

2단계 GL 및 계정
  ├─ OB13: GL 계정 차트
  ├─ OBC4: 필드상태그룹
  ├─ OBYC: 계정결정 (MM)
  ├─ VKOA: 계정결정 (SD)
  └─ AO90: 계정결정 (자산)

3단계 세금
  ├─ FTXP: 세금코드
  ├─ OBQ3/OBBG: 세금절차
  └─ OB40: 세금계정결정

4단계 자산회계
  ├─ OAOA/OAYZ: 자산클래스
  ├─ OADB: 감가상각영역
  └─ AO90: 자산계정결정

5단계 기간 제어
  └─ OB52: 기간 열기/닫기

6단계 환율 관리
  ├─ OB07: 환율유형
  └─ OB08: 환율정의

7단계 송금 관리
  ├─ FI12: 하우스뱅크
  └─ FBZP: 지급프로그램
```

## 공통 용어

| 용어 | 설명 |
|------|------|
| **Chart of Accounts (CoA)** | GL 계정 차트 |
| **Account Determination** | 거래 유형에 따른 자동 계정 결정 규칙 |
| **Field Status Group** | GL 계정별 전표 입력 필드 표시 설정 |
| **Posting Key** | 차변/대변, 계정유형, 필드 상태 제어 |
| **Controlling Area** | 원가 관리 영역 (회사코드를 할당) |
| **Cost Center** | 원가센터 |
| **Internal Order** | 내부오더 |

## ECC vs S/4HANA 주요 변경

| 항목 | ECC | S/4 |
|------|-----|-----|
| **GL 구조** | 합계 테이블(GLT0 또는 FAGLFLEXT) + BSEG | Universal Journal (ACDOCA) 단일 라인 아이템 |
| **자산회계** | Classic AA 또는 New AA | New AA만, 금액은 ACDOCA에 저장 |
| **환율 조정** | F.05 / FAGL_FC_VAL (계정: OBA1) | FAGL_FC_VAL (계정: OBA1) |
| **신총계정원장** | 선택 사항 | 기본 구조 (전환 시 자동 활성화) |
| **채권/채무 마스터** | 고객·공급업체 (XD01/XK01) | 비즈니스 파트너 (BP) |

## 체크리스트

- [ ] OB29: 회계연도 변형 정의
- [ ] OB13: GL 차트 생성
- [ ] OBC4: 필드상태그룹 설정
- [ ] FTXP: 세금코드 정의
- [ ] OADB: 감가상각 영역 설정
- [ ] OB52: 기간 열기/닫기
- [ ] FI12: 하우스뱅크 설정
- [ ] 접근권한: 사용자별 IMG 권한 부여 (PFCG, 점검은 SUIM)
