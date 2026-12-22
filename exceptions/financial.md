# Financial Error Messages (FI / 재무)

SAP Financial Accounting(FI)에서 자주 만나는 오류들. FI 트랜잭션은 `CX_*` 예외 클래스가 아니라 T100 메시지(메시지 클래스 + 번호)를 띄웁니다. 전표 입력, 기간마감, 계정 검증, 중복 등이 주요 영역입니다.

> 메시지 문구의 `&`는 실행할 때 값(회사코드, 계정 등)으로 바뀌는 자리입니다. 문구는 영문 로그온 기준이며 릴리스에 따라 조금 다를 수 있으니 번호로 찾으세요. 이 파일의 회사코드, 번호, 금액은 모두 예시입니다.

---

## F5 150: 전표 번호범위 없음
**카테고리**: FI / 전표 관리

**메시지**:
```
F5 150  In company code &, the number range & is missing for the year &
```
같은 원인으로 `NR 751 For object &1 &2, number range interval &3 does not exist &4`가 나오기도 합니다. 구간을 다 썼으면 `F5 695 Number range &2 in year &3 has been used up for company code &1`입니다.

**발생 조건**:
- FB01/FB50 전표 입력 시 해당 전표유형의 번호범위 구간이 없음
- 연도 의존 번호범위를 쓰는데 새 회계연도 구간을 만들지 않음
- 새 회사코드에 번호범위를 만들지 않음

**진단**:
1. **T-code: FBN1** (전표 번호범위 정의)
   - 회사코드 → 번호범위 번호, 회계연도(To Year), From/To 구간 확인
   - 전표유형(BLART)에 어떤 번호범위 번호가 붙어 있는지는 **OBA7**(전표유형 정의)에서 확인

2. **SE16N: NRIV 테이블** (전문가용)
   - OBJECT = "RF_BELEG", SUBOBJECT = 회사코드
   - TOYEAR(회계연도), NRRANGENR(번호범위 번호) 필터로 확인

**해결**:
```
1. FBN1 진입
2. 회사코드 입력 → 구간(Interval) 변경 → 다음 입력:
   - Number Range No.: 해당 전표유형에 지정된 번호 (OBA7에서 확인)
   - To Year: 대상 회계연도 (전년 구간 복사는 OBH2, 다른 회사코드로 복사는 OBH1)
   - From Number / To Number: 회사 기준에 맞는 구간 (예: 100000000 ~ 199999999)
3. Save
4. 번호범위는 저장해도 Transport에 자동 기록되지 않음 → 시스템별로 직접 등록하고 확인
```

**예방**:
- 연도 의존 번호범위를 쓰면 연말 전에 차년도 구간을 모든 회사코드에 생성
- 구간별 현재 번호를 정기적으로 보고 소진 전에 확장

**Note 검색**: SAP for Me에서 `F5 150`, `RF_BELEG`로 검색 (컴포넌트 FI-GL-GL)

---

## F5 201: 전기 기간이 열려 있지 않음
**카테고리**: FI / 기간마감

**메시지**:
```
F5 201  Posting period & & is not open
F5 286  Period &/& is not open for account type & and G/L &
```
- 권한 그룹 때문에 막히면 `F5A 094 No authorization for posting period & &`
- 자재이동에서 MM 기간이 안 맞으면 `M7 053 Posting only possible in periods &1 and &2 in company code &3`. OB52가 아니라 MM 기간(MMRV 조회, MMPV 이월)을 봐야 합니다.

**발생 조건**:
- OB52에서 닫힌 기간으로 전기 시도 (전기일자를 잘못 입력한 경우 포함)
- 전체(`+`) 행은 열었지만 해당 계정유형(A, D, K, M, S) 행이 닫혀 있음
- 특수 기간(예: 13~16)을 열지 않고 결산 조정 전표를 입력

**진단**:
1. **T-code: OB52** (기간 개폐 상태 확인)
   - Posting Period Variant별로 `+` 행과 계정유형 행을 모두 확인
   - 첫 번째 기간 구간에 권한 그룹이 있으면 F_BKPF_BUP 권한이 있는 사용자만 그 구간에 전기 가능

2. **OBBP**: 회사코드별 Posting Period Variant 배정 확인
   - 같은 Variant를 쓰는 회사코드는 OB52에서 함께 열리고 닫힘

3. **SE16N: T001B** (OB52가 저장되는 테이블)

**해결**:
```
옵션 1) 전기일자 수정
  - 잘못 입력한 날짜면 열린 기간의 날짜로 고침

옵션 2) 기간 재개 (결산 책임자 승인 후)
  - OB52: 해당 계정유형 행의 기간 구간을 조정하고, 전기가 끝나면 다시 닫음

옵션 3) 특수 기간 활용 (연말 결산 조정)
  - OB52에서 특수 기간을 열고, 전기일자는 마지막 정상 기간으로 두고 전표 헤더의 Period에 특수 기간 입력
  - 예: 회계연도 변형이 12개월 + 특수 기간 4개면 13~16

옵션 4) 권한 (K-SOX 감시 대상)
  - PFCG: 결산 담당 역할의 F_BKPF_BUP(전기 기간 권한 그룹) 값 확인
```

