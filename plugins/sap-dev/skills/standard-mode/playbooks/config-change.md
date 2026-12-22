# Config change

Customizing decides behavior for every document in its scope. Treat it as code without a compiler.

Principles: [Name the system and the client, Ask who else calls it, There is no undo](../references/principles.md).

## Steps

1. State the behavior wanted, with one example document that must change and one that must not.
2. Find the exact setting: IMG activity (SPRO), view or view cluster, key fields. Use the module skill's IMG guide if it is installed. Do not guess a path.
3. Read the current entry in DEV, QAS, and PRD. SCMP compares one table or view between systems, SCU0 compares wider scopes. Old differences come first, or your transport will overwrite them.
4. Ask who reads this setting: other company codes, plants, document types, custom code that selects from the table, other modules.
5. Check the client role.
   - Client-specific: moves with a customizing request, then needs a copy into other DEV clients.
   - Cross-client: changes every client in the system as soon as it is saved. Pause and tell the others.
   - Maintained directly in production ("current settings"): no transport. Needs its own approval and record.
6. Check for open documents that started under the old setting: orders, open items, running jobs, periods. Decide whether they finish under the old rule.
7. Prefer a new entry over changing one in use. Copying an entry and assigning it to the new scope keeps the old documents stable.
8. Save into a customizing request with a text that names the purpose. Look at the recorded keys. A whole table in the request where one row was meant is a defect.
9. Keep these out of an ordinary request.
   - Number range intervals: an import replaces the target's intervals and brings the source's number status with it. Maintain them in each system.
   - Anything with passwords, hosts, or partner addresses.
10. Record the old values as text or a screenshot. That is the way back and the audit record (증적).
11. Test both examples, then one document through to its accounting or stock result.
12. Run `transport-blast-radius`, then [transport-release](transport-release.md). Leave out dates close to period-end unless the change is for the close.

S/4HANA public cloud: settings are made in SAP Central Business Configuration or in the configuration apps, and the tenant's transport apps move them. Some must be maintained in each tenant. SPRO and SM30 are not available.

## No system access

- Give the operator the activity, the keys, current and new value side by side, and the test with its expected result.
- Mark any path you did not verify for the release.

## Exit criteria

- The changed and unchanged examples behave as stated in the test system.
- The request contains the intended keys and nothing else.

## Reply must contain

- Setting, keys, old value, new value.
- Scope: what else follows this setting, and what happens to open documents.
- Request number if the user gave one, manual steps, test result with its system and client, way back.
