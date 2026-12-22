# Investigation

Answer how something works, why it is like this, or whether it is possible. Read-only. The product is an answer with sources, not a change.

Principles: [Start from one real document, Name the system and the client, Ask who else calls it](../references/principles.md).

## Steps

1. Write the question as one sentence that can be answered yes, no, or with a mechanism. If it hides a decision ("should we"), write down the options.
2. Fix the scope: release, deployment, and one concrete example (a document, a program, a T-code, an app).
3. Find the entry point.
   - T-code to program: SE93. Program to package and author: its attributes in SE80 or ADT.
   - Fiori app: app ID to OData service, then to the CDS view or class behind it.
   - Unknown screen field: F1 technical information. If it shows a structure, trace where the structure is filled.
4. Trace the path from the entry point to the data. Use ADT or SE80 navigation, where-used, and text search for dynamic calls. Note each branch controlled by configuration and the table that controls it.
5. To see what really runs, record it in DEV or QAS: SAT for the call sequence, ST05 for the tables read. On ABAP Cloud use the profiler and the cross trace in ADT.
6. For "why is it like this": read version history, transport texts, and change request numbers in comments. Keep what they state apart from what you infer.
7. For standard behavior: find the SAP documentation page for the release. Community posts are a lead. Label them so.
8. Try to prove your answer wrong with one counterexample: another document type, company code, or client where it should differ.
9. If the question was "can we change this", run the `fit-to-standard` skill before you answer.

## No system access

- Read the source from the abapGit repo or the files given. Without source, say which part of the path is documentation and which is inference.
- Hand over the one check that would confirm the mechanism, usually an ST05 trace or a table display for one document.

## Exit criteria

- The question is answered, or you can name the single missing fact and who has it.
- Each step of the path has an object name and an evidence level.

## Reply must contain

- The answer first, in one or two sentences.
- The path: entry point, decisions, data, with object names.
- What is specific to this system (configuration, custom code) and what is standard.
- For a decision: options with cost and your recommendation. Disagree with the premise if the evidence does.
- If a change follows, the playbook to run next. Do not start it here.
