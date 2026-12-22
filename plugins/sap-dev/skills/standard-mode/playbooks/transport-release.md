# Transport release

Move a finished change to the target system. You prepare and check. A human releases and imports.

Principles: [The transport is the change, There is no undo, Name the system and the client](../references/principles.md).

## "Can this go in now?"

Answer with a verdict first, then the reason. Do not answer with a checklist alone.

- **Go**: every line below is known and true.
  - The same requests, in the same order, were tested in QAS.
  - The way back is prepared, and somebody can carry it out.
  - The import condition from `transport-blast-radius` is checked, not assumed.
  - Somebody who knows the change is reachable through the next job cycle. Before a weekend or a holiday, that means the weekend.
- **Wait**: one line is unknown or false. This is the default, also on a Friday evening. Say "not tonight", name the missing line, who can supply it, and the next good window.
- **Stop**: a known defect, a missing request, or data loss without a way back.

If waiting costs more than the risk, name the emergency route below and who has to approve it.

## Steps

1. List the requests for this change (SE10 for your own, SE01 for any) with type, owner, status, target, and text.
2. Read the object list of each request against the change you meant.
   - Missing: new data elements, texts, message classes, roles, customizing keys, table maintenance.
   - Extra: another person's work, a whole program where one include was meant, whole tables of customizing.
   - Local objects in `$TMP` do not move. Inactive objects block or break.
3. Run `transport-blast-radius`. Take from it the dependents, the order, other open requests on the same objects, and cross-client content.
4. Check that the version leaving DEV is the tested version. Changes saved after the test go out as well.
5. Run ATC and unit tests on the object list. Many sites also run ATC at release. Finding out there is late.
6. Write the way back before release. Released content cannot be taken out of a target. The way back is a new request with the earlier version, and data changes need their own plan.
7. **Pause.** A human releases tasks, then the request.
8. Import into QAS in the planned order. Read the import log in STMS: 0 is clean, 4 is a warning to read, 8 or higher means something did not arrive.
9. Test in QAS with a user who has business roles, not developer rights. Test the change, one neighbour that uses the same objects, and the manual steps. Record the evidence (증적).
10. Plan the production import: approval, time, jobs and interfaces that must pause, period-end, users online. A change to a large table or a widely used object needs a quiet window, since it can lock the table or force mass regeneration.
11. **Pause.** A human imports to PRD, same requests, same order. If one is held back, check again what depends on it.
12. After the import: log, manual steps, one real business step, then ST22, SM13, and SM37 through the next cycle.
13. Close: record what moved, when, who approved, test evidence, and anything left in the queue.

- Early test without releasing the original: a transport of copies (SE01). The original still has to go through the full route.
- Emergency: the same steps, faster people. Bring the fix back to DEV and QAS at once, or the next transport removes it.
- S/4HANA public cloud: the tenant's transport apps replace STMS. Check the tenant's release calendar before you promise a date.
- abapGit moves source, not approval. A pull into QAS or PRD is not a release.

## No system access

- Ask for the object list and the import log as text. Return the order, gaps, and a checklist with names and times to fill in.

## Exit criteria

- The log is clean or each warning is explained, manual steps are done, and one real business step worked in the target.
- Until then the state is "released" or "imported", not "done".

## Reply must contain

- For a yes or no question: go, wait, or stop, in the first line.
- Requests in import order, with what each contains.
- Manual steps with system, client, and owner. The way back and what it does not restore.
- State per system: released, imported, tested, confirmed. Each with evidence or "not verified".
- The next human action.
