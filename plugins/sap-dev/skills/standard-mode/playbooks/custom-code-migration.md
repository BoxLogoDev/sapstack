# Custom code migration

Bring custom code to S/4HANA, to a newer release, or closer to clean core. Most of the saving is in code you never adapt.

Principles: [Retire before you adapt, Pin the behavior before you move the code, Volume is part of the requirement](../references/principles.md).

## Steps

1. Fix the frame: source release, target release and feature pack, conversion or new implementation, deployment, freeze date, clean core level the site wants after go-live.
2. Get usage data now, because it needs time. SCMON records calls. SUSG keeps them as an aggregate over a long period. SCMON alone does not keep data for long.
3. State what the usage window covers. Year-end, annual tax, and rare correction programs look unused in a short window. Ask the owners about those.
4. Build the inventory: object, owner, usage, purpose, whether standard now covers it. Mark each one retire, replace, adapt, or keep.
5. Retire first. The owner approves the list, the code stays in a repository or archive, and dependents are checked with `transport-blast-radius`.
6. Run ATC from a central check system against the source system.
   - Variant for the exact target, such as `S4HANA_READINESS_2023`, or `S4HANA_READINESS_REMOTE` for all simplification items.
   - Include the checks for functional correctness on HANA.
   - The simplification content must be current in the check system. An old one reports a false all-clear.
   - The Custom Code Migration app scopes the same findings by usage.
7. Sort findings by cause, not by object. One rule often clears hundreds. Order: will not compile, wrong result, slow, clean core.
8. Look by hand for what static checks miss.
   - Order assumed without `ORDER BY`, then `READ ... BINARY SEARCH` or `DELETE ADJACENT DUPLICATES`.
   - Table and field names built at runtime, native SQL, hints.
   - Material number length in files, fixed offsets, and interfaces.
   - Writes to replaced tables. Some are views now. On MKPF, MSEG and stock quantity fields the write runs without an error and has no effect.
9. Adapt in waves of one finding type. Use ADT quick fixes where offered, a few objects at a time. Check again after each wave, since a repaired syntax error uncovers new findings.
10. Before you change logic, pin it with `abap-test-first` or a recorded output from the source system.
11. Modifications and enhancements: SPDD for dictionary objects during the technical conversion, SPAU and SPAU_ENH for the rest after it. Return to standard is the default. Keeping a modification needs a name and a reason.
12. Compare old and new with the same data: totals per company code and period, row counts, output files. Include one month-end.
13. Move the rest toward released APIs only where the code changes anyway or the object blocks an upgrade.
14. Run `abap-interrogate` on rule-based mass changes: review the rule and a sample, not each diff.

## No system access

- Work from an ATC export and the source. Group by finding type, name the rule for each, and estimate only after a sample was fixed.
- Without usage data, do not call anything unused.

## Exit criteria

- Every inventory line has a decision and an owner.
- Blocking findings are fixed or exempted by name, and result comparison is signed by the business.

## Reply must contain

- Counts per decision and per finding type, with check variant and date of the run.
- The usage window and what it cannot show.
- The next wave, its size, and the risk that no check covers.
