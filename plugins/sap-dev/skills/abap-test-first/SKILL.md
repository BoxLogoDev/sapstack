---
name: abap-test-first
description: "Writes the failing ABAP Unit test before the ABAP change. Covers dependency injection, test seams, CL_ABAP_TESTDOUBLE, ABAP SQL and CDS test doubles by release, and what to do when legacy code cannot be tested. Use for an ABAP bug with a reproducible wrong result, for new logic in a class, or before refactoring. Triggers: ABAP Unit, unit test, TDD, test double, test seam, regression test, 단위 테스트, 유닛 테스트, 테스트 먼저, 테스트 더블, 레거시 테스트."
allowed-tools: Read, Grep, Glob
---

# ABAP test first

Make the wrong behaviour fail in a test before you change production code. Reply in the user's language.

A test written after the fix proves only that the test agrees with the fix. A test that failed first proves that it can see the bug.

## 1. Fix the facts

Get these before writing code. Take them from the repo or from a DEV tool if you can. Ask only for what is missing.

- The ABAP release (`SAP_BASIS`). It decides which doubles exist.
- The rule in one sentence, with one input and its expected output. Take the expected output from the business owner or the specification. Do not take it from the current code.
- The caller. Test through the method that callers use.

## 2. Find what blocks the test

Read the code path and list each statement that leaves the program: database access, `CALL FUNCTION`, `AUTHORITY-CHECK`, `sy-datum` or `sy-uname`, number ranges, `COMMIT WORK`, screens, files, RFC. Each one needs a way out.

| Blocker | First choice | Fallback |
|---|---|---|
| Own class or function call | Interface plus constructor injection | Test seam (7.50+) |
| Database read, logic after it matters | Move the read behind an interface | Test seam (7.50+) |
| Database read, the `SELECT` itself matters | ABAP SQL test double (7.52+) | Test on DEV with known data, marked as not isolated |
| Logic inside a CDS view | CDS test double (7.52+) | Same |
| Current date, user, language | Pass it in as a parameter | Test seam (7.50+) |
| `COMMIT WORK` | Move it up to the caller | Do not test through it |

Release floor for each tool:

| Tool | From | Confirm on the system |
|---|---|---|
| Interface plus local double | any release with ABAP Unit | none needed |
| `CL_ABAP_TESTDOUBLE` | 7.40 SP09 | class exists in SE24 |
| `TEST-SEAM` / `TEST-INJECTION` | 7.50 | syntax check passes |
| `CL_CDS_TEST_ENVIRONMENT` | 7.52 | class exists in SE24 |
| `CL_OSQL_TEST_ENVIRONMENT` | 7.52, some sources say 7.51 | class exists in SE24 |

If the class is missing, use the row above it. Do not write code against a class you have not confirmed.

Code for each technique: [references/examples.md](references/examples.md). Read the section you need, not the whole file.

## 3. Write the test, then see it fail

1. One test method per rule. Name it after the rule, such as `at_limit_is_not_blocked`.
2. Set `RISK LEVEL` and `DURATION`. Use `HARMLESS` only when the test changes no system settings, customizing or persistent data. The default is `CRITICAL`.
3. Write the smallest data set that shows the bug, plus one neighbour case that a lazy fix would break.
4. Run it. In ADT: right-click the class, **Run As > ABAP Unit Test**. In SE24 or SE80: **Unit Test** in the class menu.
5. Read the failure. It must be the wrong value from the bug report. A dump, a syntax error or missing data is not the red you want.

If the test passes before the fix, stop. Either the test misses the bug or the bug is elsewhere.

## 4. Fix, rerun, report

Write only what turns the test green. Run the whole test class again, then the tests of the callers. Do not edit an assertion to fit the code. If the expected value was wrong, say who corrected it.

## When the code cannot be tested yet

This is normal for reports, includes, module pools and user exits. Work down this list and stop at the first step that fits the task.

1. **Extract, then test.** Move the decision into a method of a new class that takes values and returns a value. The old code calls it. Leave the rest alone.
2. **Seam, then test (7.50+).** Wrap only the blocking statement. A seam around half the logic tests nothing. Injections need a test include, so class pools and function groups are the practical places. A plain report needs step 1.
3. **Pin the current behaviour.** Before a refactoring, save the output of the old code for a fixed selection on DEV. Compare it after the change. This finds differences. It does not say which side is right.
4. **Hand over a manual check.** Write the exact steps, input and expected result for the operator. Mark the change as not covered by an automated test.

Do not build a large mock framework for a two-line fix. Do not add a test that only checks its own double.

## Without a system

You can write and syntax-check code offline, for example with `abaplint` set to the target release. You cannot see red or green. Report "written, not run" and give the operator the class name, the menu path from step 3 and the failure to expect before the fix.

## Report

```
Rule:        <one sentence, and who confirmed the expected value>
Test:        <class>=><method>
Red:         <failure text before the fix>  | not run: <reason>
Green:       <run result after the fix>     | not run: <reason>
Not covered: <paths, releases, authorizations, volumes>
Operator:    <exact check still to do>
```
