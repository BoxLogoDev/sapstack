---
name: fit-to-standard
description: "Decides how an SAP requirement should be met: standard process, configuration, key user extension, released API, BAdI, side-by-side on BTP, or custom code. Rates each route with SAP's clean core levels A to D. Never ends at 'it is standard, so no': it names the nearest legitimate route with its cost, or an honest no with evidence. Use before building an enhancement or Z program, and for 'can SAP do this', clean core, fit-gap, BAdI or modification questions. Triggers: 표준이라 안 된다, 표준으로 되나, 핏갭, 갭 분석, CBO 해야 하나, 개발 vs 설정, 클린코어, 유저 엑시트, 모디피케이션."
allowed-tools: Read, Grep, Glob, WebFetch, WebSearch
---

# Fit to standard

Pick the lowest route that meets the need. Then say what it costs. Reply in the user's language.

"It is standard, so no" is half an answer. The other half is one of these two:

- **"Here is the nearest legitimate route, and this is what it costs."**
- **"No, and here is the evidence."** Use it when the need breaks a legal, accounting or data-integrity rule, or when every route was checked and ruled out.

## 1. Restate the need without the solution

Users ask for a field, a button or a Z report. Write down what decision or step they cannot do today, who does it and how often. If the request names a solution, ask what happens without it.

Then fix the environment. The answer changes with each:

- ECC 6.0 with its EhP, or S/4HANA with its release
- On-premise, private edition (RISE), or public edition
- The clean core target the company has set, if any

## 2. Walk down the ladder

Start at the top. Move down only when you can name what the current step cannot do.

| Step | Route | Move down when |
|---|---|---|
| 1 | Change the process to the standard one | The difference is a legal duty or a real business advantage, not a habit |
| 2 | Configuration (SPRO) | No setting covers it, and you name the IMG area you checked |
| 3 | Key user extension: custom field, custom logic, adapted UI | The app or business context does not offer it |
| 4 | On-stack code on released APIs (ABAP Cloud) | A needed object is not released and has no released successor |
| 5 | Side-by-side on SAP BTP, over released APIs or events | It needs the same LUW, or data volume or latency rules it out |
| 6 | Documented BAdI, classic exit or classic API such as a BAPI | No exit exists at the point you need |
| 7 | Internal SAP object behind one wrapper | SAP marks the object as not recommended |
| 8 | Modification, implicit enhancement, direct write to an SAP table | This is the floor. A direct write to an SAP table is never the answer |

Steps 4 and 5 are peers. Choose on-stack when the logic must run inside the SAP transaction. Choose side-by-side when it has its own users, its own release cycle or its own data.

Limits by edition:

- **Public edition:** steps 6 to 8 do not exist. Only released objects can be used. Step 4 needs the developer extensibility option, which SAP ties to the three-system landscape.
- **Private edition and on-premise S/4HANA:** all steps are technically possible. Clean core levels show the upgrade cost.
- **ECC:** steps 3 and 4 are mostly missing. Prefer step 6 and keep the logic in its own class, so that it can move later.

## 3. Rate the route

SAP rates extensions A to D. An extension gets the level of its worst part. Definitions, ATC priorities, the older 3-tier model and sources: [references/clean-core-levels.md](references/clean-core-levels.md).

Look up each SAP object that the route needs. Do not rate from memory. The reference shows how to query SAP's published object list. An object that is not in the list has no published rating. Say so.

## 4. Prove that the exit point exists

A BAdI name that sounds right is the most common wrong answer here. Before you recommend one, get one of these:

- the object in the user's system or repository (SE18, SE24 or an ADT search)
- a current SAP Help page that names it
- an entry in SAP's published object list

Without one of them, write "candidate, not confirmed" and give the operator the search to run. Also check that the exit runs at the right moment, with the data you need, and on the app the user uses. A GUI exit may not run in the Fiori app.

## 5. Price it

Give each surviving route a cost on these lines. Use ranges and name the driver. Do not invent man-days when you have no basis for them.

- Build: objects to create, skills needed
- Upgrade: what must be retested or adapted at each release
- Run: monitoring, authorizations, who owns it in two years
- Exit: what it takes to remove it again

Always include the cost of doing nothing. Sometimes it is the cheapest route.

## Output

```
Need:        <decision or step, who, how often>
Environment: <release, edition>  assumed: <what you could not confirm>
Verdict:     <route>, clean core level <A-D | unrated>
Why not higher: <one line for each step skipped, with evidence>
Cost:        build / upgrade / run / exit
Runner-up:   <route>, choose it if <condition>
Confirm:     <exact check for the operator, with T-code>
```

For an honest no, replace `Verdict` with `No`, give the evidence, and state what would change the answer.

## Stop signs

- A Z table that stores what an IMG table already stores.
- A copy of an SAP program. It stops receiving SAP corrections on the day it is copied.
- "Temporary" custom code with no removal date and no owner.
- A requirement that exists only because the old system did it.
