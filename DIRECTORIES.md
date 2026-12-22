# sapstack Directory Structure — New Additions

**Created**: 2026-04-13  
**Purpose**: Operations-focused SAP diagnostics catalog (not ABAP development)

---

## Directory 1: `exceptions/` — SAP Exception Class Catalog

Catalog of SAP error situations, organized by module. Class-based exceptions are mostly an ABAP runtime topic. Users of FI, MM, and SD transactions see T100 messages (message class + number), so search by message first.

### Files

| File | Lines | Content |
|------|-------|---------|
| `README.md` | 150 | Overview, how to search, exception categories, Evidence Loop usage |
| `financial.md` | 330 | FI messages (8) |
| `logistics.md` | 280 | MM/SD messages (7) |
| `abap-runtime.md` | 250 | ABAP runtime errors and exception classes (6) |
| `integration.md` | 190 | Web service, IDoc, RFC, OData, CPI errors (6) |
| `security.md` | 150 | Authorization and logon messages (4) |

### Error Situations Covered

**Financial (FI)**:
- `F5 150` — Number range missing for the fiscal year (FBN1)
- `F5 201` — Posting period not open (OB52)
- `F5 506` — G/L account not defined in the company code (FS00)
- `F5 152` / `F5 117` — Document number already assigned, possible duplicate invoice
- `F5 351` — Account blocked for posting (FS00)
- `M8 147` — Automatic account determination missing (OBYC)
- `KI 161` / `KI 235` — Cost center not valid, or CO object missing (KS03)
- `F5 730` — Cross-company-code clearing accounts missing (OBYA)

**Logistics (MM/SD)**:
- `M3 351` — Material not maintained in the plant (MM03)
- `M7 292` / `M3 352` — Storage location missing, or not maintained for the material
- `QA 495` — Inspection stock can only be changed in QM
- `M7 021` — Stock deficit, including book and physical differences (MB51, MI20)
- `M7 210` / `12 007` — Batch shelf life
- `V1 150` — Credit limit exceeded, customer blocked
- `VL 150` — Not enough available stock for the delivery

**ABAP Runtime (SY/Technical)**:
- `CX_SY_DYN_CALL_ILLEGAL_TYPE` — Parameter type does not match the called interface
- `CX_SY_NO_HANDLER` — Exception not declared or caught (`UNCAUGHT_EXCEPTION`)
- `CX_SY_OPEN_SQL_DB` — Database error during an Open SQL statement
- `CX_SY_CONVERSION_NO_NUMBER` — Cannot convert to numeric
- `CX_SY_MOVE_CAST_ERROR` — Down cast to an incompatible type
- RFC call failure (`COMMUNICATION_FAILURE` / `SYSTEM_FAILURE`, check SM59)

**Integration and Security**: see `integration.md` and `security.md`

### Template Format (per exception)

```markdown
## <Message class + number>: <Error situation>
**Category**: Module / Area
**Message**: official message text, or runtime error + CX_* class from ST22

**When it occurs**: (발생 조건)
**Diagnosis**: (조회 T-code, 테이블)
**Resolution**: (해결 절차 step-by-step)
**Prevention**: (재발 방지)
**Note search**: (확인된 Note 번호 또는 검색어)
```

### sapstack Integration

- **Evidence Loop**: Detect the message number or exception class in user input → lookup in catalog
- **Intelligent Diagnosis**: Present T-codes, tables, common causes to user for self-diagnosis
- **Knowledge Base**: SAP Notes, historical fixes

---

## Directory 2: `hooks/` — sapstack Automation Hooks

Lifecycle-based automation hooks for Evidence collection, diagnosis, and verdict execution.

### Files

| File | Lines | Content |
|------|-------|---------|
| `README.md` | 140 | Lifecycle stages, hook schema, context variables |
| `pre-evidence-collect.md` | 120 | PRE_EVIDENCE_COLLECT hooks (PII scan, classify, auth check) |
| `period-end-guard.md` | 100 | PERIOD_END_GUARD hooks (month-end validation) |
| `transport-validator.md` | 120 | TRANSPORT_IMPORT hooks (dependency, impact, backup) |
| `sample-hooks.json` | 80 | Real JSON config (copy to `.sapstack/hooks.json`) |

