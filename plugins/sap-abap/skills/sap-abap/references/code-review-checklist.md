# ABAP Code Review Checklist

Report a finding only with a failure scenario: input or state, what happens, who is affected.

## 1. Performance

| Check | Explanation |
|-------|-------------|
| ☐ No `SELECT *` on wide tables | Name the needed fields. HANA is column based, so every extra column costs. |
| ☐ `WHERE` is selective and matches a key or index | A scan of BKPF, VBAP or EKPO works in DEV and times out in PRD. |
| ☐ No `SELECT` inside `LOOP AT` | One round trip per row. Use a join, or collect keys and use `FOR ALL ENTRIES`. |
| ☐ `FOR ALL ENTRIES` has an empty check | An empty driver table ignores the whole `WHERE` condition and reads every row. |
| ☐ `FOR ALL ENTRIES` selects the full key | It removes duplicate rows. Two equal amounts become one. |
| ☐ `PACKAGE SIZE` for mass reads | Prevents TSV_TNEW_PAGE_ALLOC_FAILED. Do not commit inside `SELECT ... ENDSELECT`: a database commit closes the cursor. |
| ☐ Order is explicit where it matters | Without `ORDER BY` or `SORT` the order is undefined. `BINARY SEARCH`, `DELETE ADJACENT DUPLICATES` and "first row" logic then fail at random. |
| ☐ Nested loops use a sorted or hashed table | A loop inside a loop over standard tables grows with n × m. |

## 2. Error Handling

| Check | Explanation |
|-------|-------------|
| ☐ BAPI `RETURN` checked for `E`, `A` and `X` | BAPIs report errors there and raise no exception. |
| ☐ Error path calls `BAPI_TRANSACTION_ROLLBACK` | Without it the next commit in the session may write half of the failed call. |
| ☐ No commit or rollback inside an exit, BAdI, update task or RAP handler | It breaks the LUW of the SAP caller. |
| ☐ `COMMIT WORK` in loops is deliberate | One commit per document needs a restart concept. One commit per package: collect the keys first and select each package anew. `COMMIT WORK` closes every cursor, also one opened `WITH HOLD`. |
| ☐ `CATCH` names a specific class and reacts | An empty `CATCH cx_root` hides the defect. |
| ☐ `sy-subrc` read directly after the statement | Any statement in between can overwrite it. |
| ☐ Initial reference understood | `IS BOUND` without an ELSE branch turns a dump into silent data loss. |
| ☐ Message type fits the context | Type `E` in a loop stops at the first message. In background it cancels the job. |

## 3. Security

| Check | Explanation |
|-------|-------------|
| ☐ `AUTHORITY-CHECK` and `sy-subrc` evaluated | The statement alone blocks nothing. |
| ☐ CDS entity has an access control | `#CHECK` without a DCL role does not restrict. |
| ☐ `CALL TRANSACTION` states `WITH AUTHORITY-CHECK` | Otherwise the check depends on settings (SE97) and the called transaction. |
| ☐ No passwords, API keys or tokens in code or Z tables | Use an SM59 destination, a communication arrangement or the secure store. |
| ☐ Dynamic SQL and names validated | Use `CL_ABAP_DYN_PRG` or an allow list. Host variables for all values. |
| ☐ File paths validated | Use logical file names (FILE) and `FILE_VALIDATE_NAME`. |
| ☐ No personal data in logs, traces or messages | It stays in SLG1 and ST22. |

## 4. Clean Core / S/4HANA Compatibility

| Check | Explanation |
|-------|-------------|
| ☐ No write access to SAP tables | In S/4HANA some are views now. In others, such as MSEG, a write runs and has no effect. |
| ☐ `SELECT` from BSEG | ECC on a classic database: cluster table, so no join and weak non-key selection. S/4HANA: still filled, holds the operational view. Released successor `I_OperationalAcctgDocItem`. |
| ☐ `SELECT` from MKPF / MSEG | Data is in MATDOC. Released successors `I_MaterialDocumentHeader_2`, `I_MaterialDocumentItem_2`. |
| ☐ `SELECT` from BSID / BSAD / BSIK / BSAK | Compatibility views. SAP names no direct released successor. |
| ☐ Material number length | Fields with 18 characters cut off 40-character numbers. |
| ☐ No modification, no implicit enhancement | Level D. |
| ☐ Only released APIs in ABAP Cloud packages | ADT → Properties → API State. |
| ☐ ATC run before release | Fix priority 1 and 2. An exemption needs a reason and a second person. |

## 5. Technical Quality

| Check | Explanation |
|-------|-------------|
| ☐ No hardcoded organizational values | No literal company codes, plants, G/L accounts or cost centers. |
| ☐ Syntax fits the oldest target release | Code written in 758 does not activate in 740. |
| ☐ Amounts and quantities use DDIC types with currency or unit | JPY and KRW have no decimals. Conversion by hand shifts the value by 100. |
| ☐ Dates and times consider the time zone | `sy-datum` is server time, `sy-datlo` user time. |
| ☐ No obsolete statements in new code | No header lines, no `TABLES` parameters outside RFC, no `MOVE` or `COMPUTE`. |
| ☐ Names say what the variable holds | Follow the project convention. |

## 6. Transport and Documentation

| Check | Explanation |
|-------|-------------|
| ☐ All dependent objects are in the request or already in the target | A missing domain or structure ends the import with return code 8. |
| ☐ Workbench and customizing order defined | Code that reads new customizing needs it at the same time. |
| ☐ Not in `$TMP` | Local objects do not move. |
| ☐ ABAP Unit test included | It fails without the change and passes with it. |
| ☐ Requirement referenced | Ticket or specification ID in the request text. |
| ☐ Fallback described | An import cannot be taken back. The fallback is a second request with the old version. |

## 7. Specific Object Checks

### Function modules
- ☐ RFC-enabled modules check authorization inside. Any RFC user can call them directly.
- ☐ Errors come back through `EXCEPTIONS`, class-based exceptions or `RETURN`, not through `MESSAGE` on a screen.

### Classes
- ☐ Database, time and user access sit behind an interface that a test can replace.
- ☐ No static state that survives between two calls in one session.

### CDS views
- ☐ Cardinality of every association and join is true. A wrong `[0..1]` gives wrong totals.
- ☐ Client handling and language fields are correct for text joins.

### RAP behavior definitions
- ☐ `strict ( 2 )` where the release supports it.
- ☐ `etag master` present; `total etag` on another field for draft.
- ☐ `authorization master` covers `global` for create and `instance` for update, delete and actions.
- ☐ Every handler fills `failed` and `reported` for each rejected key.
- ☐ No `COMMIT WORK`, `ROLLBACK WORK` or direct write to other objects in a handler.