**예방**:
- 월 폐쇄 프로세스: 일상 거래 cutoff → OB52 폐쇄 → 결산 작업 순서 정의
- OB52 변경 권한과 전표 입력 권한을 역할별로 분리

**Note 검색**: SAP for Me에서 `F5 201`, `OB52`로 검색 (컴포넌트 FI-GL-GL)

---

## F5 506: G/L 계정이 회사코드에 없음
**카테고리**: FI / 계정(Account) 관리

**메시지**:
```
F5 506  G/L account & is not defined in company code &
F5 507  G/L account & is not defined in chart of accounts &
```

**발생 조건**:
- 계정번호 오입력
- 계정과목표 레벨에는 있지만(SKA1) 회사코드 레벨 데이터가 없음(SKB1) → F5 506
- 계정과목표에도 없음 → F5 507

**진단**:
1. **T-code: FS00** (GL 계정 정의)
   - 계정번호 + 회사코드로 조회

2. **FSS0**: 회사코드 레벨 GL 계정 데이터 확인
   - 계정번호 + Company Code (BUKRS) → 회사코드 데이터 존재 여부 조회

3. **OB62**: 회사코드에 배정된 계정과목표 확인

**해결**:
```
1. 계정번호 오입력이면 올바른 번호로 다시 입력
2. 회사코드 데이터가 없으면 계정 담당자가 FSS0 또는 FS00에서 생성
3. 전표 재입력
```

**예방**:
- 계정 신설 요청서에 사용할 회사코드를 함께 적음
- 이관 전 계정 매핑표를 대상 회사코드의 SKB1과 대조

**Note 검색**: SAP for Me에서 `F5 506`으로 검색 (컴포넌트 FI-GL-GL)

---

## F5 152 / F5 117: 전표 중복
**카테고리**: FI / 전표 중복

**메시지**:
```
F5 152  Document number & & & was already assigned
F5 117  Check whether document has already been entered under number & & &
M8 108  Check if invoice already entered under accounting doc. no. & &
```
- F5 152: 같은 회사코드, 전표번호, 회계연도의 전표가 이미 있음 (번호 중복)
- F5 117(FI), M8 108(MM 송장): 같은 공급업체 송장이 이미 있는 것으로 보임 (이중 송장 점검)

**발생 조건**:
- 외부 번호 지정 구간에서 이미 쓴 번호를 다시 입력하거나 인터페이스가 같은 번호를 보냄
- 번호범위의 현재 번호가 이관 등으로 실제 전표보다 뒤로 돌아감
- 인터페이스 재전송이나 배치 재실행으로 같은 송장이 두 번 들어옴

**진단**:
1. **FB03**: 회사코드 + 전표번호 + 회계연도로 기존 전표 조회
2. **FBN1**: 내부 번호 구간이면 현재 번호(Current Number)를 실제 마지막 전표번호와 비교
3. **이중 송장 점검 설정**: 공급업체 마스터 회사코드 데이터의 이중 송장 표시(LFB1-REPRF), MM 송장은 OMRDC
4. **WE05 / BD87**: IDoc으로 들어온 전표면 같은 데이터의 IDoc이 두 개인지 확인

**해결**:
```
옵션 1) 이미 이중으로 전기된 경우 (전기된 전표는 삭제할 수 없음)
  - FB08: FI 전표 역분개. MIRO 송장은 MR8M으로 취소
  - 이미 지급됐는지 먼저 확인

옵션 2) 번호 중복 (F5 152)
  - 외부 번호면 다른 번호로 재입력
  - 내부 번호면 NRIV의 현재 번호 문제이므로 담당자가 원인을 확인한 뒤 조정

옵션 3) 재전송 방지
  - 인터페이스에서 원거래번호를 참조(XBLNR)에 넣고, 전기 전에 같은 참조가 있는지 확인
```

**예방**:
- 인터페이스에 재전송 판별 키를 두고, 실패 건은 재전송 전에 전기 여부를 확인
- 번호범위를 다른 시스템으로 이관하지 않음 (현재 번호가 덮임)

**Note 검색**: SAP for Me에서 메시지 번호(`F5 152`, `F5 117`)로 검색 (컴포넌트 FI-GL-GL, FI-AP-AP)

---

## F5 351: 전기 차단된 계정
**카테고리**: FI / 계정 잠금

**메시지**:
```
F5 351  Account & & is blocked for posting
```
자재이동이나 송장 자동전기에서는 `M7 161 G/L account & blocked for posting in company code &`, `M8 007 G/L account & blocked/flagged for deletion`으로 나옵니다. 조정계정을 직접 입력했으면 차단이 아니라 `F5 354 Account & in company code & cannot be directly posted to`입니다.

**발생 조건**:
- 회사코드 레벨 전기 차단 (SKB1-XSPEB)
- 계정과목표 레벨 전기 차단 (SKA1-XSPEB)

