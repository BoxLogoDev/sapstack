# Interface

Build, change, or repair an exchange between SAP and another system. Both sides own the contract.

Principles: [Assume it will run twice, Start from one real document, Ask who else calls it](../references/principles.md).

## Steps

1. Draw the path in one line: sender, middleware, receiver, protocol, direction, synchronous or not, volume, owner of each side.
2. Take one message and find its key on every hop. Without a shared key, adding one is the first improvement.
3. Repair: find the last hop where the message was right.

   | Technology | Look in |
   |---|---|
   | IDoc | WE02 or WE05 for status and segments, BD87 to process again |
   | tRFC, qRFC, bgRFC | SM58. SMQ1 outbound and SMQ2 inbound. SBGRFCMON |
   | OData | /IWFND/ERROR_LOG on the hub, /IWBEP/ERROR_LOG on the backend |
   | SOAP | SRT_MONI, SRT_UTIL |
   | PI/PO, Integration Suite | SXMB_MONI for the ABAP part, message monitoring in the middleware |
   | Connection | SM59 test, then user, authorization, certificate |
   | Application error | SLG1, ST22, SM13 |

4. Sort the error: connection, authorization, format, mapping, business rule, or duplicate. Business errors go to the data owner. Fixing them in the mapping hides them.
5. Before processing again, check that the document does not exist already. Test with one message. A human starts the mass run.
   - BD87 processes the existing IDoc. WE19 creates a new one with a new number, so it is a test tool, not a repair tool.
   - A queue stops at its first error. Deleting that entry loses the message and can break the order of the rest. Read it first.
6. New or changed: choose the API with `fit-to-standard`. Released API first, then BAPI or standard IDoc, then a custom service. Direct table access from outside is not an interface.
7. Write the contract: fields, types, units, currency, time zone, code page, mandatory values, error answer, version. Add one sample message per case.
8. Decide the failure behavior: who is told, how it repeats, what key stops a duplicate, whether order matters, how long data is kept.
9. Change only by adding: a new optional field is safe if the receiver ignores unknown ones. Ask, do not assume. Anything else is a new version, and both run until the last caller has moved.
10. Test with real sample messages: good, duplicate, out of order, missing master data, partner down, peak volume.
11. Run `abap-interrogate` and `transport-blast-radius`. Destinations, partner profiles, certificates, and endpoints usually need manual steps per system. List them.
12. Agree on the cutover order with the partner, and on what happens to messages in flight. Then [transport-release](transport-release.md).

Public cloud: exchange runs through communication arrangements and released APIs. There is no SM59 for customers, so ask for the arrangement and its monitor.

## No system access

- Work from one masked payload and the error text. Return the mapping or parser finding, and the hop to check next.

## Exit criteria

- One named message was followed end to end, and the receiver confirmed the business result, not just "received".
- A duplicate was sent and did no harm.

## Reply must contain

- The path, the hop that failed or changed, and the message key used as proof.
- Contract changes and who on the other side agreed.
- Repeat and duplicate behavior, manual steps per system, and messages still open.
