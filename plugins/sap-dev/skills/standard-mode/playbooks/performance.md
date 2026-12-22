# Performance

Slow, timing out, or a batch window that no longer fits. Measure, change one thing, measure again.

Principles: [Volume is part of the requirement, Pin the behavior before you move the code, Ask who else calls it](../references/principles.md).

## Steps

1. Get the target: which step, how slow, how fast it must be, for which selection and data volume. "Faster" is not a target.
2. Split always slow from sometimes slow and suddenly slow.
   - Suddenly: look for what changed, in code, data volume, variant, or statistics.
   - Sometimes: look at load, locks (SM12), and work processes (SM50, SM66) at that time.
3. See where the time goes before you read code. STAD gives database, CPU, and wait time for one finished step.
4. Pick the tool by the answer.

   | Time is in | Use |
   |---|---|
   | Database | ST05 for one run. SQLM for what production really executes |
   | ABAP | SAT, or the ABAP profiler in ADT |
   | Both, one transaction or another user's job | ST12 where installed |
   | OData or RAP | Cross trace in ADT, then ST05 on the backend |
   | Waiting: locks, RFC, enqueue | SM12, SM66, and the partner system |

5. Record a baseline: tool, system, selection, row counts, first run and repeated run. Buffers make the second run faster, so compare like with like.
6. Take the largest item only. Work down this list and stop when the target is met.
   1. Do not do it: unused columns, unused joins, a call whose result nobody reads.
   2. Do it once: identical SELECTs, reads inside a loop, master data read per row.
   3. Do it in one trip: join or CDS view instead of nested reads. Guard `FOR ALL ENTRIES` against an empty table.
   4. Find it faster: selection that matches a key or index, sorted or hashed internal tables.
   5. Do it in portions: package size, parallel tasks with a clear restart point.
   6. Ask Basis: index, statistics, memory. A new index costs every write, so it needs a measured reason.
7. HANA: fewer round trips and fewer columns matter most. An aggregation belongs in the database. Do not add indexes from old row-store habits.
8. Pin the result first: same selection, same rows, same totals before and after. Changed sort order counts as a changed result.
9. Change one thing. Measure with the same tool and selection. Keep it only if the number moved.
10. Test with production-like volume in QAS. If QAS is small, say what row count the result holds for.
11. Run `abap-interrogate` on the diff, then [transport-release](transport-release.md).

SQLM collects in production with low overhead, but switching it on is a system change. The Basis team does it. SWLT combines its data with static check findings to rank custom SQL.

## No system access

- Review the source against step 6 and rank findings by expected row count. Label them "suspects", not causes.
- If the source is there, hand over the rewrite for the top suspect, labelled "not measured". Guard an empty driver table. Give the comparison the operator should run: same selection, runtime, row count and totals, before and after.
- Ask for one STAD record or one ST05 summary by statement. That usually decides between database and ABAP.

## Exit criteria

- The target is met at the stated volume, or the remaining limit is named and measured.
- The output is identical.

## Reply must contain

- Before and after, with system, selection, row count, and tool.
- What took the time and which single change moved it.
- What was tried and reverted, and what production still has to confirm.
