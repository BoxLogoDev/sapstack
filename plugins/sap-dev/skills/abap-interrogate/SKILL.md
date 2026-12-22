---
name: abap-interrogate
description: "Adversarial review of an ABAP change or design. Tries to break it and keeps only findings with a concrete failure scenario: this input, in this state, gives this wrong result. Drops style, naming and maybes. Use after writing or changing ABAP, before release, or for 'tear this apart', 'what did I miss', 'challenge this code'. Read-only. Triggers: ABAP code review, find bugs, 코드 리뷰, 코드 검토, 허점 찾아줘, 이 코드 괜찮아, 이관 전 검토, 운영 올리기 전 확인."
allowed-tools: Read, Grep, Glob, Agent
---

# ABAP interrogate

Try to break the change. Report what broke. Do not fix it. Reply in the user's language.

One rule decides everything: **no scenario, no finding.** A scenario names the input, the state of the system, and the wrong result. "Could cause problems" is not a scenario.

## 1. Set the frame

- **Scope:** the objects or request in the task. If none is given, the diff against the target version, or the branch diff in a repo.
- **Intent:** one sentence, taken from the request and not from the code. If you cannot state it, ask.
- **Facts:** release, edition, row count in production, who calls the code (dialog, batch, RFC, update task, exit).
- **Assumptions:** list each fact you had to assume. A finding that depends on one says so.

Read the whole unit around the diff, not only the changed lines. Read at least one real caller.

## 2. Attack

Go through the lenses in [references/attack-lenses.md](references/attack-lenses.md). Use the ones that fit the change. Always run these five:

1. **Nothing there.** Empty selection, empty driver table, initial value, no authorization, zero rows.
2. **Twice.** Second run, double click, restarted job, reprocessed IDoc, two users at once.
3. **Half done.** A failure after the first write. Who rolls back, and what stays behind?
4. **Somebody else's.** A commit, a lock, a global variable or a buffer that belongs to the caller.
5. **Real size.** Production volume, all company codes, all currencies, all languages.

For a large or risky change, start separate reviewers with different lenses. Use the `ms-standard-reviewer` agent if it is installed. Give each one the diff and the intent. Do not give them your opinion of the code.

## 3. Try to kill each finding

For every suspicion, look for the reason it cannot happen:

- A check in the caller, a key constraint, a lock, a selection that excludes the case.
- A setting that makes the state impossible. Name it and where to look.
- SAP documentation that says the statement behaves differently.

If you find the reason, move it to **Cleared**. If you cannot decide, it is a question and not a finding. Put it under **Open** with the check that decides it.

Then raise the evidence as far as is cheap. A failing ABAP Unit test is the best proof (`abap-test-first`).

| Evidence | Means here |
|---|---|
| said | Someone reported it. Never enough for a finding |
| read | You traced the path in the source, line by line |
| checked | A tool confirmed it: syntax check, ATC, abaplint, where-used |
| ran in DEV | A test or run on DEV showed the wrong result |
| observed in target | It already happened there: a dump, a log, a wrong document |

## 4. Rate by damage

| Severity | Use when |
|---|---|
| **Blocker** | Wrong or lost business data, a double posting, a security hole, or a process that stops |
| **Major** | Wrong result in a case that will occur, a dump, or a run time that breaks the job window |
| **Minor** | Real but rare, visible to the user, and easy to correct |

Severity comes from the scenario, not from the rule that was broken. An unlikely scenario lowers the severity. It does not raise the evidence.

## 5. Drop these

- Naming, formatting, comment style, old syntax that still works, method length. ATC and the site's guideline own them.
- Anything ATC or the syntax check already reports. Say "run ATC" once.
- Trouble that starts only if somebody extends the code later. Review the request in hand.
- Problems the old code already had and the change does not touch. Mention them in one line at most.

Count what you dropped. Do not list it.

## Output

```
Verdict:  go | go after fixes | stop
Intent:   <one sentence>
Scope:    <objects, versions>   Assumed: <facts>

[Blocker] <title>
  Where:    <object / include / method : line>
  Scenario: <input> + <state> -> <actual result>, expected <result>
  Evidence: <label>: <line, test output or log>
  Fix:      <smallest change, one line>

Open:     <question> -> <exact check that decides it>
Cleared:  <suspicion> -> <why it cannot happen>
Dropped:  <count> style or tool-owned remarks
Not reviewed: <callers, configuration, target version, ...>
```

- Sort by severity, then by evidence.
- Merge findings with the same root cause.
- If nothing survived, say so and let the Cleared list carry the review. Do not invent a finding to look thorough.
- Write about the code, never about the person who wrote it.
