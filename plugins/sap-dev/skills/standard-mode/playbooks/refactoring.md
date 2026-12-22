# Refactoring

The structure changes. What it does stays the same, including what looks odd. A new function goes to [enhancement](enhancement.md) or [new-development](new-development.md), a wrong result to [incident-fix](incident-fix.md).

Principles: [Pin the behavior before you move the code, Retire before you adapt, Ask who else calls it](../references/principles.md).

## Steps

1. Say why now: a change that is blocked, a bug that returns, a test that cannot be written. "It is ugly" is not enough for a transport that needs testing.
2. Check that it is used: where-used, job list, and SCMON or SUSG data. Unused code is a retirement, not a refactoring.
3. List what the outside can see: parameters, messages, database writes, commit points, files, spool, exported memory, sort order of the output.
4. Find outside callers: RFC, jobs with variants, dynamic calls, `SUBMIT`, other systems. A name used in configuration does not show in where-used. Search it as text.
5. Pin the behavior with `abap-test-first`. For untestable legacy code, record input and output for real cases and compare them after each step.
6. Name the target in a few lines: which parts exist, what each one decides, where the database is touched.
7. Subtract first: dead branches, unused parameters and selections, copied blocks, commented code. This alone may meet the goal.
8. Move in small steps, tests green after each.
   - Extract the rule into a class. The old form or function module calls it.
   - Move SELECTs out of the rule.
   - Replace globals with parameters, one at a time.
   - Rename last.
9. Keep the signature of anything called from outside. If it must change, add the new one, move every caller, delete the old one.
10. Do not mix in formatting of untouched code. The reviewer must see the move.
11. A bug found on the way: write it down, leave it, tell the user. Fix it in its own request.
12. Compare runtime before and after for anything that runs on volume.
13. Run `abap-interrogate` with one question: which input gives a different result now? Then [transport-release](transport-release.md).

ECC and older S/4HANA releases: use only the syntax and test tools that the ABAP platform release has. ABAP Cloud: a refactoring may not introduce an unreleased object.

## No system access

- Deliver the change in repo source with its tests, and say the tests have not run. Hand over the exact test class and the input and output cases to compare.

## Exit criteria

- The pin is green before and after, on the same cases.
- The code is smaller or a named part can now be tested. If neither is true, revert it.

## Reply must contain

- What moved and why it was worth it.
- What pinned the behavior, and where the pin is weak.
- Oddities kept on purpose, bugs found and left, callers checked.