**진단**:
1. **FS00**: 메뉴/버튼의 Block에서 차단 표시 확인
2. **FSP0 / FSS0**: 차단 레벨 구분
   - FSP0: 계정과목표 레벨 (그 계정과목표를 쓰는 모든 회사코드에 적용)
   - FSS0: 회사코드 레벨 (해당 회사코드만 적용)
3. **FS04**: 누가 언제 차단했는지 변경 이력 확인

**해결**:
```
1. 의도한 차단인지 먼저 확인 (폐기 계정이면 대체 계정으로 입력)
2. 의도하지 않은 차단이면 계정 담당자가 FS00에서 해제
3. 두 레벨의 차단이 모두 풀렸는지 재확인
```

**예방**:
- 차단/해제는 승인 후 처리하고, 차단 계정 목록을 정기적으로 검토

**Note 검색**: SAP for Me에서 `F5 351`로 검색 (컴포넌트 FI-GL-GL)

---

## M8 147: 자동 계정결정 누락
**카테고리**: FI-MM / Customizing

**메시지**:
```
M8 147  Account determination for entry & not possible
```

**발생 조건**:
- MIGO, MIRO, 출고 전기에서 자동전기 계정을 찾지 못함
- 새 플랜트(평가영역), 새 평가클래스, 새 이동유형을 쓰기 시작했는데 OBYC 설정이 빠짐

**진단**:
1. 메시지에 나온 키를 적어 둠: 계정과목표, 거래키(BSX, WRX, GBB 등), 평가그룹코드, 계정 수정자, 평가클래스
2. **OBYC**: 그 키 조합의 행이 있는지 확인 (테이블 T030)
3. **MM03**: 회계 뷰의 평가클래스(MBEW-BKLAS)가 맞는지 확인
4. **OMWB**: 자재 + 플랜트 + 이동유형으로 계정결정 시뮬레이션

**해결**:
```
1. 평가클래스가 잘못됐으면 자재 마스터를 고침 (재고가 있으면 제약이 있으므로 담당자와 협의)
2. 설정 누락이면 OBYC에 행 추가 → Transport로 이관
3. 전기를 다시 시도
```

**예방**:
- 새 플랜트, 새 평가클래스 추가 체크리스트에 OBYC와 OMWB 시뮬레이션을 포함

**Note 검색**: SAP for Me에서 `M8 147`로 검색 (컴포넌트 MM-IV, MM-IM)

---

## KI 161 / KI 235: 원가센터 오류
**카테고리**: FI-CO / 원가센터

**메시지**:
```
KI 161  Cost center &/& does not exist on &.
KI 235  Account & requires an assignment to a CO object
KI 170  Cost center &1/&2 locked for primary postings at this time
```

**발생 조건**:
- KI 161: 관리회계 영역에 원가센터가 없거나, 메시지에 나온 날짜가 유효기간 밖
- KI 235: 비용 계정(원가요소)에 원가센터, 오더, WBS 같은 CO 객체를 넣지 않음
- KI 170: 원가센터 마스터에 실제 1차 원가 차단 표시가 있음

**진단**:
1. **KS03**: 원가센터의 유효기간(Valid From/To)과 Control 탭의 차단 표시 확인
2. **KS13**: 원가센터 목록에서 번호 확인
3. **OKKP**: 회사코드가 올바른 관리회계 영역에 배정됐는지 확인
4. **OKB9**: 자동전기라 직접 입력할 수 없으면 기본 계정지정 확인

**해결**:
```
1. 번호 오입력이면 다시 입력
2. 유효기간 문제면 KS01/KS02로 해당 기간의 원가센터를 준비
3. KI 235면 전표 항목에 CO 객체를 입력하거나 OKB9에 기본값을 설정
```

**예방**:
- 조직개편 때 원가센터 유효기간과 표준 계층(OKEON)을 함께 정비

**Note 검색**: SAP for Me에서 `KI 161`, `KI 235`로 검색 (컴포넌트 CO-OM-CCA)

---

## F5 730: 회사코드 간 거래 계정 없음
**카테고리**: FI / 회사간 거래

**메시지**:
```
F5 730  No accts maintained for company code clearing between comp.cds & and &.
```

**발생 조건**:
- 한 전표에 두 회사코드를 입력했는데(FB01의 New Company Code 등) 그 쌍의 상계 계정이 없음

**진단**:
1. **OBYA**: 회사코드 쌍의 채권/채무 상계 계정과 전기키 확인
2. **FS00**: 상계 계정이 두 회사코드에 모두 필요한 데이터로 있는지 확인
3. **OX15 / OBY6**: 연결 목적의 거래 파트너 회사(Company) 정의와 회사코드 배정 (F5 730의 직접 원인은 아님)

**해결**:
- OBYA에서 회사코드 쌍을 정의하고 양쪽의 채권/채무 계정과 전기키를 지정

**Note 검색**: SAP for Me에서 `F5 730`, `OBYA`로 검색 (컴포넌트 FI-GL-GL)

---

**Last Updated**: 2026-12-22  
**Total Entries**: 8  
**Maintenance Cycle**: Quarterly (SAP Note Updates)
