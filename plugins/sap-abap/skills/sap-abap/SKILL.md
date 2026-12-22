---
name: sap-abap
description: >
  This skill handles all SAP ABAP development tasks: writing and debugging reports,
  function modules, classes, BAdIs, enhancement spots, user exits, ALV, SmartForms,
  Adobe Forms, CDS views, RAP (RESTful ABAP Programming Model), OData services,
  ABAP Unit testing, performance analysis, short dump resolution, and Clean Core
  migration planning. Use when user mentions ABAP, SE38, SE24, SE11, SE19, BAdI,
  enhancement, user exit, CDS, RAP, OData, short dump, ST22, SM21, performance,
  ALV, SmartForm, Adobe Form, function module, class, method, clean core,
  S/4HANA extension, ATC, ABAP Unit, 덤프, 성능 튜닝, 증강, 코드 리뷰.
allowed-tools: Read, Grep
---

## 1. Environment Detection

Ask before writing any code:

```
□ ABAP release? (System → Status → component SAP_BASIS)
□ ABAP language version of the package? (Standard ABAP / ABAP for Cloud Development)
□ Clean core target level? (A released APIs only / B classic APIs allowed / none)
□ Package / naming convention? (Z* / Y* prefix, package structure)
□ Transport landscape? (DEV → QAS → PRD, how many systems?)
□ S/4HANA deployment? (on-premise / RISE / Cloud PE — affects what's allowed)
```

| SAP_BASIS | Product | Syntax limit to remember |
|---|---|---|
| 702 – 731 | ECC EhP5 – EhP6 | No inline declarations, no `NEW`, no `@` host variables |
| 740 | ECC EhP7 | Inline declarations and constructor expressions; more from SP05 and SP08 |
| 750 | ECC EhP8 | Kernel and SP decide details; no RAP |
| 755 / 756 / 757 / 758 | S/4HANA 2020 / 2021 / 2022 / 2023 | CDS view entities from 755 |
| 816 | S/4HANA 2025 | ABAP Platform 2025 |

If the release is unknown, write 7.40-safe code and say so.

---

## 2. Enhancement Framework — Decision Table

Go down the list. Stop at the first row that covers the requirement.

| Order | Route | When | Clean core level |
|---|---|---|---|
| 1 | Configuration or key-user extensibility (custom fields, custom logic) | S/4HANA; the field or event is supported | A |
| 2 | On-stack ABAP Cloud (released BAdI, released API, RAP) | S/4HANA private / on-premise, and Cloud PE with developer extensibility | A |
| 3 | Side-by-side on SAP BTP | Own lifecycle, own UI or users, loose coupling | A |
| 4 | BAdI, customer exit (SMOD/CMOD), BAPI without a release contract | On-premise / RISE / ECC; no released alternative | B |
| 5 | Explicit enhancement point or section of SAP | On-premise / RISE / ECC; read its documentation first | Check with ATC |
| 6 | Implicit enhancement, modification, write access to SAP tables | Last resort; needs written approval and an exit plan | D |

- User exits and customer exits still work in S/4HANA on-premise and RISE. They are not ECC only.
- Cloud PE allows custom ABAP on the stack, but only in ABAP Cloud with released objects.
- `SE18` shows a BAdI definition, `SE19` creates the implementation. In ABAP Cloud use ADT.
- An extension gets the level of its weakest object.

---

## 3. Code Patterns with Full Examples

All names in the examples are placeholders. Replace them and check signatures in SE37 / SE24 / ADT.

### New BAdI

To enhance SAP code you implement the BAdI interface. You do not call the BAdI yourself:

```abap
CLASS zcl_my_badi_impl DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    INTERFACES zif_my_badi.
ENDCLASS.

CLASS zcl_my_badi_impl IMPLEMENTATION.
  METHOD zif_my_badi~adjust_value.
    IF iv_input IS INITIAL.
      RETURN.
    ENDIF.
    ev_output = iv_input.
  ENDMETHOD.
ENDCLASS.
```

`GET BADI` belongs in your own program when you offer a BAdI to others:

```abap
DATA lo_badi TYPE REF TO zbadi_my_exit.

GET BADI lo_badi.
CALL BADI lo_badi->adjust_value
  EXPORTING iv_input  = lv_value
  IMPORTING ev_output = lv_result.
```

- `GET BADI` without an active implementation raises `CX_BADI_NOT_IMPLEMENTED` when the BAdI is single use.
- No `COMMIT WORK`, no `ROLLBACK WORK` and no dialog inside an implementation. The caller owns the LUW.

