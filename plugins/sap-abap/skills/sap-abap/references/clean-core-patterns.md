# Clean Core Patterns — ABAP Extensibility Guide

## Clean core levels

SAP replaced the three-tier model with four levels in August 2025. An extension gets the level of its weakest object.

| Level | What it uses | Examples | Upgrade risk |
|---|---|---|---|
| A | Released APIs and extension points | Key-user extensions, ABAP Cloud on the stack, side-by-side on SAP BTP | Lowest: release contract |
| B | Classic APIs that SAP has nominated | Documented BAPIs, BAdIs, user exits, `CL_GUI_ALV_GRID`, SAP GUI | Low: documented, no formal contract |
| C | SAP objects that are neither released nor classic API | Internal function modules and classes, read access to SAP tables | Medium: SAP may change them, check every upgrade |
| D | Objects and techniques SAP advises against | Modifications, write access to SAP tables, implicit enhancements, `noAPI` objects | High: plan the removal |

Where to look up an object: the Cloudification Repository viewer (sap.github.io/abap-atc-cr-cv-s4hc) or ADT → Properties → API State.

ATC support:

- S/4HANA 2025 FPS01 or later: variant `ABAP_CLEAN_CORE_DEVELOPMENT`. Level B gives priority 3, C priority 2, D priority 1.
- S/4HANA 2023 and 2025 before FPS01: copy `ABAP_CLOUD_DEVELOPMENT_DEFAULT` and add the checks "Usage of APIs", "Allowed SAP enhancement technologies", "Critical statements" and "Search for customer modifications".

## Decision

```
Does configuration or a standard app cover it?
  YES → configure. Stop.
  NO  ↓
Is it a field, a simple rule or a UI change on a supported object?
  YES → key-user extensibility (level A)
  NO  ↓
Does it need the same transaction (LUW) or data next to S/4HANA?
  YES → on the stack
        Released BAdI / API exists → ABAP Cloud (level A)
        Only a classic API exists  → wrap it in one Standard ABAP class (level B)
        Nothing exists             → request the API from SAP; document level C or D and an exit plan
  NO  → side-by-side on SAP BTP (level A)
```

| Route | ECC | S/4HANA on-premise / RISE | Cloud PE |
|---|---|---|---|
| Key-user extensibility | ✗ | ✓ | ✓ |
| On-stack ABAP Cloud (developer extensibility) | ✗ | ✓ from 2022 | ✓ with the three-system landscape |
| Side-by-side on BTP | ✓ through APIs | ✓ | ✓ |
| Standard ABAP on the stack | ✓ | ✓ | ✗ |

---

## Key-user extensions

- **Custom fields**: app Custom Fields. The field gets the prefix `YY1_`. Publish it to the screens, reports and APIs that need it.
- **Custom logic**: app Custom Logic. It implements a released cloud BAdI in restricted ABAP. It is code: review and test it like code.
- **Custom business object**: own small object with UI and OData service. App Custom Business Objects. Here "CBO" is this app, while in Korean projects "CBO" means any custom development. Ask which one is meant.
- Moves through the landscape with a software collection or a transport, never by typing it again in production.

---

## Side-by-side extensions on SAP BTP

Use it when the extension has its own lifecycle, own users or its own data. Runtimes: CAP (Node.js, Java) or the ABAP environment with RAP.

Do not use it when a synchronous check has to stop the S/4HANA document, or when every step needs large volumes of S/4HANA data.

```
S/4HANA business event (for example sales order created)
  → event broker on BTP
    → subscriber in CAP or ABAP
      → calls back a released API when it needs more data
```

- Look up the event name and payload on the SAP Business Accelerator Hub. Do not guess them.
- Events may arrive twice or late. The subscriber must be repeatable.
- Every S/4HANA call needs an error path: who sees the failure, who repeats it.

---

## On-stack ABAP

| Aspect | Classic ABAP | ABAP Cloud with RAP |
|---|---|---|
| Data access | SELECT and DML on tables | CDS entities, EML, released APIs |
| UI | SAP GUI, Web Dynpro | Fiori elements through a service binding |
| Transaction | `COMMIT WORK` in the program | RAP save sequence. No `COMMIT WORK` in handlers |
| Syntax check | Standard | Forbidden statements and unreleased APIs are errors |
| Cloud PE | Not available | Available |

RAP objects need explicit parts: CDS entity, behavior definition, behavior pool, service definition, service binding. Nothing is published by the behavior definition alone.

| Enhancement | What it is | Tool |
|---|---|---|
| New BAdI | Defined extension point with interface and filter | SE18 definition, SE19 implementation |
| Classic BAdI | Older type, called through `CL_EXITHANDLER` | SE18 / SE19 |
| Customer exit | `EXIT_*` function module in a project | SMOD shows it, CMOD activates it |
| User exit | Form routine in an SAP include for customers (for example in sales) | SE38 / ADT with the object key where required |
| Explicit enhancement point or section | Place in the code that SAP prepared | Enhancement mode of the editor |
| Implicit enhancement | Start or end of a routine, not prepared by SAP | Enhancement mode of the editor. Level D |

---

## Key CDS Annotations by Use Case

### Access control
```cds
// In the CDS entity. One value only.
//   #CHECK          default: warning when no access control exists
//   #MANDATORY      an access control must exist
//   #NOT_REQUIRED   no warning; an existing access control still applies
//   #NOT_ALLOWED    access control is switched off
@AccessControl.authorizationCheck: #CHECK
```

The restriction itself is a separate object, the DCL role:

```cds
@EndUserText.label: 'Access control for ZI_MyEntity'
@MappingRole: true
define role ZI_MyEntity {
  grant select on ZI_MyEntity
    where ( CompanyCode ) = aspect pfcg_auth( F_BKPF_BUK, BUKRS, ACTVT = '03' );
}
```

ABAP SQL returns fewer rows without an error when the user lacks authorization. Test with a restricted user.

### Amounts and quantities
```cds
@Semantics.amount.currencyCode: 'Currency'
```
```cds
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
```

### Search
```cds
@Search.searchable: true
```
```cds
@Search.defaultSearchElement: true
```

### Aggregation
```cds
@Aggregation.default: #SUM
```

Older views use `@DefaultAggregation: #SUM`. Follow the style of the surrounding model.

### OData
New services: service definition plus service binding. `@OData.publish: true` belongs to older CDS views with an SQL view name.

---

## Clean Core Checklist

```
□ Level (A, B, C, D) recorded for every extension, with the reason for C and D
□ No modification, no write access to SAP tables
□ Released successor used where one exists
□ Classic APIs wrapped in one place, not spread through the code
□ Access control created for every CDS entity with business data
□ ABAP Unit tests for custom logic
□ ATC clean — no Priority 1 or 2 findings
□ No hardcoded organizational values
□ Object in a transportable package, not $TMP
```
