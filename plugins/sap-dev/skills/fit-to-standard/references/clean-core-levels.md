# Clean core levels A to D

SAP published the level concept in August 2025. It evolved from the older 3-tier extensibility model. Checked against the sources below in December 2026. SAP changes this guidance, so open the source before you quote it in a decision paper.

## The levels

| Level | What the extension uses | Examples | ATC priority in SAP's variant |
|---|---|---|---|
| A | Only released SAP APIs with a stability contract. On-stack with ABAP Cloud or key user tools, or side-by-side on SAP BTP | Released CDS view, released BAdI, custom field through the key user app | No finding |
| B | Also classic SAP APIs and technologies that are documented and generally upgrade-stable | `BAPI_PO_CREATE1`, `CL_GUI_ALV_GRID` | 3 (information) |
| C | Also SAP internal objects not meant for customer use | Internal function module or class, read access to a table that SAP does not endorse | 2 (warning) |
| D | Objects or techniques that SAP explicitly does not recommend | Modification, write access to an SAP table, implicit enhancement, object with state `noAPI` | 1 (error) |

Rules:

- **The worst part decides.** Two released APIs and one classic API make level B.
- **B is acceptable on private edition and on-premise.** C is conditional: track it and plan to replace it. D is not clean.
- **Public edition allows level A only.**
- **Wrapping does not raise the level of the wrapper.** A wrapper around a classic API is level B. The code that calls the wrapper can be level A.
- **C can move.** SAP may reclassify an internal object to B or D.

## The older 3-tier model

Many project documents still use it. Translate, do not mix.

| Tier | Meaning | Closest level |
|---|---|---|
| 1 | ABAP Cloud, released APIs only | A |
| 2 | Cloud API enablement: a custom wrapper that offers a missing API to tier 1 | Rate it by what it wraps |
| 3 | Classic ABAP | B, C or D, by what it uses |

The last column is this repo's reading. SAP publishes no one-to-one mapping. SAP says existing tier 2 wrappers do not necessarily have to be migrated.

Some material numbers tiers as key user, side-by-side and on-stack. That is a different list. Ask which one is meant.

## ATC

- Variant `ABAP_CLEAN_CORE_DEVELOPMENT` is available when ATC runs centrally on SAP's cloud platform (SAP's course now calls it SAP Business AI Platform, formerly BTP), or on S/4HANA 2025 FPS01 or later.
- On S/4HANA 2023, or 2025 before FPS01, SAP's course describes copying `ABAP_CLOUD_DEVELOPMENT_DEFAULT` and adding the checks "Usage of APIs", "Allowed Enhancement Technologies", critical statements and the search for modifications.
- SAP's object list marks variant `ABAP_CLOUD_DEVELOPMENT_3TIER` as deprecated, with `ABAP_CLEAN_CORE_DEVELOPMENT` as successor.
- The checks "Usage of APIs" and "Allowed Enhancement Technologies" need SAP Note 3565942. Classic API support needs SAP Note 3449860. Both numbers come from SAP's repository README. Read the note for your release before you plan the work.

## Look up an object

SAP publishes the ratings in the Cloudification Repository. Use the viewer, or query the files.

- Viewer: <https://sap.github.io/abap-atc-cr-cv-s4hc/>
- `src/objectReleaseInfo_PCELatest.json`: release state and successors, private edition. One file exists for each release and feature pack, such as `objectReleaseInfo_PCE2023_3.json`. SAP says these also work for on-premise. Use the file of the user's release, not the latest one.
- `src/objectReleaseInfoLatest.json`: the same for the public edition.
- `src/objectClassifications_SAP.json`: classic APIs (`classicAPI`) and not recommended objects (`noAPI`).

```bash
base=https://raw.githubusercontent.com/SAP/abap-atc-cr-cv-s4hc/main/src
curl -s $base/objectReleaseInfo_PCELatest.json |
  jq '.objectReleaseInfo[] | select(.tadirObjName=="KNA1") | {state, successors}'
curl -s $base/objectClassifications_SAP.json |
  jq '.objectClassifications[] | select(.objectKey=="BAPI_PO_CREATE1") | {state, labels}'
```

In December 2026 the first command returned `notToBeReleased` with successor `I_CUSTOMER`. The second returned `classicAPI` with labels `remote-enabled` and `transactional-consistent`.

How to read the answer:

| Answer | Reading |
|---|---|
| `released` | Level A candidate |
| `deprecated` or `notToBeReleased` with a successor | Use the successor |
| `notToBeReleased` or `deprecated` without a successor, or `notToBeReleasedStable` | Not level A, and SAP names no replacement here. Take the level from the classification file or ATC "Usage of APIs" |
| `classicAPI` | Level B |
| `noAPI` | Level D |
| In no file | No published rating. Treat it as internal (level C) until ATC says otherwise |

Function modules sit under their function group. Search `objectKey`, not `tadirObjName`.

## Sources

- [SAP News, August 2025: Extend SAP S/4HANA Cloud the right way](https://news.sap.com/2025/08/extend-sap-s4hana-cloud-right-way-clean-clear/)
- [SAP Learning: extensibility model, levels and ATC setup](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-extensibility-model-best-practices_e290f382-800e-40ef-a203-85a13115f487)
- [SAP Learning: how to make extensions clean core compliant](https://learning.sap.com/courses/sap-enterprise-architects/exploring-how-to-make-extensions-clean-core-compliant_d285a299-b152-452f-9cb4-ed3f6e382b10)
- [SAP Cloudification Repository](https://github.com/SAP/abap-atc-cr-cv-s4hc)
- [SAP white paper page: Clean core extensibility](https://www.sap.com/uk/documents/2024/09/20aece06-d87e-0010-bca6-c68f7e60039b.html) (listed, not read for this file)
