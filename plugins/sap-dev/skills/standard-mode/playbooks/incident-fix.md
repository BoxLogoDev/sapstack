# Incident fix

Something that worked is broken, or a result is wrong. Two jobs, in order: get the business moving, then remove the cause.

Principles: [Start from one real document, Find the first wrong value, Assume it will run twice, There is no undo](../references/principles.md).

If the user already has a runtime error and nobody is blocked, start with [short-dump](short-dump.md). If someone is, do steps 1 and 3 here first. If a message or queue is stuck, start with [interface](interface.md).

## Steps

1. Record impact in one line: who is blocked, since when, which deadline, whether a workaround exists.
2. Get one failing key and one comparable working key, with system, client, user, and exact time. Get the message class and number, not a paraphrase.
3. If work is blocked now, offer containment first: a manual route, a paused job, a stopped partner feed. Say what it leaves behind to clean up.
4. Ask what changed: recent imports (import history in STMS), configuration (change logs in SCU3 where logging is on), master data, authorizations, batch variants, partner systems. No change found is a result. Write it down.
5. Collect the traces for that user and time.
   - Dumps: ST22. SM21 for the system log, SLG1 for the application log.
   - Update terminated: SM13. SM12 for locks, SM37 for the job log.
   - Missing authorization: SU53 right after the failure, or STAUTHTRACE.
   - Public cloud: the matching monitoring apps, and ADT for custom code.
6. Write two to four hypotheses. For each, the observation that would rule it out. Run the check that eliminates the most first.
7. Reproduce outside production with the same configuration and similar data. If it only fails in production, compare configuration, data, and object versions between the systems.
8. Name the first wrong value and why it arose. The cause must explain the failing key and the working key.
9. Choose the repair by cause.
   - Data: correct it through the business transaction, never on the table.
   - Configuration: [config-change](config-change.md).
   - Code: failing test first with `abap-test-first`, then the smallest fix, then `abap-interrogate`.
   - Standard error: search for an SAP Note by message number and program, then open a case with the evidence. Do not patch standard code.
10. Find the documents already damaged. State the selection that lists them and how each is corrected.
11. Before any repeat of an update, IDoc, or job, check whether the document exists already. A human triggers it.
12. Run `transport-blast-radius`, then [transport-release](transport-release.md). Urgent means a shorter queue, not a skipped test.
13. After the import, repeat the original failing step with the user. Watch the logs through the next normal cycle.

## No system access

- Ask for the failing key, the message number, and the text of the relevant log. Return hypotheses with their checks, not a diagnosis.
- Never present a workaround as the cause.

## Exit criteria

- The original step works in the target system, or the reply says it is not yet confirmed there.
- The cause explains both keys, and the damaged documents are listed or shown to be none.

## Reply must contain

- During the outage: status, containment, next check. Three lines, no lecture.
- At the end: impact, cause with evidence level, fix and transport, affected documents, way back, and one thing that would have caught it earlier.