### ALV — CL_SALV_TABLE for display

```abap
TYPES: BEGIN OF ty_result,
         matnr TYPE matnr,
         mtart TYPE mtart,
       END OF ty_result.
DATA lt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

TRY.
    cl_salv_table=>factory(
      IMPORTING r_salv_table = DATA(lo_alv)
      CHANGING  t_table      = lt_result ).
    lo_alv->get_functions( )->set_all( abap_true ).
    lo_alv->get_columns( )->set_optimize( abap_true ).
    lo_alv->get_sorts( )->add_sort( columnname = 'MATNR' ).
    lo_alv->display( ).
  CATCH cx_salv_error INTO DATA(lx_salv).
    MESSAGE lx_salv TYPE 'E'.
ENDTRY.
```

`CL_SALV_TABLE` is for display. For editing choose a RAP service with Fiori elements in new development, or `CL_GUI_ALV_GRID` in classic code. SAP classifies both ALV classes as classic API, so they are not usable in ABAP Cloud.

### BAPI with Complete Error Handling

```abap
DATA lt_return TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.

CALL FUNCTION 'Z_BAPI_NAME'
  EXPORTING
    iv_param1 = lv_value1
  IMPORTING
    ev_result = lv_result
  TABLES
    return    = lt_return.

IF line_exists( lt_return[ type = 'E' ] )
OR line_exists( lt_return[ type = 'A' ] )
OR line_exists( lt_return[ type = 'X' ] ).
  " Undo everything the BAPI registered in this LUW
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  " Hand over ALL messages, not only the first
  APPEND LINES OF lt_return TO lt_log.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait   = abap_true
    IMPORTING
      return = ls_commit_return.
  IF ls_commit_return-type CA 'AEX'.
    APPEND ls_commit_return TO lt_log.
  ENDIF.
ENDIF.
```

- `RETURN` is a structure in some BAPIs and a table in others. Check the signature.
- The rollback also discards earlier uncommitted work of the caller. Commit or separate it first.
- Do not commit or roll back when your code runs inside an SAP LUW (user exit, BAdI, update task) or in RAP.
- A BAPI call without an error does not prove the update. Read the document after the commit.

### CDS View Entity (SAP_BASIS 755 or later)

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'My Entity Description'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MyEntityName
  as select from ztable_name as t
  association [0..1] to ZI_OtherEntity as _Other
    on $projection.KeyField = _Other.KeyField
{
  key t.key_field as KeyField,
      t.comp_code as CompanyCode,
      @Semantics.amount.currencyCode: 'Currency'
      t.amount    as Amount,
      t.currency  as Currency,
      _Other
}
```

- `#CHECK` restricts nothing until an access control (DCL role) exists for the entity. Create both.
- Below 755 use `define view` with `@AbapCatalog.sqlViewName`.
- An amount needs its currency annotation, a quantity its unit annotation.

### RAP Behavior Definition (S/4HANA)

```abap
managed implementation in class zbp_i_myentity unique;
strict ( 2 );

define behavior for ZI_MyEntity alias MyEntity
persistent table zmy_table
lock master
authorization master ( global, instance )
etag master LocalLastChangedAt
{
  create;
  update;
  delete;

  field ( numbering : managed, readonly ) UUID;
  field ( readonly ) CreatedAt, CreatedBy, LocalLastChangedAt, LastChangedBy;
  field ( mandatory ) CompanyCode, DocumentType;

  validation validateCompany on save { create; field CompanyCode; }
  action release result [1] $self;

  mapping for zmy_table corresponding
  {
    UUID               = entity_uuid;
    CompanyCode        = bukrs;
    DocumentType       = blart;
    CreatedAt          = created_at;
    CreatedBy          = created_by;
    LocalLastChangedAt = local_last_changed_at;
    LastChangedBy      = last_changed_by;
  }
}
```

- `numbering : managed` needs a UUID key (RAW16). Without it the caller has to supply the key.
- `create` is covered only by global authorization, so `instance` alone leaves it unprotected.
- The administrative fields fill automatically only with their `@Semantics.user...` and `@Semantics.systemDateTime...` annotations in the CDS entity.
- With draft add `draft table`, `total etag` on a different field than `etag master`, and the draft actions.
- If `strict ( 2 )` is rejected, the release is too old. Use `strict` or leave it out, and say so.

### ABAP Unit Test (Mandatory for Clean Core)

