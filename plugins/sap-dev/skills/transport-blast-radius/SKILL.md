---
name: transport-blast-radius
description: "Finds what an SAP transport or change breaks elsewhere before release: where-used gaps, missing or overtaking requests, import order, table conversion, cross-client customizing, content that does not travel, cutover steps, and the real way back (an imported transport cannot be un-imported). Use before releasing or importing a transport, for a small change to a shared object, or for a cutover plan. Triggers: transport impact, STMS, import order, rollback, cutover, 트포, 트랜스포트, 이관, 운영 반영, 영향도 분석, 순서 꼬임, 롤백, 컷오버."
allowed-tools: Read, Grep, Glob
---

# Transport blast radius

Work out what this import does to other programs, clients and partner systems, and what the site can do if it goes wrong. Reply in the user's language.

Where-used covers static references inside one system. This skill is for the rest: names built at run time, other requests, other clients, existing data, and callers outside SAP.

You prepare and check. A human releases and imports. For an import that already failed, use the `sap-transport-debug` command if it is installed.

## 1. Get the real object list

Work from the object list of the request (SE09 or SE10, menu path **Tools > ABAP Workbench > Overview > Transport Organizer**), not from the description of the change.

- Which requests belong to the change? Include the customizing request and requests from other teams.
- For each object: added, changed or deleted? What is the difference from the version **in the target system**? The difference from the last DEV version is not enough.
- Which systems and clients receive it?

If you have only a diff or a repo, say that the object list is not confirmed.

## 2. Write the import condition

Complete this sentence: "This may go to PRD because ...". The ending is a statement about the target system that somebody can look up:

- "... the table has no rows there."
- "... the new parameter is optional, and no RFC partner sends it."
- "... no request in the queue holds the same class."

Check that statement before any side question, in the target system and not in DEV. If you cannot finish the sentence, go back to step 1.

## 3. Look past the where-used list

Run where-used first (SE11, SE24, SE37 or SE38: **Utilities > Where-Used List**). Then search as plain text for what it can miss:

- **Dynamic use.** Names in variables: `CALL FUNCTION lv_name`, `SUBMIT (lv_prog)`, `(lv_table)`, `CREATE OBJECT ... TYPE (lv_class)`. Names stored in customizing or Z tables.
- **Callers outside the system.** RFC, OData, SOAP and IDoc partners, middleware, spreadsheets, BI extractors.
- **Saved states.** Report variants, job steps (SM37), layouts, queued tRFC and qRFC calls, update records that wait in SM13.
- **Structure growth.** A new field in a shared structure or append reaches every place that uses it: `MOVE` between structures, file layouts, RFC interfaces, `SELECT *`.

Risks by object type: [references/object-risks.md](references/object-risks.md). Read only the rows for the types in the object list.

## 4. Check the order

- **Missing part.** An object uses a new data element, message, role or setting that sits in another request, or in none.
- **Overtaking.** Another open request holds the same object. If the older version is imported later, it overwrites the newer one. SAP's Transport Organizer Tools can search for an object in all requests.
- **Held back.** If one request of the group is stopped, which of the others still work alone?
- **Left behind.** The change is in PRD but not in a parallel line, such as a project track. The next project import removes it.

Give the order as a list of requests with a reason for each arrow. "By number" is not a reason.

## 5. Check the client scope

Cross-client customizing changes every client in the target system. It travels in a Workbench request. Name each client that shares the target system and who owns it. For client-specific customizing, name the clients that must receive it. An import into one client does not reach the others.

## 6. Check the moment of import

- A change to table structure can need a conversion. SAP warns of partial data loss when a field is removed or shortened, and of runtime errors when the key or a field type changes. Ask for the row count in PRD.
- From dictionary activation on, SAP treats the import as downtime. Jobs and users that run the changed objects can fail.
- By default tp stops when a phase returns more than 8. So a request can end with code 8 and leave the target incomplete. Read the log of every phase.
- List the jobs, interfaces and period-end steps in the import window.

## 7. Write the way back before release

**There is no un-import.** The way back is a new request that carries the earlier state. Prepare it now, while the earlier state is easy to get.

| Changed | Way back | Not restored |
|---|---|---|
| Source code | Restore the old version in DEV from version management, release a new request | Documents posted by the new code |
| Dictionary | Transport the old definition | Content of removed or shortened fields |
| Customizing | Transport the old values, written down before the change | Documents that used the new values |
| New object | Switch it off or remove the call. Delete it later | Data already in its tables |
| Number range interval | None that is safe | See the reference |

- The target system may have no old version. It creates versions at import only if the transport parameter `VERS_AT_IMP` is active.
- Importing an old request again brings back **all** of its objects in their old state, not only the one you want.
- If the way back loses data, reduce the risk first: a switch, a data copy with an owner, or two smaller transports.

## 8. Grade the risks

For each risk, write what fails, at import or in which later job or posting, how often that case occurs at this site, and the damage: blocked work, wrong documents, or rework. Label the evidence: **said**, **read**, **checked** (where-used, syntax, ATC), **ran in DEV**, **observed in target**.

The import condition needs at least **checked**, or a display in the target. Below that it is `OPEN`, and the request waits.

## Output

```
Requests:     <numbers, and the effect of their objects on the target>
Condition:    may go to <system> because <statement>   evidence: <label, source> | OPEN
Breaks:       <object or caller> | <scenario> | <how often, damage> | <evidence>
Ruled out:    <risk> | <the lookup that excludes it>
Order:        <request 1> -> <request 2>, because <dependency>
Clients:      <who else is affected>
By hand:      <step, system, client, owner>
Way back:     <new request with ...>; not restored: <data>
Look first:   <one display or test, with system and client, that settles the condition>
Not verified: <what, and the exact check for the operator>
```

Put the worst risk first. If nothing breaks, say so and show what you ruled out. Do not fill the table with maybes.
