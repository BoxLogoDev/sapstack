# Code review

Decide whether an ABAP change may go forward. Read-only. The reviewer reports, the author changes.

Principles: [Ask who else calls it, One unit of work has one owner, Volume is part of the requirement, The transport is the change](../references/principles.md).

## Steps

1. Get the goal in one sentence, from the request and not from the code. If nobody can state it, that is the first finding.
2. Get the whole change: the object list of the request, and a diff against the version in the target system. A diff against the last DEV version hides changes that never moved.
3. Check the frame: release, deployment, clean core level, ATC variant, what the site blocks.
4. Read the result of the tools before reading code: syntax, ATC, unit tests. Do not repeat by hand what they report. Ask for them if missing.
5. Ask whether the change should exist. If a setting or a standard function does it, say so with `fit-to-standard` and stop.
6. Read the main path first, then the edges. Look for what tools miss.
   - Wrong for some org unit, currency, unit, sign, language, or date.
   - Empty selection, empty driver table, zero rows, second run, two users at once.
   - Return tables, `sy-subrc`, and exceptions that nobody reads.
   - Commit or rollback in code that somebody else calls. Missing or early released locks.
   - Missing authorization check on a new way to the data. Input used in dynamic SQL.
   - SELECT in a loop at production volume.
   - Direct writes to SAP tables.
7. Run `abap-interrogate`. For anything beyond a small change, hand it to ms-standard-reviewer with the diff and the goal only.
8. For each suspicion, write the failure: this input, in this state, gives this wrong result. No scenario, no finding. Naming and style go to the site's ATC variant.
9. Run `transport-blast-radius` when shared or dictionary objects are in the list.
10. Judge the tests: would they fail if the rule were wrong? A test that repeats the code proves nothing.
11. Give one verdict: go, go after the listed fixes, or stop. When fixes arrive, review the new diff, not the promise.

## No system access

- Review the source given. State what you could not see: callers, target version, configuration, ATC result.
- A partial include gets a partial verdict. Say which part.

## Exit criteria

- Each finding has a location, a scenario, an effect, and the smallest fix.
- The verdict names what it covers. With nothing found, the reply is the verdict and what was covered.

## Reply must contain

- Verdict first.
- Findings by damage: wrong data, then stops work, then upgrade or performance cost.
- What was not reviewed.
- About the code, never about the person who wrote it.