```abap
CLASS ltc_my_class DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    TYPES ty_amount TYPE p LENGTH 13 DECIMALS 2.
    DATA mo_cut TYPE REF TO zcl_my_class.
    METHODS setup.
    METHODS calculates_ten_percent FOR TESTING.
    METHODS zero_base_gives_zero FOR TESTING.
ENDCLASS.

CLASS ltc_my_class IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD calculates_ten_percent.
    cl_abap_unit_assert=>assert_equals(
      act = mo_cut->calculate( iv_base = 100
                               iv_rate = '0.1' )
      exp = CONV ty_amount( 10 ) ).
  ENDMETHOD.

  METHOD zero_base_gives_zero.
    cl_abap_unit_assert=>assert_equals(
      act = mo_cut->calculate( iv_base = 0
                               iv_rate = '0.1' )
      exp = CONV ty_amount( 0 ) ).
  ENDMETHOD.
ENDCLASS.
```

- Give `exp` the same type as `act`. A text literal such as `'10.00'` tests the conversion, not the result.
- `CL_OSQL_TEST_ENVIRONMENT` replaces database tables and `CL_CDS_TEST_ENVIRONMENT` CDS sources. Check in SE24 that they exist in the release.
- `HARMLESS` is a promise that the test changes nothing persistent. The system does not verify it.

---

## 4. Performance Troubleshooting

### Short Dump Types (ST22)

Read the dump first: runtime error, exception class, program and line, call stack, variable values.

| Runtime error | Meaning | Direction of the fix |
|---|---|---|
| TIME_OUT ("Time limit exceeded") | Dialog step ran past the profile limit (`rdisp/max_wprun_time` or the `rdisp/scheduler` limits) | Find the cost with SAT and ST05. Fix the SQL or the nested loop, then move mass work to background or packages. Raising the limit hides the cause |
| TSV_TNEW_PAGE_ALLOC_FAILED | No more memory for an internal table | Fewer rows and columns, aggregate in SQL, `PACKAGE SIZE`, free tables |
| MEMORY_NO_MORE_PAGING | SAP paging area is full | ST02 paging usage; check what the program puts into ABAP memory and extracts |
| UNCAUGHT_EXCEPTION | Class-based exception not caught in the call chain | Handle the named class where a reaction is possible, or declare it |
| RAISE_EXCEPTION | Classic exception of a function module or method not listed under `EXCEPTIONS` | Add the exception and evaluate `sy-subrc` |
| COMPUTE_INT_ZERODIVIDE and relatives | Division by zero, `CX_SY_ZERODIVIDE` | Decide what a zero divisor means in the business case, then check it |
| OBJECTS_OBJREF_NOT_ASSIGNED(_NO) | Method call on an initial reference, `CX_SY_REF_IS_INITIAL` | Find out why the object was never created. `IS BOUND` alone may hide a missing record |
| CONVT_CODEPAGE | Character cannot be converted, `CX_SY_CONVERSION_CODEPAGE` | Set the real file encoding in `OPEN DATASET` |
| MESSAGE_TYPE_X | Program stopped on purpose with a type X message | Read message class, number and variables in the dump. Do not remove the message |

Not a fix: `CHECK sy-tabix MOD 100 = 0.` in the loop. It skips 99 of 100 rows and returns a wrong result.

### SQL Performance (SAT, ST05, SQLM)

**Bad patterns**:
```abap
" Full table scan and all columns
SELECT * FROM mara INTO TABLE @DATA(lt_mara).

" SELECT inside a loop: one round trip per order
LOOP AT lt_orders INTO DATA(ls_order).
  SELECT SINGLE * FROM mara INTO @DATA(ls_mat)
    WHERE matnr = @ls_order-matnr.
ENDLOOP.
```

**Good patterns** (material text is in `MAKT`, one row per language, not in `MARA`):
```abap
" One join, needed columns, selective condition
SELECT FROM mara
  LEFT OUTER JOIN makt ON  makt~matnr = mara~matnr
                       AND makt~spras = @sy-langu
  FIELDS mara~matnr, mara~mtart, mara~meins, makt~maktx
  WHERE mara~mtart IN @s_mtart
  INTO TABLE @DATA(lt_materials).

" FOR ALL ENTRIES: an empty driver table would read EVERY row
IF lt_orders IS NOT INITIAL.
  SELECT matnr, maktx
    FROM makt
    FOR ALL ENTRIES IN @lt_orders
    WHERE matnr = @lt_orders-matnr
      AND spras = @sy-langu
    INTO TABLE @DATA(lt_texts).
ENDIF.
```

