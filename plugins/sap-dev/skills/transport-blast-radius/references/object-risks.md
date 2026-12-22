# Risks by object type

Read the rows that match the object list. "Look at" names what to check. It does not claim that the problem is there.

## Repository objects

| Object | What breaks elsewhere | Look at |
|---|---|---|
| Function module, RFC-enabled | External callers do not appear in where-used. A new mandatory parameter or a changed structure fails at run time | Interface diff, SM59 destinations, middleware owners |
| Function module, local | Dynamic calls, `CALL FUNCTION ... IN UPDATE TASK` | Text search for the name |
| Global class or interface | A new method in a global interface gives only a syntax warning in implementing classes. The call dumps with `CALL_METHOD_NOT_IMPLEMENTED`. List the classes yourself. A changed signature breaks callers and subclasses | Subclasses, implementing classes, test doubles |
| Include | Every program that includes it changes | Where-used of the include, not of the main program |
| Report | Saved variants with old selection fields, job steps, `SUBMIT` from other programs | Variants, SM37 |
| BAdI or enhancement implementation | Runs for every caller of the exit: dialog, batch, interface, mass processing. Two active implementations of one exit can overwrite each other | Filter values, other implementations, batch input |
| CDS view | Views built on it, OData services, extractors, access controls. A changed join can change the row count and no caller notices | Dependent views, row count before and after |
| Message class | Interfaces and jobs that react to a message number | Text search for class and number |

## Dictionary objects

| Object | What breaks elsewhere | Look at |
|---|---|---|
| Field added to a table | Usually no conversion. `SELECT *` into fixed structures, extractors and file layouts can change | Where-used of the structure |
| Field removed, shortened, or key changed | Conversion and data loss, or runtime errors | Row count, field content in PRD, database space |
| Structure used in an RFC or a file | The receiver reads shifted fields | All consumers of the interface |
| Domain or data element | Every table and screen that uses it. A length change can turn into many table changes | Where-used of the domain, then of its data elements |
| Append structure | All users of the base table | Same as for a field added |
| New index | Slower writes. The build takes time on a large table | Row count, write volume |

## Customizing and master settings

| Object | What breaks elsewhere | Look at |
|---|---|---|
| Cross-client customizing | Every client in the system | SCC4 client list, owners |
| Table content by key | Overwrites the same key in the target, including changes made there | Compare target and source before import |
| Whole table instead of keys (`TABU` with `*`) | Replaces entries nobody meant to move | Key list in the request |
| Deleted entry | The deletion travels too. Open documents may still use the value | Open items and documents that use it |
| Role | Generated profile and user comparison in the target | PFCG in the target |

## Number range intervals

SAP help: on import, all intervals of that number range object are **deleted first** in the target. The current numbers come across with the value they had **at export**. In a live system this can set the counter back and cause duplicate numbers.

Do not put intervals of a live object in a transport. Maintain them by hand in the target, with a written step and an owner.

## Often maintained per system

These often need a manual step in each system. Check each one. Do not assume that the request carries it.

- RFC destinations and logical ports
- Certificates and stored credentials
- Partner profiles and ports
- Background jobs and their variants
- Number range intervals
- Activated services
- User assignments of roles

## Facts about the import

| Fact | Source |
|---|---|
| Phases: dictionary import, activation, distribution, structure conversion, move nametabs, main import, optional versioning, after-import methods, generation | SAP Learning |
| The dictionary import is inactive. SAP places the start of downtime at activation | SAP Learning |
| tp aborts by default when a phase returns more than 8. `STOPONERROR` changes that limit | SAP Learning |
| Cancelling one import does not take back a change. You remove it in DEV and ship that in an additional request | SAP Help |
| When a whole queue is imported together, the latest version of an object ends up active | SAP Help |
| A transport of copies carries the current version. The original location stays unchanged, and there is no automatic delivery to later systems | SAP Help |

## Sources

- [SAP Learning: import process](https://learning.sap.com/courses/technical-implementation-and-operation-ii-of-sap-s-4hana-and-sap-business-suite/import-process-1)
- [SAP Help: withdrawing a transported change](https://help.sap.com/saphelp_sm72_sp03/helpdata/en/4d/7411ee8fd75d91e10000000a15822b/content.htm)
- [SAP Help: cross-client customizing in systems with several clients](https://help.sap.com/SAPhelp_nw73/helpdata/en/4e/c36eacd8f9657fe10000000a42189b/content.htm)
- [SAP Help: transport number range intervals](https://help.sap.com/saphelp_sm71_sp08/helpdata/en/1f/83112d4bc511d189750000e8322d00/content.htm)
- [SAP Help: transports of copies](https://help.sap.com/saphelp_nw73/helpdata/en/57/38e1a94eb711d182bf0000e829fbfe/content.htm)
- [SAP Help: Transport Organizer Tools](https://help.sap.com/saphelp_nw73/helpdata/en/57/38e2a54eb711d182bf0000e829fbfe/content.htm)
- [ABAP documentation: INTERFACES in classes](https://help.sap.com/doc/abapdocu_752_index_htm/7.52/en-US/abapinterfaces_class.htm)
- [SAP Learning: handling changes to database tables](https://learning.sap.com/courses/building-data-models-with-the-abap-dictionary-and-abap-core-data-services/handling-changes-to-database-tables_d6d6d97a-979e-4efe-b5c3-f3e3d85332fb)

The tables on repository and customizing objects are field knowledge without a single source. Confirm each point on the system.
