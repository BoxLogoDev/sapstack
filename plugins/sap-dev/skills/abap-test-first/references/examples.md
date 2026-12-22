# ABAP Unit examples

One bug, four ways to make it testable. The bug: a customer whose open amount equals the limit is blocked. The rule says block only above the limit.

All blocks pass `@abaplint/core` parser and syntax checks for the release named in the heading. They were not activated on a SAP system. `Z*` names are placeholders.

## 1. Interface plus constructor injection (7.02 syntax, runs on every later release)

Use this first. It needs no framework, so it works on ECC and on S/4HANA.

**`zif_open_amount.intf.abap`** (v702)

```abap
INTERFACE zif_open_amount PUBLIC.
  TYPES ty_amount TYPE p LENGTH 13 DECIMALS 2.
  TYPES ty_customer TYPE c LENGTH 10.
  METHODS read
    IMPORTING iv_customer      TYPE ty_customer
    RETURNING VALUE(rv_amount) TYPE ty_amount.
ENDINTERFACE.
```

**`zcl_credit_check.clas.abap`** (v702)

```abap
CLASS zcl_credit_check DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING io_open_amount TYPE REF TO zif_open_amount.
    METHODS is_blocked
      IMPORTING iv_customer       TYPE zif_open_amount=>ty_customer
                iv_limit          TYPE zif_open_amount=>ty_amount
      RETURNING VALUE(rv_blocked) TYPE abap_bool.
  PRIVATE SECTION.
    DATA mo_open_amount TYPE REF TO zif_open_amount.
ENDCLASS.

CLASS zcl_credit_check IMPLEMENTATION.
  METHOD constructor.
    mo_open_amount = io_open_amount.
  ENDMETHOD.

  METHOD is_blocked.
    DATA lv_open TYPE zif_open_amount=>ty_amount.
    lv_open = mo_open_amount->read( iv_customer ).
    IF lv_open >= iv_limit.
      rv_blocked = abap_true.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

**`zcl_credit_check.clas.testclasses.abap`** (v702)

```abap
CLASS ltd_open_amount DEFINITION FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zif_open_amount.
    DATA mv_amount TYPE zif_open_amount=>ty_amount.
ENDCLASS.

CLASS ltd_open_amount IMPLEMENTATION.
  METHOD zif_open_amount~read.
    rv_amount = mv_amount.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_credit_check DEFINITION FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    CONSTANTS gc_limit TYPE zif_open_amount=>ty_amount VALUE '100.00'.
    DATA mo_double TYPE REF TO ltd_open_amount.
    DATA mo_cut TYPE REF TO zcl_credit_check.
    METHODS setup.
    METHODS at_limit_is_not_blocked FOR TESTING.
    METHODS above_limit_is_blocked FOR TESTING.
ENDCLASS.

CLASS ltc_credit_check IMPLEMENTATION.
  METHOD setup.
    CREATE OBJECT mo_double.
    CREATE OBJECT mo_cut
      EXPORTING
        io_open_amount = mo_double.
  ENDMETHOD.

  METHOD at_limit_is_not_blocked.
    DATA lv_blocked TYPE abap_bool.
    mo_double->mv_amount = gc_limit.
    lv_blocked = mo_cut->is_blocked( iv_customer = 'C1' iv_limit = gc_limit ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_blocked
      exp = abap_false
      msg = 'Open amount equal to the limit must not block' ).
  ENDMETHOD.

  METHOD above_limit_is_blocked.
    DATA lv_blocked TYPE abap_bool.
    mo_double->mv_amount = gc_limit + '0.01'.
    lv_blocked = mo_cut->is_blocked( iv_customer = 'C1' iv_limit = gc_limit ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_blocked
      exp = abap_true
      msg = 'Open amount above the limit must block' ).
  ENDMETHOD.
ENDCLASS.
```

Expected red run: `at_limit_is_not_blocked` fails with expected blank, actual `X`. The fix is `>=` to `>`. The second test guards against an over-fix.

## 2. Generated double (`CL_ABAP_TESTDOUBLE`, 7.40 SP09 and later)

Use this when the interface is wide and a hand-written double would be mostly empty methods. It cannot double local interfaces, `FINAL` classes or `CREATE PRIVATE` classes.

**`zcl_credit_check_tdf.clas.testclasses.abap`** (v740sp08)

```abap
CLASS ltc_credit_check_tdf DEFINITION FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS at_limit_is_not_blocked FOR TESTING.
ENDCLASS.

CLASS ltc_credit_check_tdf IMPLEMENTATION.
  METHOD at_limit_is_not_blocked.
    DATA lo_double TYPE REF TO zif_open_amount.
    DATA lv_limit TYPE zif_open_amount=>ty_amount VALUE '100.00'.

    lo_double ?= cl_abap_testdouble=>create( 'ZIF_OPEN_AMOUNT' ).
    cl_abap_testdouble=>configure_call( lo_double )->returning( lv_limit ).
    lo_double->read( 'C1' ).

    DATA(lo_cut) = NEW zcl_credit_check( lo_double ).
    cl_abap_unit_assert=>assert_false(
      act = lo_cut->is_blocked( iv_customer = 'C1' iv_limit = lv_limit )
      msg = 'Open amount equal to the limit must not block' ).
  ENDMETHOD.