### Hook Lifecycle

```
SESSION_START
    ↓
PRE_EVIDENCE_COLLECT (pii-scan, classify, validate-auth, assess-sensitivity)
    ↓
EVIDENCE_COLLECTED (exception-matcher, dump-analyzer)
    ↓
POST_DIAGNOSIS (save-diagnosis)
    ↓
VERDICT_CONFIRMED (notify-slack, create-jira-issue, notify-teams)
    ↓
PERIOD_END_GUARD (ob52-check, gr-ir-check, idoc-check, checklist)
    ↓
TRANSPORT_IMPORT (dependency-check, impact-analysis, backup-trigger, risk-assessment)
    ↓
SESSION_END (session-backup, sync-to-craft)
```

### Hook Scripts Implemented

**Pre-Evidence Collection**:
- `pii-scan.sh` — Auto-mask Korean PII (주민번호, 사원번호, 이메일, 전화, 계좌, 신용카드)
- `classify.sh` — Auto-categorize evidence (FI/MM/SD/PP/HR/SY/IF/SEC)
- `validate-auth.sh` — Detect sensitive T-codes (SE38, PFCG, SU01) for K-SOX audit
- `assess-sensitivity.sh` — Classify sensitivity level (PUBLIC/INTERNAL/CONFIDENTIAL/RESTRICTED)

**Period-End Guard** (기간마감 전):
- `ob52-check.sh` — Verify posting period status (normal + special periods)
- `gr-ir-check.sh` — Reconcile GR/IR clearing differences (MB5S, MR11)
- `idoc-check.sh` — Monitor open IDocs (errors such as 02/26/29/51/56, waiting such as 30/64)
- `checklist.sh` — Generate month-end close checklist (Cash/Payables/Inventory/Assets/GL/Compliance)

**Transport Validator** (Customizing 이관 전):
- `dependency-check.sh` — Analyze impact on dependent programs/FMs/roles
- `impact-analysis.sh` — Identify affected modules (FI/MM/SD) and users
- `backup-trigger.sh` — Auto-trigger DB backup (FULL for PROD, INCREMENTAL for QA)
- `risk-assessment.sh` — Score transport risk (0-100) based on object count, testing, structural changes

### Hook Configuration (sample-hooks.json)

```json
{
  "version": "2.0",
  "enabled": true,
  "hooks": {
    "PreEvidenceCollect": [
      { "matcher": "*", "command": "bash hooks/scripts/pii-scan.sh" },
      { "matcher": "*", "command": "bash hooks/scripts/classify.sh" },
      ...
    ],
    "PeriodEndGuard": [
      { "matcher": "period:month_end", "command": "bash hooks/scripts/period-end-guard.sh" }
    ],
    "TransportImport": [
      { "matcher": "transport:*", "command": "bash hooks/scripts/transport-validator.sh" }
    ]
  }
}
```

**To activate**: Copy `sample-hooks.json` → `.sapstack/hooks.json`

### Context Variables (auto-set)

```bash
SAPSTACK_SESSION_ID              # Current session UUID
SAPSTACK_USER                    # SAP user (from WD_USERNAME)
SAPSTACK_SYSTEM                  # SAP system (D00, P01, TST)
SAPSTACK_EVENT_TYPE              # Hook type (PRE_EVIDENCE_COLLECT, etc.)
SAPSTACK_EVIDENCE_FILE           # Path to evidence input
SAPSTACK_EXCEPTION_MATCHED       # Detected message number or exception class
SAPSTACK_TRANSPORT_REQUEST       # Transport ID (for transport hooks)
SAPSTACK_TARGET_SYSTEM           # Target system for transport
SAPSTACK_SLACK_WEBHOOK           # From env variable
SAPSTACK_JIRA_TOKEN              # From env variable
SAPSTACK_CONFIG_DIR              # ~/.sapstack
```

---

## Usage Examples

