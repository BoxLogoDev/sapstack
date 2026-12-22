# RF 프레임워크 (Radio Frequency Framework) IMG 구성 가이드

## SPRO 경로

```
SPRO → SCM Extended Warehouse Management → Extended Warehouse Management
  → Mobile Data Entry
     ├── Radio Frequency (RF) Framework (논리 트랜잭션, 프로필)
     ├── RF Menu Manager (메뉴)
     └── Verification Control (검증)
실행: T-code /SCWM/RFUI (Log On to RF Environment)
```

활동 제목은 릴리스에 따라 다를 수 있으므로 SPRO에서 'Mobile Data Entry' 아래를 확인합니다.

## 필수 선행 구성

- [ ] 저장타입, 빈 정의 — SPRO → Master Data, 빈은 T-code: /SCWM/LS01
- [ ] Warehouse Process Type 설정 — SPRO → Cross-Process Settings → Warehouse Task
- [ ] Queue, Resource Group 정의와 Resource 등록 — SPRO, T-code: /SCWM/RSRC
- [ ] RF 단말기(바코드 스캐너) 준비

## 단말기 연결 방식

| 방식 | 대상 |
|------|------|
| ITSmobile | 브라우저 기반 단말기 |
| SAPConsole | 문자 기반 단말기 |
| SAP GUI | GUI가 있는 단말기 |

## 구성 단계

### 1단계: 논리 트랜잭션과 화면

RF 프레임워크는 화면을 코드에 고정하지 않고 아래 요소로 나누어 구성합니다.

| 요소 | 역할 |
|------|------|
| Logical Transaction | RF 업무 하나 (예: 입고 납품별 적치, 피킹) |
| Step | 트랜잭션 안의 단계와 화면 |
| Function Code | 키나 버튼에 연결된 동작 |
| Presentation Profile | 창고별 화면·메뉴 변형 |
| Personalization Profile | 사용자 그룹별 변형 |
| Display Profile | 단말기 화면 크기와 템플릿 |

기존 단계의 순서와 화면은 설정으로 바꿀 수 있습니다. 새 필드 검증이나 새 업무 로직은 ABAP 개발(함수 모듈, BAdI)이 필요합니다.

### 2단계: RF Menu 구성

```
SPRO → Mobile Data Entry → RF Menu Manager
```

- 표준 메뉴를 복사해 Presentation/Personalization Profile별로 메뉴를 만들고 필요한 논리 트랜잭션만 배치
- 예시 구성:

```
입고: 하차, 적치
출고: 시스템 안내 피킹, 포장, 적재
내부: 보충, 임의 이동, 재고실사
조회: 빈별 재고, 제품별 재고
```

- 작업자가 메뉴에서 고르지 않고 Queue의 다음 창고오더를 받는 방식(system-guided)도 지원

### 3단계: 검증 (Verification Control)

```
SPRO → Mobile Data Entry → Verification Control
빈의 검증 필드 관리: T-code /SCWM/LX45
```

- 작업자가 스캔한 값과 창고작업의 값(빈, 제품, HU, 수량 등)을 비교
- 빈 스캔은 빈 번호가 아니라 빈 마스터의 **검증 필드** 값과 비교하므로, 라벨 바코드와 검증 필드가 같아야 함
- 설정으로 할 수 있는 일은 화면에 있는 검증 필드를 끄거나 켜는 것. 화면에 없는 필드는 개발로 추가
- 불일치하면 진행할 수 없음. 비상 처리는 예외 코드(exception code)로 기록

설계 예시 (수준 구분은 사내 기준):

| 대상 | 검증 항목 |
|------|----------|
| 일반 부품 | 빈 |
| 전자제품 | 빈, 제품 |
| 의약품·식품 | 빈, 제품, 배치, 수량 |

### 4단계: 단말기 프로필

```
단말기 등록: T-code /SCWM/PRDVC (Maintain Presentation Devices)
```

- 단말기마다 Display Profile을 지정하고 로그온할 때 선택
- 화면 크기가 다른 단말기는 별도 Display Profile을 만들어 연결
- 한글 표시: 로그온 언어를 한국어로 하고 화면 텍스트 번역과 단말기의 글꼴·브라우저 지원을 확인. 한글 전용 프로필을 켜는 방식이 아님

### 5단계: 바코드

- GS1-128(EAN 128)은 표준 지원. 다른 구조의 바코드는 Mobile Data Entry 설정이나 BAdI로 해석 규칙 추가
- 제품의 EAN/UPC는 제품 마스터의 단위별 GTIN으로 등록

## 구성 검증

```
/SCWM/RFUI: 창고번호, 리소스, 단말기로 로그온 → 메뉴와 화면 순서 확인
/SCWM/MON: 리소스별 창고오더, 미확인 작업 확인
SLG1: 오류 로그 확인
```

파일럿에서는 거래당 처리 시간과 오류율을 측정하고, 목표값은 기존 실적을 기준으로 정합니다.

## 주의사항

1. **과도한 검증**: 모든 단계에서 모든 필드를 스캔하면 처리 속도가 떨어짐 → 제품과 위험도별로 차등 적용
2. **메뉴 구조 복잡성**: 메뉴는 얕게 유지하고 자주 쓰는 업무를 위에 배치
3. **검증 필드 미설정**: 빈의 검증 필드가 비었거나 라벨과 다르면 스캔이 거부됨 → /SCWM/LX45로 정비
4. **작업이 보이지 않음**: 리소스의 Resource Group과 Queue 할당, 창고오더의 Queue 확인
5. **네트워크**: RF 거래는 온라인 처리이므로 무선 음영 구역을 먼저 해소. 브라우저 접속은 HTTPS로 구성

---

**연관 문서**: [프로세스 유형](warehouse-process-type.md) | [Wave/Packing](wave-packing.md)
