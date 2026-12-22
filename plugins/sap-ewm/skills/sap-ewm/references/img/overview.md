# EWM IMG 개요

## EWM 모듈 구조

SAP EWM (Extended Warehouse Management)은 고급 창고 관리 및 자동화 기능을 제공하는 창고 관리 솔루션입니다.

### 배포 유형

```
1. Embedded EWM (S/4HANA 내장)
   ├─ S/4HANA 1610부터 제공
   ├─ 같은 시스템의 MM/SD/PP와 통합
   └─ 기본(Basic)·고급(Advanced) 기능의 라이선스 구분 확인

2. Decentralized EWM (분산 배포)
   ├─ ERP와 분리된 별도 시스템에서 EWM 실행
   ├─ S/4HANA 기반 (1809 FPS 이후), 이전 세대는 SAP EWM 9.x (NetWeaver/SCM 기반)
   ├─ 마스터 데이터는 ALE/DRF, 납품은 큐 기반 RFC로 연동
   └─ ERP와 독립적으로 운영하거나 처리량이 큰 창고에 적합

ECC의 WM(LE-WM)은 EWM과 다른 별도 제품입니다 (sap-wm 스킬 참조)
```

## IMG 트리 구조

```
SPRO → SCM Extended Warehouse Management → Extended Warehouse Management
├── Master Data (Define Storage Type, 저장섹션, 빈, Activity Area)
├── Goods Receipt Process (Strategies: 저장타입 탐색, Putaway Rules)
├── Goods Issue Process (Strategies: Stock Removal Rule, Wave Management)
├── Internal Warehouse Processes (보충, 재고실사 등)
├── Cross-Process Settings (Warehouse Task, Warehouse Order, Handling Unit 등)
└── Mobile Data Entry (RF Framework, RF Menu Manager, Verification Control)
```

위 트리는 주요 영역 요약이며 전체 목록이 아닙니다.

## 핵심 IMG 경로

| 영역 | SPRO 경로 | 주요 T-code |
|------|----------|-----------|
| **Cross-Process** | EWM → Cross-Process Settings | SPRO (Warehouse Process Type), /SCWM/MON |
| **Goods Receipt** | EWM → Goods Receipt Process | SPRO (Strategies), /SCWM/PRDI, /SCWM/TODLV_I |
| **Goods Issue** | EWM → Goods Issue Process | /SCWM/WAVE, /SCWM/TODLV_O, /SCWM/PRDO |
| **Resources** | EWM → Master Data | /SCWM/LS01, /SCWM/RSRC |
| **RF Framework** | EWM → Mobile Data Entry | SPRO (RF Framework), /SCWM/RFUI (실행) |

## 프로세스 흐름도

```
┌──────────────────────────────────────────────────────────┐
│              Purchase Order (MM) or Sales Order (SD)     │
└────────────────────────┬─────────────────────────────────┘
                         │
        ┌────────────────┴────────────────┐
        ▼                                  ▼
┌─────────────────┐              ┌─────────────────┐
│  INBOUND (입하)  │              │  OUTBOUND (출고) │
│                 │              │                 │
│ 1. GR Posting   │              │ 1. Release      │
│    (Goods       │              │    Wave         │
│    Receipt)     │              │                 │
│                 │              │ 2. Generate     │
│ 2. Putaway      │              │    Warehouse    │
│    (적치)        │              │    Task         │
│                 │              │                 │
│ 3. Stock        │              │ 3. Pick         │
│    Update       │              │                 │
└────────┬────────┘              │ 4. Pack         │
         │                       │                 │
         │                       │ 5. Load Truck   │
         │                       │                 │
         │                       │ 6. Ship         │
         │                       └────────┬────────┘
         │                               │
         └───────────────┬───────────────┘
                         │
        ┌────────────────┴────────────────┐
        ▼                                  ▼
┌──────────────────┐           ┌──────────────────┐
│ INTERNAL (내부)   │           │ ANALYTICS        │
│                  │           │                  │
│ 1. Replenish     │           │ 1. Utilization   │
│ 2. Rearrange     │           │ 2. Performance   │
│ 3. Inventory     │           │ 3. KPI           │
│    Count         │           │ 4. Dashboard     │
└──────────────────┘           └──────────────────┘
```

## 한국 특화 설정

### 창고 운영 특성
- **위탁 재고**: 위탁품(Consignment)은 소유자 구분으로 관리
- **수입/수출**: 통관 구역 분리, HS Code와 통관 문서는 GTS 등 별도 시스템에서 관리
- **택배 연동**: 택배사 API 연동
- **로컬 창고**: 수도권(서울, 경기), 부산, 대구 등 다중 거점

### 한국 전자상거래 특성
- **빠른 배송**: 당일·익일 배송용 Wave 컷오프 설계
- **반품/교환**: 고객 귀책 vs 회사 귀책 구분

## ECC WM vs S/4 EWM 차이

| 항목 | ECC WM | S/4 EWM |
|------|-----------|---------|
| **작업 문서** | Transfer Requirement / Transfer Order | Warehouse Task / Warehouse Order |
| **ERP 연결** | 자재문서·납품과 직접 연결 | 납품(입고·출고) 기준 연결 |
| **적치** | 저장타입별 적치 전략 | 저장타입 탐색 + Putaway Rule, 슬로팅 |
| **RF** | LM00 | RF 프레임워크 (/SCWM/RFUI) |
| **모니터링** | 개별 리포트 (LX02, LT22 등) | Warehouse Monitor (/SCWM/MON) |
| **노무 관리, 자동 설비 제어** | 제한적 | Labor Management, Material Flow System |

## 구성 순서 (중요)

1. **기본 설정** (Cross-Process)
   - Storage Type (저장타입) 정의
   - Storage Section, Bin 타입 정의
   - Warehouse Process Type (입하/출고/내부)

2. **입하 프로세스** (Goods Receipt)
   - Warehouse Process Type 결정
   - Putaway Strategy 설정
   - Inbound Integration 확인

3. **출고 프로세스** (Goods Issue)
   - Wave Management 설정
   - Picking Strategy 정의
   - Packing Material 설정

4. **자원 관리** (Resources)
   - Resource Type, Resource Group, Queue
   - 빈 생성과 정렬
   - Handling Unit (HU) 타입

5. **RF 프레임워크** (Radio Frequency)
   - RF Menu 구성
   - RF Transaction 커스터마이징
   - Verification Profile 적용

6. **테스트 및 운영**
   - 파일럿 테스트 (특정 부서)
   - 성과 모니터링
   - 라이브 전환

---

**다음 단계**: [창고프로세스유형](warehouse-process-type.md) 가이드를 참조하세요.
