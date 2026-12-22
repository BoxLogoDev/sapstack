# Short dump

A runtime error in ST22, or in the feed reader and runtime error view of ADT. The dump tells you where the program stopped. Your job is where it went wrong.

Principles: [Find the first wrong value, One unit of work has one owner, Volume is part of the requirement](../references/principles.md).

## Steps

1. Ask who is blocked and by when. If work is blocked now, do steps 1 and 3 of [incident-fix](incident-fix.md) first: impact, then containment. Come back here for the cause.
2. Get the full dump text, not a screenshot of the first page. You need: runtime error, exception class, program, include and line, call stack, system fields, chosen variables, user, client, time.
3. Count it. Same error, same line: how many, since when, which users or jobs. One dump and 400 dumps are different problems.
4. Find the owner: walk the call stack from the top to the first custom object. If none exists, check for active enhancements and modifications in that path before you call it an SAP error.
5. Read the source at the stop line in the version that dumped. Check whether the object changed after the dump.
6. Match the error to its first question.

   | Runtime error | Ask first |
   |---|---|
   | `GETWA_NOT_ASSIGNED`, `OBJECTS_OBJREF_NOT_ASSIGNED` | Which read or creation failed earlier, and was its result checked |
   | `CONVT_NO_NUMBER` | Where the text entered the system, and in which user format |
   | `TIME_OUT` | Dialog step over its limit. Go to [performance](performance.md). Raising the limit or moving to batch hides it |
   | `TSV_TNEW_PAGE_ALLOC_FAILED` | Which internal table grew, and whether the selection was empty |
   | `DBSQL_DUPLICATE_KEY_ERROR`, `SAPSQL_ARRAY_INSERT_DUPREC` | Whether the work ran twice, or a number range is behind |
   | `COMMIT_IN_POSTING` | Which exit or called function commits during the update |
   | `MESSAGE_TYPE_X` | The message number in the dump and the state it protects. Do not remove the message |
   | `SYNTAX_ERROR`, `CALL_FUNCTION_NOT_FOUND` | Which import is incomplete or out of order |
   | `UNCAUGHT_EXCEPTION` | The previous exceptions in the chain, not the last one |

7. Trace the bad value backwards to where it was first wrong: caller, database, interface, user input, configuration.
8. Reproduce it in DEV or QAS with the same input. If data blocks that, rebuild the input in a unit test with `abap-test-first`.
9. Decide what the program should do in this state. If the state is legal, handle it. If it is not, stop it at the entry with a message the user can act on. A `CATCH` that swallows the error is not a fix.
10. If it happened in the update task, check SM13 and find out what was not posted. List those documents.
11. Search the same pattern in sibling code. Report the hits. Fix them only if the user agrees.
12. Fix, test, run `abap-interrogate`, then [transport-release](transport-release.md).

## No system access

- Work from the pasted dump and the source. Say if the source may not match the active version.
- If only the error name is known, ask for the "source code extract", the call stack, and the chosen variables.

## Exit criteria

- The same input no longer dumps, and the result is right, not just quiet.
- ST22 shows no new entry for that line after the next normal cycle in the target system.

## Reply must contain

- If work is blocked: status, containment, next check, before anything else.
- One sentence for a non-developer: what happened and whether data was lost.
- Stop line, first wrong value, and why it arose, with evidence levels.
- The fix, the reproducing test, unposted documents, and similar places found.