ENDCLASS.
```

The bare `lo_double->read( 'C1' )` after `configure_call` records which call gets the answer. It is not a real call.

## 3. Test seam (7.50 and later): legacy code you may not restructure yet

A seam wraps the smallest blocking statement. Production behaviour stays the same because seams are ignored outside tests. Injections work only from test classes in the test include of the same program. If a seam gets two injections, the last one wins.

**`zcl_legacy_block.clas.abap`** (v750)

```abap
CLASS zcl_legacy_block DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS is_blocked
      IMPORTING iv_customer       TYPE zopen_item-customer
                iv_limit          TYPE zopen_item-amount
      RETURNING VALUE(rv_blocked) TYPE abap_bool.
ENDCLASS.

CLASS zcl_legacy_block IMPLEMENTATION.
  METHOD is_blocked.
    DATA lv_open TYPE zopen_item-amount.

    TEST-SEAM read_open_amount.
      SELECT SUM( amount ) FROM zopen_item
        WHERE customer = @iv_customer
        INTO @lv_open.
    END-TEST-SEAM.

    IF lv_open > iv_limit.
      rv_blocked = abap_true.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

**`zcl_legacy_block.clas.testclasses.abap`** (v750)

```abap
CLASS ltc_legacy_block DEFINITION FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    METHODS at_limit_is_not_blocked FOR TESTING.
ENDCLASS.

CLASS ltc_legacy_block IMPLEMENTATION.
  METHOD at_limit_is_not_blocked.
    DATA lv_limit TYPE zopen_item-amount VALUE '100.00'.

    TEST-INJECTION read_open_amount.
      lv_open = '100.00'.
    END-TEST-INJECTION.

    DATA(lo_cut) = NEW zcl_legacy_block( ).
    cl_abap_unit_assert=>assert_false(
      act = lo_cut->is_blocked( iv_customer = 'C1' iv_limit = lv_limit )
      msg = 'Open amount equal to the limit must not block' ).
  ENDMETHOD.
ENDCLASS.
```

The seam hides the `SELECT` from the test. A wrong `WHERE` clause stays green. Use example 4 to test the SQL itself.

## 4. ABAP SQL doubles (7.52 and later): test the statement itself

The framework redirects reads and writes on the listed tables or views to doubles. The real tables are not touched.

**`zcl_open_amount_db.clas.abap`** (v752)

```abap
CLASS zcl_open_amount_db DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_open_amount.
ENDCLASS.

CLASS zcl_open_amount_db IMPLEMENTATION.
  METHOD zif_open_amount~read.
    SELECT SUM( amount ) FROM zopen_item
      WHERE customer = @iv_customer
        AND cleared = @abap_false
      INTO @rv_amount.
  ENDMETHOD.
ENDCLASS.
```

**`zcl_open_amount_db.clas.testclasses.abap`** (v752)

```abap
CLASS ltc_open_amount_db DEFINITION FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT FINAL.
  PRIVATE SECTION.
    CLASS-DATA go_sql TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS cleared_items_are_excluded FOR TESTING.
ENDCLASS.

CLASS ltc_open_amount_db IMPLEMENTATION.
  METHOD class_setup.
    go_sql = cl_osql_test_environment=>create(
      i_dependency_list = VALUE #( ( 'ZOPEN_ITEM' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_sql->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_sql->clear_doubles( ).
  ENDMETHOD.

  METHOD cleared_items_are_excluded.
    DATA lt_items TYPE STANDARD TABLE OF zopen_item WITH EMPTY KEY.
    DATA lv_expected TYPE zif_open_amount=>ty_amount VALUE '60.00'.
    DATA lo_cut TYPE REF TO zif_open_amount.

    lt_items = VALUE #(
      ( customer = 'C1' item = '0001' amount = '60.00' cleared = abap_false )
      ( customer = 'C1' item = '0002' amount = '40.00' cleared = abap_true )
      ( customer = 'C2' item = '0001' amount = '99.00' cleared = abap_false ) ).
    go_sql->insert_test_data( lt_items ).

    lo_cut = NEW zcl_open_amount_db( ).
    cl_abap_unit_assert=>assert_equals(
      act = lo_cut->read( 'C1' )
      exp = lv_expected
      msg = 'Only open items of the requested customer count' ).
  ENDMETHOD.
ENDCLASS.
```

`ZOPEN_ITEM` is an example table: `MANDT`, `CUSTOMER` (CHAR 10), `ITEM` (NUMC 4), `AMOUNT` (DEC 13,2), `CLEARED` (CHAR 1).

For the logic inside a CDS view, use `cl_cds_test_environment=>create( i_for_entity = '<VIEW>' )`. It doubles what the view reads from, so the view's own joins and calculations run against your rows. `insert_test_data`, `clear_doubles` and `destroy` work the same way.

## Sources

- Test seams: [ABAP keyword documentation 7.52](https://help.sap.com/doc/abapdocu_752_index_htm/7.52/en-US/abentest_seams.htm), [changes in 7.50](https://help.sap.com/doc/abapdocu_751_index_htm/7.51/en-US/abennews-750-abap_unit.htm)
- Doubles, injection, risk levels: [SAP-samples ABAP cheat sheet 14](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md)
- `CL_ABAP_TESTDOUBLE` from 7.40 SP09: [SAP Community introduction](https://community.sap.com/t5/application-development-and-automation-blog-posts/abap-test-double-framework-an-introduction/ba-p/13305196)
- ABAP SQL doubles from 7.52: [practitioner write-up](https://schaerpf.com/Hammer/Blog/post/osql-test-doubles/). Another community post says 7.51. No SAP release note was readable, so check on the system.