- `FOR ALL ENTRIES` removes duplicate result rows. Select the full key when every row counts.
- Without `ORDER BY` the row order is undefined on every database. Sort before `READ TABLE ... BINARY SEARCH`.
- `FIELDS` needs 750 or later. On 740 write the column list after `SELECT`.
- Prove the gain: runtime and rows in SAT or ST05 before and after, with the same data.

---

## 5. S/4HANA Tables → Released CDS Views

Source: SAP Cloudification Repository (github.com/SAP/abap-atc-cr-cv-s4hc), files for S/4HANA 2022, 2023 and 2025.

| Table | Released successor | Note |
|---|---|---|
| ACDOCA | `I_JournalEntryItem`, `I_GLAccountLineItem`, `I_GLAccountLineItemRawData` | Choose the view for the reporting need |
| BKPF | `I_JournalEntry` | |
| BSEG | `I_OperationalAcctgDocItem` | Still filled in S/4HANA, with exceptions: since 1809 the depreciation run does not update it (SAP Note 2383115). For complete G/L data read ACDOCA or its views |
| BSID, BSAD, BSIK, BSAK | None named by SAP | Views now, not tables. `I_CustomerLineItem` and `I_SupplierLineItem` are not in the released list. Start from `I_OperationalAcctgDocItem` |
| MKPF | `I_MaterialDocumentHeader_2` | Data is in MATDOC |
| MSEG | `I_MaterialDocumentItem_2` | With `_2`. The view without suffix is not in the released list |
| MARA | `I_Product` (more views for sales, storage, procurement) | |
| MAKT | `I_ProductText`, `I_ProductDescription` are released | SAP names no direct successor |
| KNA1 / LFA1 | `I_Customer` / `I_Supplier` | Create and change through Business Partner |
| VBAK / VBAP | `I_SalesDocument` / `I_SalesDocumentItem` | |
| EKKO / EKPO | `I_PurchaseOrderAPI01` / `I_PurchaseOrderItemAPI01` | |
| KONV | `I_SlsPrcgConditionRecord` | Pricing data moved in S/4HANA, check the simplification item |

- Reading an old table in Standard ABAP often still works through a compatibility view. Writing does not. BSID, BSAD, BSIK, BSAK and the FI totals tables are views now. MKPF, MSEG and the stock quantity fields still accept a write, which has no effect and raises no error. Remove every `INSERT`, `UPDATE`, `MODIFY` and `DELETE` on both kinds. Do not wait for a dump.
- Before use, open the view in ADT and check Properties → API State for your release.

| Technique | Prefer | Reason |
|---|---|---|
| CALL TRANSACTION / batch input | Released API, BAPI, RAP | Depends on screens; not available in ABAP Cloud |
| CL_EXITHANDLER (classic BAdI call) | `GET BADI` for own BAdIs | Classic API, works but is not extended |
| Conversion of MATNR with fixed length 18 | Data element or `CONV` with the DDIC type | Material number can have 40 characters |

---

## 6. Universal Code Review Checklist

```
Performance:
□ No SELECT * — only specific fields needed
□ WHERE clause is selective and matches a key or index
□ No SELECT inside LOOP — use a JOIN, or FOR ALL ENTRIES with an empty check
□ PACKAGE SIZE used for mass data reads

Error Handling:
□ All BAPI calls check RETURN for A/E/X and roll back on error
□ sy-subrc or exception handled after every call that can fail
□ No empty CATCH block
□ No COMMIT WORK in loops, exits, BAdIs or RAP handlers

Security:
□ AUTHORITY-CHECK with sy-subrc evaluated before sensitive data access
□ No hardcoded passwords, API keys, or credentials
□ Dynamic SQL and program names validated (CL_ABAP_DYN_PRG or an allow list)

Clean Core / S/4HANA Compatibility:
□ No write access to SAP tables
□ Released successor used where section 5 names one
□ No CALL TRANSACTION in background-capable programs
□ No modification and no implicit enhancement without approval

Technical:
□ No hardcoded org values (company code, plant, G/L accounts)
□ Syntax fits the release of every target system
□ Transport request assigned and documented

Quality:
□ ABAP Unit test fails without the change and passes with it
□ ATC (ABAP Test Cockpit) check clean — no Priority 1 or 2 findings
□ Comments explain why, in the project language
```

Full checklist: `references/code-review-checklist.md`

---

## 7. References

- `references/clean-core-patterns.md` — clean core levels, extension routes, CDS annotations and access control
- `references/code-review-checklist.md` — full ABAP code review checklist with explanations
- `references/abaplint/README.md` — starter abaplint configs for ECC 7.40, S/4HANA 2023 and ABAP Cloud
