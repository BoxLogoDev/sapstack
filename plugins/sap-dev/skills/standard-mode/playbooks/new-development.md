# New development

A new custom report, app, service, or business object.

Principles: [Take the nearest legitimate route, Volume is part of the requirement, The transport is the change](../references/principles.md).

## Steps

1. Write who uses it, what decision or step it supports, and how often. Get one real example of the expected output.
2. Run `fit-to-standard`. Search for a standard app, a standard report variant, and an existing Z object that does most of it. Extending one of these beats a new object.
3. Agree on what is out of scope. Write acceptance examples: normal, empty, error, no authorization, large volume.
4. Choose the build style by where it runs.

   | Situation | Start with |
   |---|---|
   | S/4HANA public cloud or BTP ABAP environment | ABAP Cloud: CDS, RAP, released APIs |
   | S/4HANA on-premise or private cloud, new app or service | CDS and RAP where the release supports it. Record each unreleased object and its level |
   | S/4HANA, internal list or job | Class with a thin report. CDS for reading |
   | ECC | Class with a thin report. Use only syntax the ABAP platform release has |
   | Loose coupling, separate users or lifecycle | Side-by-side on BTP |

5. Design the data first: source tables or released CDS views, keys, expected row counts, currency and unit fields, time zone. A new Z table needs an owner, a delivery class, a maintenance route, and a deletion rule.
6. Name the authorization objects for read and write. Write them into the acceptance examples.
7. Separate three parts: input and output, business rule, data access. The rule part must run in a unit test with no database.
8. Build in slices that each run end to end. The first slice is one record from selection to output. Use `abap-test-first` for the rule, abap-worker for objects that can be built independently.
9. Put into configuration what the business will change. Leave the rest in code. No org values in source.
10. For writes: use a released API or BAPI, never a direct update of SAP tables. Define locking, commit owner, and what a restart does.
11. Run syntax check, ATC with the site's variant, unit tests, then `abap-interrogate`.
12. Show the user the first real output before you finish the remaining slices.
13. Check the object list: package, texts, translations, roles, T-code or tile, job, number range, customizing. Then [transport-release](transport-release.md).

## No system access

- Deliver source in abapGit layout with tests, and the list of objects a human must create.
- State that nothing has been activated. Mark every SAP object name you did not verify for this release.

## Exit criteria

- Every acceptance example has a result with an evidence level.
- ATC has no open finding that the site's rules block, or each has an approved exemption.
- Someone other than the author can say who owns it and how to restart it.

## Reply must contain

- What it does and does not do.
- Why standard was not enough, in one sentence.
- Objects, transports, authorizations, manual steps.
- Results per acceptance example, and what volume was tested.