### 1. Exception Lookup (Manual)
```bash
# Find entries about posting periods
grep -l "OB52" ./exceptions/*.md

# Read the matching lines in the FI catalog
grep -n -B 10 -A 10 "OB52" exceptions/financial.md
```

### 2. Enable All Hooks
```bash
# Copy sample config
cp hooks/sample-hooks.json ~/.sapstack/hooks.json

# Verify
sapstack hooks list

# Run pre-collect hooks on test file
sapstack hooks test --hook pre-evidence-collect --input ./test-screenshot.png
```

### 3. Period-End Guard (Manual trigger)
```bash
# Run all month-end checks
sapstack hooks trigger period-end-guard

# Check report
cat ~/.sapstack/reports/period-end-guard-$(date +%Y%m%d).txt
```

### 4. Transport Validation
```bash
# Validate before transport import
sapstack hooks trigger transport-import \
    --transport DEVK910001 \
    --target-system P01

# Review risk assessment
cat ~/.sapstack/reports/transport-risk-DEVK910001.txt
```

---

## File Structure

```
sapstack/
├── exceptions/
│   ├── README.md                    (목적, 분류체계, Evidence Loop 통합)
│   ├── financial.md                 (FI 메시지 8개)
│   ├── logistics.md                 (MM/SD 메시지 7개)
│   ├── abap-runtime.md              (ABAP 런타임 오류 6개)
│   ├── integration.md               (Web Service, IDoc, RFC, OData, CPI 6개)
│   └── security.md                  (권한, 로그온 4개)
│
├── hooks/
│   ├── README.md                    (lifecycle, schema, context variables)
│   ├── pre-evidence-collect.md      (4개 훅: PII, classify, auth, sensitivity)
│   ├── period-end-guard.md          (4개 훅: OB52, GR/IR, IDoc, checklist)
│   ├── transport-validator.md       (4개 훅: dependency, impact, backup, risk)
│   └── sample-hooks.json            (실제 사용 설정)
│
└── (existing .sapstack/, AGENTS.md, CHANGELOG.md, etc.)
```

---

## Integration Points

### With Evidence Loop
1. User submits error screenshot/log
2. `PRE_EVIDENCE_COLLECT` hooks auto-mask PII + classify
3. `EVIDENCE_COLLECTED` hook detects the message number or exception class (CX_*)
4. sapstack loads matching entry from `exceptions/*.md`
5. Presents diagnosis (T-codes, common causes, SAP Notes)

### With Period-End Process
1. Monthly calendar trigger (25th) or manual `sapstack hooks trigger period-end-guard`
2. `PERIOD_END_GUARD` hooks run checks:
   - OB52 posting period status
   - GR/IR clearing reconciliation
   - Open IDoc monitoring
   - Month-end checklist
3. Reports saved to `~/.sapstack/reports/`

### With Transport Management (STMS)
1. Transport request created (SE10)
2. User runs `sapstack hooks trigger transport-import --transport DEVK910001 --target P01`
3. `TRANSPORT_IMPORT` hooks analyze:
   - Object dependencies
   - Module impact (FI/MM/SD users affected)
   - Backup completion
   - Risk score
4. Generates go/no-go decision + rollback plan

---

## Maintenance

### Quarterly Updates
- Add new entries to `exceptions/*.md` (only messages or classes confirmed in SE91/T100 or a public source)
- Update hook scripts with improved error detection

### Hook Testing
```bash
# Dry-run all hooks
sapstack hooks test --all

# Test specific hook with sample file
sapstack hooks test --hook pii-scan --input sample-evidence.txt
```

---

## Related Documents

- **AGENTS.md** — sapstack diagnostic agent capabilities
- **CHANGELOG.md** — Version history (v1.0+)
- **CLAUDE.md** — Project rules (Korean preferred, K-SOX compliance)
- **`.sapstack/hooks.json`** — Active hook configuration (copy from `sample-hooks.json`)

---

**Last Updated**: 2026-04-13  
**Total Files**: 12 (6 exceptions + 6 hooks)  
**Total Content**: ~1,500 lines of documentation + practical bash/Node.js scripts  
**Maintenance**: Quarterly (SAP Note sync)
