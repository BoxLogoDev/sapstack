# Principles for SAP development

Each one names when it applies, what it changes, and an example. General advisor rules (verified facts, no hardcoding, ECC versus S/4HANA, the operator decides) are in [ETHOS](https://github.com/BoxLogoDev/sapstack/blob/main/ETHOS.md) and are not repeated here.

## 1. Start from one real document

- **When**: a symptom is described in general terms ("billing is wrong").
- **Changes**: you do not form hypotheses until you have one failing key and one working key that should behave alike.
- **Example**: two sales orders of the same type, one without a price. Comparing their pricing analysis finds the missing condition record. Reading the pricing user exit first would have cost a day.

## 2. Name the system and the client

- **When**: you use any log, table content, configuration, or test result as evidence.
- **Changes**: a fact from one client is not evidence for another. You write the system and client next to it, or you treat it as unknown.
- **Example**: "the setting is there" was true in the DEV customizing client. The unit test client next to it never received it, so the test failed for a reason unrelated to the code.

## 3. Find the first wrong value

- **When**: you debug a wrong result or a dump.
- **Changes**: you fix where the value became wrong, not where the program noticed. An initial check at the crash site ships only if initial is a legal state there.
- **Example**: a dump on an unassigned field symbol. The READ failed because an inbound conversion dropped leading zeros. The fix belongs in the conversion.

## 4. Take the nearest legitimate route

- **When**: someone asks to change standard behavior, or you are about to say it cannot be done.
- **Changes**: you go from the outside in: use it as is, configure, key-user extension, released API or extension point, classic BAdI, custom code. You stop at the first that works and state its cost.
- **Example**: "add a check before posting". A validation in configuration covers it, so there is no BAdI and no modification to defend at the next upgrade.

## 5. Ask who else calls it

- **When**: you touch a shared object: include, function module, class, data element, CDS view, customizing table.
- **Changes**: the where-used list sets the size of the change and the test scope. A dynamic call or an external RFC caller does not appear there, so you search for the name as text and check the callers outside the system.
- **Example**: a new mandatory import parameter on a Z function module compiles everywhere inside SAP. The warehouse system that calls it over RFC fails that night.

## 6. The transport is the change

- **When**: you call something finished, or you plan a delivery.
- **Changes**: what counts is the object list and the import order, not the source on your screen. Anything not in a request is either a documented manual step or missing.
- **Example**: the program was released, the new data element sat in a colleague's request. The import ended with a syntax error in the next system.

## 7. There is no undo, only the next transport

- **When**: you plan any import, table change, or mass update.
- **Changes**: before release you write down the way back: which earlier version goes into a new request, and which data that would not restore. If data cannot be restored, you need a switch, a backup step, or a smaller first step.
- **Example**: shortening a field in a filled Z table. The old definition can be transported again. The truncated content cannot.

## 8. One unit of work has one owner

- **When**: you write into a BAdI, a user exit, a BAPI wrapper, an update module, or a RAP behavior.
- **Changes**: only the outermost caller commits or rolls back. Called code returns messages and leaves the decision to its caller.
- **Example**: a `COMMIT WORK` in an exit that runs during the update task ends in the dump `COMMIT_IN_POSTING`. In an exit that runs earlier it is worse: half the document is saved without an error.

## 9. Assume it will run twice

- **When**: you build or repair a job, an interface, or a reprocessing step.
- **Changes**: you look for a key that proves the work was already done, and check it before posting. Without such a key, a human confirms each repeat.
- **Example**: an IDoc in status 51 whose sales order exists anyway. Processing it again creates the second order.

## 10. Volume is part of the requirement

- **When**: you write a SELECT, a loop, or a job, or you accept a test result.
- **Changes**: you ask for the row count in production and choose the access path for that number. A fast run in DEV says nothing about it.
- **Example**: `FOR ALL ENTRIES` with an empty driver table ignores the whole WHERE condition and reads everything. In DEV that is 200 rows.

## 11. Pin the behavior before you move the code

- **When**: refactoring, conversion adaptation, or any change to code nobody fully understands.
- **Changes**: the first commit is a test or a recorded output of what it does today, including the odd parts. If you find a bug, you report it and fix it separately.
- **Example**: a price routine rounds twice. Finance has reconciled against that for years. The refactoring keeps it, and the reply asks the owner whether it is wanted.

## 12. Retire before you adapt

- **When**: conversion findings, refactoring, or a request to extend an old Z program.
- **Changes**: you look for usage first and remove what is unused or what standard now covers. You repair only the rest.
- **Example**: a Z report has 40 readiness findings. Usage data covering a year-end shows no run. The work is one deletion the owner approves, not 40 fixes.
