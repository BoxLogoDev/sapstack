# Attack lenses for ABAP

Each line is a question that can produce a scenario. If the answer is "cannot happen here", clear it and go on.

## Unit of work

- Does the code run inside an exit, BAdI, update function module or BAPI wrapper and still call `COMMIT WORK` or `ROLLBACK WORK`? The caller's half-finished document is then saved or lost. In an update function module, `COMMIT WORK` ends in the runtime error `COMMIT_IN_POSTING`.
- Is there a `COMMIT WORK` inside a `SELECT ... ENDSELECT` or between `FETCH` calls? The commit closes database cursors, and the next read ends in an exception.
- Does the program read its own result right after `COMMIT WORK` without `AND WAIT`? The update may not have run yet.
- After a BAPI call: does the code read the `RETURN` table for types `E` and `A` before the commit?
- A loop commits every n records. What does a restart do with the records already posted?

## Selection

- `FOR ALL ENTRIES` with an empty driver table. The whole `WHERE` condition is ignored, and all rows of the client are read.
- `FOR ALL ENTRIES` removes duplicate rows from the result. Is a key field missing from the field list, so that equal amounts disappear?
- No `ORDER BY`, but the code takes "the first" or "the latest" row, or uses `READ TABLE ... BINARY SEARCH` or `DELETE ADJACENT DUPLICATES`. The order is undefined without `ORDER BY`.
- `SELECT SINGLE` with an incomplete key. Which of several rows comes back?
- `CLIENT SPECIFIED` or native SQL. Does it cross clients?
- Validity dates, deletion flags, status fields. Which rows should not be there?

## Return values and errors

- `sy-subrc` checked after another statement has already changed it.
- `READ TABLE ... ASSIGNING` or `REFERENCE INTO` without a check, then use of an old or unassigned field symbol.
- A `CATCH` block that does nothing. Who learns that the record was skipped?
- `MESSAGE` of type `E` or `A` in a method that also runs in batch or RFC.
- Work areas that keep the value of the previous loop pass.

## Values

- Currencies without two decimals, such as KRW and JPY. Is the amount converted when it leaves or enters SAP?
- Sign of credit and debit, reversal documents, quantities in another unit.
- Leading zeros: internal and external format of customer, material and order numbers.
- Material number length. S/4HANA widened the field from 18 to 40 characters. The long form is off until it is activated, and many BAPIs carry it in an extra field. Do fixed 18-character fields, files or offsets cut it?
- Rounding per item against rounding of the total.
- `sy-datum` against the user's date, posting date and period. What happens on the last night of the month?
- Text in another logon language, or missing in it.

## Concurrency

- Read, compute, write without a lock object. Two users get the same number or overwrite each other.
- Lock released before the update task has written.
- A buffered table that is read right after another server changed it.
- Static attributes and function group globals that survive between two calls.

## Access

- A new way to the data (RFC, OData, report) without the `AUTHORITY-CHECK` that the dialog has.
- User input in a dynamic `WHERE`, table name, `SUBMIT` or file path.
- Personal data in a log, spool or trace.
- A direct write to an SAP table. It passes no checks, writes no change documents and is clean core level D.

## Volume

- `SELECT`, BAPI call or `READ` on a standard table without key inside a loop. Multiply by the production row count.
- `SELECT *` on wide tables in S/4HANA.
- Internal tables that grow without a limit. What happens at year-end volume?
- Dialog run time limit against batch.

## Release

- Syntax or a class newer than the target release.
- S/4HANA: writes to replaced tables (on MKPF and MSEG they run without an error and have no effect), reads of BSEG that miss ledger-specific data in ACDOCA, customer or vendor maintenance outside the business partner.
- An SAP object without a release state, used where a released one exists (`fit-to-standard`).

## Tests

- Would the test fail if the rule were wrong? Change the operator in your head and see.
- Does the test only check its own double?
- Is the expected value copied from the output of the code?

## Sources

- [FOR ALL ENTRIES](https://help.sap.com/doc/abapdocu_752_index_htm/7.52/en-US/abenwhere_logexp_itab.htm), [ORDER BY](https://help.sap.com/doc/abapdocu_752_index_htm/7.52/en-US/abaporderby_clause.htm), [COMMIT WORK](https://help.sap.com/doc/abapdocu_752_index_htm/7.52/en-US/abapcommit.htm): ABAP keyword documentation 7.52
- The other lines are questions from practice. Prove each one on the code in front of you.
