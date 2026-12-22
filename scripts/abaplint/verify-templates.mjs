#!/usr/bin/env node
/**
 * Checks the starter configs in plugins/sap-abap/.../references/abaplint:
 * each must use only known keys, report every planted defect, and stay silent on clean code.
 *   npm ci --prefix scripts/abaplint --ignore-scripts && node scripts/abaplint/verify-templates.mjs
 */
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const modules = process.env.ABAPLINT_CORE_DIR ?? join(HERE, 'node_modules');
const { Config, MemoryFile, Registry } = createRequire(join(modules, 'x.js'))('@abaplint/core');
const DIR = join(HERE, '../../plugins/sap-abap/skills/sap-abap/references/abaplint');

const prog = (code) => ({ 'zdemo.prog.abap': `REPORT zdemo.\n${code}\n` });
const cls = (body) => ({
  'zcl_demo.clas.abap': `CLASS zcl_demo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS run RETURNING VALUE(rv_result) TYPE i.
ENDCLASS.
CLASS zcl_demo IMPLEMENTATION.
  METHOD run.
${body}
  ENDMETHOD.
ENDCLASS.
`,
});
const legacyView = {
  'zdemo.ddls.asddls': "@AbapCatalog.sqlViewName: 'ZDEMOV'\ndefine view ZDEMO as select from ztab { key f }\n",
};

const TEMPLATES = {
  'abaplint-ecc-740.json': {
    version: 'v740sp08',
    clean: prog('DATA(gv_text) = |A|.\nWRITE / gv_text.'),
    bad: [
      ['select_performance', prog('SELECT * FROM mara INTO TABLE @DATA(gt_mara).\nWRITE / lines( gt_mara ).')],
      ['modify_only_own_db_tables', prog("UPDATE mara SET mtart = 'X' WHERE matnr = 'A'.")],
      ['parser_error', prog('SELECT SINGLE FROM t000 FIELDS mandt INTO @DATA(gv_client).')],
    ],
  },
  'abaplint-s4hana-2023.json': {
    version: 'v758',
    clean: cls('    SELECT SINGLE FROM t000 FIELDS mandt WHERE mandt = @sy-mandt INTO @DATA(lv_client).\n    IF sy-subrc = 0.\n      rv_result = lv_client.\n    ENDIF.'),
    bad: [
      ['strict_sql', cls('    SELECT SINGLE mandt FROM t000 INTO @DATA(lv_client) WHERE mandt = @sy-mandt.\n    rv_result = lv_client.')],
      ['modify_only_own_db_tables', cls('    DELETE FROM bkpf WHERE bukrs = @space.\n    rv_result = sy-subrc.')],
      ['cds_legacy_view', legacyView],
    ],
  },
  'abaplint-abap-cloud.json': {
    version: 'Cloud',
    clean: cls('    rv_result = 1.'),
    bad: [
      ['parser_error', cls("    CALL TRANSACTION 'MM03'.\n    rv_result = 1.")],
      ['parser_error', cls('    WRITE / 1.\n    rv_result = 1.')],
      ['cds_legacy_view', legacyView],
    ],
  },
};

function run(raw, files) {
  const reg = new Registry(new Config(raw));
  for (const [name, code] of Object.entries(files)) reg.addFile(new MemoryFile(name, code));
  return reg.findIssues().map((i) => `${i.getKey()}: ${i.getMessage()}`);
}

let failed = 0;
const report = (ok, text) => {
  if (!ok) failed += 1;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${text}`);
};

for (const [name, { version, clean, bad }] of Object.entries(TEMPLATES)) {
  const raw = readFileSync(join(DIR, name), 'utf8');
  const conf = JSON.parse(raw);
  const defaults = Config.getDefault().get();
  const unknown = [
    ...Object.keys(conf.rules).filter((r) => !(r in defaults.rules)),
    ...Object.keys(conf.global).filter((k) => !(k in defaults.global)),
  ];
  report(!unknown.length, `${name} uses known keys ${unknown.join(', ')}`);
  const loaded = new Config(raw);
  const expected = Config.getDefault(version);
  report(
    loaded.getRelease().name === expected.getRelease().name && loaded.getLanguageVersion() === expected.getLanguageVersion(),
    `${name} loads as ${version} (${loaded.getRelease().name}/${loaded.getLanguageVersion()})`,
  );
  const noise = run(raw, clean);
  report(!noise.length, `${name} accepts clean code ${noise.join(' | ')}`);
  for (const [rule, files] of bad) {
    const found = run(raw, files);
    report(found.some((f) => f.startsWith(`${rule}:`)), `${name} flags ${rule}${found.length ? '' : ' (nothing found)'}`);
  }
}
process.exitCode = failed ? 1 : 0;
