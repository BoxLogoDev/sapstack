# abaplint starter configs

abaplint (MIT) checks ABAP source in a git repository without an SAP system. Use it for abapGit repositories.
It does not replace ATC: it knows your code, not the SAP objects behind it.

| File | Use for | Syntax version |
|---|---|---|
| `abaplint-ecc-740.json` | ECC 6.0 on NetWeaver 7.40 SP08 or later | `v740sp08` |
| `abaplint-s4hana-2023.json` | S/4HANA 2023 on-premise, standard ABAP | `v758` |
| `abaplint-abap-cloud.json` | ABAP language version "ABAP for Cloud Development" | `Cloud` |

## Use

1. Copy one file to the repository root as `abaplint.json`.
2. Set `global.files` to the abapGit folder. Default is `/src/**/*.*`.
3. Set `syntax.version` to the real release: `v750` for ECC EhP8, `v756` for S/4HANA 2021, `v757` for 2022, `v816` for 2025.
4. Pin the CLI in `package.json` (`@abaplint/cli`) and run `npx abaplint`.

## Read the result

- `parser_error` means the statement does not exist in the configured release. Correct the version before the code.
- `unknown_types` names a missing `Z*`/`Y*` object. Add its repository under `dependencies`, do not switch the rule off.
- SAP objects are treated as unknown and are not checked. A wrong SAP table or field name passes. Run ATC and activate in DEV.
- `select_add_order_by`, `strict_sql` and the obsolete statement rules find many hits in old code. Start with the changed objects.
- The ABAP Cloud config reports forbidden statements. It does not know the release state of an SAP API. Use the ATC check for released APIs.

The configs are tested by `scripts/abaplint/verify-templates.mjs` in the sapstack repository.
