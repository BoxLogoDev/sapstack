# Enhancement

Change or extend what standard SAP does, without owning a copy of it.

Principles: [Take the nearest legitimate route, One unit of work has one owner, Ask who else calls it](../references/principles.md).

## Steps

1. Restate the need as a business rule with one example that must change and one that must not. Drop the solution words ("we need an exit").
2. Run `fit-to-standard`. If configuration covers it, go to [config-change](config-change.md). If a key-user extension covers it, follow [the key-user branch](#key-user-branch) instead of steps 3 to 8.
3. Find extension points at the exact moment the rule needs: before a check, on save, after save, on output.
   - Released and documented first: SAP documentation, released objects in ADT.
   - Classic: SE84 and SE18 by package, SMOD for old exits. For BAdIs called in the process, stop in the debugger in DEV and look at the call stack.
   - Fiori: the app's extension documentation, custom fields and logic, CDS extension.
4. Compare candidates: does it have the data you need, is it called in every channel (dialog, batch, BAPI, IDoc, API), can it be filtered, is it already implemented by someone.
5. State the clean core level of the choice.
   - A: released APIs and extension points. B: classic APIs SAP documents. C: internal objects.
   - D: modifications, implicit enhancements, writes to SAP tables. Not a proposal. If the user insists, show the upgrade cost and the nearest C or better.
   - Public cloud offers released points only. If none exists, look at side-by-side.
6. Keep the implementation thin: read the interface, call a Z class, write back. The rule lives in the class, so `abap-test-first` can reach it.
7. Follow the rules of the call point.
   - No commit, no rollback, no dialog in save or update.
   - Return messages through the interface. No `MESSAGE` that ends the caller's flow, unless the documentation allows it.
   - Assume mass calls: no SELECT per row.
   - Filter early. Other company codes and document types leave in the first lines.
8. Give the business a switch, such as a filter value or a customizing entry, if stopping it must not wait for a transport.
9. Test the changed example, the unchanged example, and each channel from step 4.
10. Run `abap-interrogate`, `transport-blast-radius`, then [transport-release](transport-release.md).

## Key-user branch

For a custom field or custom logic made in the Fiori extension apps.

1. Ask which app the users work in: VA01 and other SAP GUI screens, or a Fiori app. Test in that one. A field that shows in one can be missing in the other.
2. Check that the Custom Fields app offers the business context, at the right level: header or item. If it does not, return to step 3 of the main list.
3. On-premise: check that key user extensibility is set up (`S_ATO_SETUP`). If not, that is a Basis task to plan first.
4. Before you publish, fix type and length with the business. A published length cannot be reduced.
5. Enable each use separately: user interfaces, reports, forms, and the API if an interface must carry the field. Then publish.
6. Fiori: place the field with UI adaptation. SAP GUI: open the document and confirm that the field is there.
7. If the field needs a default or a check, that is custom logic. Name the extension point and test it with the examples from step 1.
8. Transport it. The apps create local objects first.
   - On-premise: Configure Software Packages, then Register Extensions for Transport, then release in SE09.
   - Public cloud: Export Software Collection in the source tenant, Import Software Collection in the target.
9. Continue with step 9 of the main list.

Sources: [custom fields](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/implementing-key-user-extensions-part-1-custom-fields-and-logic_a67723a7-3bb8-4266-9a10-c4dfd2b9acc4), [transporting extensions](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/exploring-transporting-extensions_af0b3999-b6c9-4a64-ba46-8c056fa97b92). App names differ by release. Confirm them in the user's system.

## No system access

- Name extension points only if you found them in SAP documentation or in the source given. Otherwise give the search: package, SE84 selection, process step.
- Deliver the Z class with its tests, and the implementation as a short snippet to paste.

## Exit criteria

- Both examples behave as stated in every channel used.
- No standard object is modified.

## Reply must contain

- The route chosen, its clean core level, and the next simpler route with the reason it does not work.
- What an upgrade has to retest.
- Which channels were tested and which were not.
- If the answer is no: the evidence, and the closest thing the user can have.
