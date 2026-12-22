#!/usr/bin/env node
/**
 * check-abap-snippets.mjs - parse every ABAP / CDS / BDEF code block in the markdown files.
 *
 * WHY
 *   People and agents copy these blocks into SAP systems. A block that does not parse is a defect.
 *   Parsing proves syntax only. It does not prove that a table, field, class or API exists.
 *
 * SETUP (local and CI). The parser is a separate private package, so neither the plugins
 * nor the published mcp package depend on it.
 *     npm ci --prefix scripts/abaplint --ignore-scripts
 *     node scripts/check-abap-snippets.mjs --self-test
 *     node scripts/check-abap-snippets.mjs
 *
 *   GitHub Actions step (Node 20 or later):
 *     - run: npm ci --prefix scripts/abaplint --ignore-scripts
 *     - run: node scripts/check-abap-snippets.mjs --self-test && node scripts/check-abap-snippets.mjs
 *
 *   ABAPLINT_CORE_DIR may point to another node_modules folder that holds @abaplint/core.
 *
 * USAGE
 *     node scripts/check-abap-snippets.mjs [--json] [--strict] [--self-test] [file.md ...]
 *   Without files: all markdown files known to git, plus new ones that are not ignored.
 *
 * WHAT IS CHECKED
 *   Fences tagged abap, cds, bdef, ddl, dcl or as(ddls|bdef|dcls). The kind is taken from the content.
 *     ABAP            parsed as a report. A METHOD, METHODS or section fragment is wrapped in a class first.
 *     CDS DDL         parsed as DDLS. A block of annotations only is attached to a dummy view.
 *     BDEF            parsed as BDEF.
 *     CDS DCL (role)  abaplint has no DCL parser: outline check only (braces, grant, terminators).
 *     CAP CDS         not ABAP: needs the cap marker below, then counted as skipped.
 *   Warnings (exit code 1 only with --strict): FOR ALL ENTRIES without an empty check,
 *   database access inside a loop. Blocks that show the bad pattern on purpose may keep the warning.
 *
 * MARKERS, on the last non-blank line before the fence
 *     <!-- abap-check: skip reason="why this block must not parse" -->
 *     <!-- abap-check: version=v740sp08 -->     parse with an older release (default v758)
 *     <!-- abap-check: cap -->                  SAP CAP model in a cds fence, not ABAP CDS
 *   A skip needs a reason of 15 characters or more. A skipped block that parses is an error,
 *   so an opt-out cannot outlive its reason.
 *
 * EXIT CODES  0 clean   1 findings   2 setup or usage problem
 */

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, '..');
const DEFAULT_VERSION = 'v758';
const MIN_REASON = 15;
const LANGS = /^(abap|cds|bdef|ddl|dcl|asddls|asbdef|asdcls)$/i;

function loadCore() {
  const modules = process.env.ABAPLINT_CORE_DIR
    ? resolve(process.env.ABAPLINT_CORE_DIR)
    : join(HERE, 'abaplint', 'node_modules');
  if (!existsSync(join(modules, '@abaplint', 'core'))) {
    console.error(`@abaplint/core not found in ${modules}\nRun: npm ci --prefix scripts/abaplint --ignore-scripts`);
    process.exit(2);
  }
  return createRequire(join(modules, 'x.js'))('@abaplint/core');
}

const core = loadCore();
const VERSIONS = new Set(Object.values(core.Version));

/* ---------- markdown ---------- */

export function extractBlocks(text) {
  const lines = text.split(/\r?\n/);
  const blocks = [];
  let open = null;
  let lastText = '';
  lines.forEach((line, i) => {
    // up to any indent (list items) and an optional quote prefix
    const m = /^([\s>]*)(`{3,}|~{3,})\s*([^\s`{]*)/.exec(line);
    if (open) {
      if (m && m[2][0] === open.fence[0] && m[2].length >= open.fence.length && m[3] === '') {
        blocks.push(open);
        open = null;
        lastText = '';
      } else {
        open.lines.push(line.startsWith(open.indent) ? line.slice(open.indent.length) : line.trimStart());
      }
      return;
    }
    if (m) open = { indent: m[1], fence: m[2], lang: m[3], line: i + 1, lines: [], before: lastText };
    else if (line.trim()) lastText = line.trim();
  });
  if (open) blocks.push({ ...open, unclosed: true });
  return blocks
    .filter((b) => LANGS.test(b.lang))
    .map(({ lang, line, lines: l, before, unclosed }) => ({ lang, line, code: l.join('\n'), before, unclosed }));
}

export function parseMarker(before) {
  const m = /<!--\s*abap-check:\s*(.*?)\s*-->/.exec(before ?? '');
  if (!m) return {};
  const body = m[1];
  const version = /^version=(\S+)$/.exec(body);
  if (version) return VERSIONS.has(version[1]) ? { version: version[1] } : { error: `unknown version "${version[1]}"` };
  if (body === 'cap') return { cap: true };
  const skip = /^skip\s+reason="([^"]*)"$/.exec(body);
  if (skip) {
    return skip[1].trim().length >= MIN_REASON
      ? { skip: skip[1].trim() }
      : { error: `skip reason must have at least ${MIN_REASON} characters` };
  }
  return { error: `cannot read marker "${body}"` };
}

/* ---------- classification ---------- */

const stripCds = (c) => c.replace(/\/\*[\s\S]*?\*\//g, '').replace(/(\/\/|--).*$/gm, '');

export function classify(lang, code) {
  const c = stripCds(code);
  if (/^\s*(define\s+)?role\s+\w+\s*\{/im.test(c)) return 'dcl';
  if (/^\s*(managed|unmanaged|abstract|projection|interface)\b[^.]*;/im.test(c) || /\bdefine\s+(own\s+)?(abstract\s+)?behavior\s+for\b/i.test(c)) return 'bdef';
  if (/^\s*(define|extend|annotate)\s+(root\s+|custom\s+|abstract\s+|transient\s+|table\s+|external\s+)*(view|entity|function|hierarchy|type|structure)\b/im.test(c)) return 'ddl';
  if (/^\s*@[A-Za-z<]/.test(c)) return 'annotations';
  if (/^(bdef|asbdef)$/i.test(lang)) return 'bdef';
  if (/^(dcl|asdcls)$/i.test(lang)) return 'dcl';
  return /^abap$/i.test(lang) ? 'abap' : 'ddl';
}

/* ---------- parsing ---------- */

const PARSER_RULES = ['parser_error', 'cds_parser_error', 'bdef_parser_error', 'structure'];
const WARNING_RULES = ['db_operation_in_loop'];

function lint(filename, source, version, offset = 0) {
  const conf = core.Config.getDefault(version).get();
  conf.rules = Object.fromEntries([...PARSER_RULES.slice(0, 3), ...WARNING_RULES].map((r) => [r, true]));
  const reg = new core.Registry(new core.Config(JSON.stringify(conf))).addFile(new core.MemoryFile(filename, source));
  const issues = reg.findIssues().map((i) => ({
    rule: i.getKey(),
    row: Math.max(1, i.getStart().getRow() - offset),
    message: i.getMessage(),
  }));
  return {
    errors: issues.filter((i) => PARSER_RULES.includes(i.rule)),
    warnings: issues.filter((i) => WARNING_RULES.includes(i.rule)),
  };
}

/** Every candidate is { source, offset }. The first one without errors wins, otherwise the first is reported. */
function firstClean(filename, candidates, version) {
  let first;
  for (const { source, offset } of candidates) {
    const r = lint(filename, source, version, offset);
    if (!r.errors.length) return r;
    first ??= r;
  }
  return first;
}

/** abaplint's unsecure_fae stays silent when the driver table is not declared, as in most snippets. */
function unguardedFae(code) {
  const live = code.split('\n').map((l) => (l.startsWith('*') ? '' : l.replace(/".*$/, ''))).join('\n');
  return [...live.matchAll(/\bFOR\s+ALL\s+ENTRIES\s+IN\s+@?([\w-]+)/gi)]
    .filter(([, itab]) => !new RegExp(`\\b${itab}\\s+IS\\s+(NOT\\s+)?INITIAL\\b`, 'i').test(live))
    .map((m) => ({
      rule: 'unguarded_fae',
      row: live.slice(0, m.index).split('\n').length,
      message: `FOR ALL ENTRIES IN ${m[1]} without an IS [NOT] INITIAL check: an empty table reads every row`,
    }));
}

function abapCandidates(code) {
  const start = code.replace(/^\s*(\*.*|".*)$/gm, '').trimStart();
  const direct = { source: code, offset: 0 };
  if (/^(CLASS-)?METHODS\b|^(PUBLIC|PROTECTED|PRIVATE)\s+SECTION\b/i.test(start)) {
    const section = /^(PUBLIC|PROTECTED|PRIVATE)/i.test(start) ? '' : 'PUBLIC SECTION.';
    return [{ source: `CLASS lcl DEFINITION. ${section}\n${code}\nENDCLASS.`, offset: 1 }, direct];
  }
  if (/^METHOD\b/i.test(start)) return [{ source: `CLASS lcl IMPLEMENTATION.\n${code}\nENDCLASS.`, offset: 1 }, direct];
  return [direct];
}

function annotationCandidates(code) {
  return [
    { source: `${code}\ndefine view entity ZI_X as select from zt { key f as F }`, offset: 0 },
    { source: `define view entity ZI_X as select from zt {\n${code}\nkey f as F }`, offset: 1 },
  ];
}

function outlineDcl(code) {
  const c = stripCds(code).replace(/'[^']*'/g, "''");
  const errors = [];
  const fail = (message) => errors.push({ rule: 'dcl_outline', row: 1, message });
  if ((c.match(/\{/g) ?? []).length !== (c.match(/\}/g) ?? []).length) fail('unbalanced braces');
  if ((c.match(/\(/g) ?? []).length !== (c.match(/\)/g) ?? []).length) fail('unbalanced parentheses');
  if (/^[^\S\n]*"/m.test(c) || /;\s*"/.test(c)) fail('a double quote does not start a comment in DCL, use //');
  if (!/@MappingRole\s*:\s*true/i.test(c)) fail('@MappingRole: true is missing');
  if (!/\bgrant\s+select\s+on\s+[\w/]+[^;]*;/i.test(c)) fail('no complete "grant select on ... ;" rule');
  return { errors, warnings: [] };
}

export function checkCode(lang, code, version = DEFAULT_VERSION) {
  const kind = classify(lang, code);
  switch (kind) {
    case 'dcl': return { kind, ...outlineDcl(code) };
    case 'bdef': return { kind, ...lint('zi_x.bdef.asbdef', code, version) };
    case 'ddl': return { kind, ...lint('zi_x.ddls.asddls', code, version) };
    case 'annotations': return { kind, ...firstClean('zi_x.ddls.asddls', annotationCandidates(code), version) };
    default: {
      const r = firstClean('zsnippet.prog.abap', abapCandidates(code), version);
      return { kind, errors: r.errors, warnings: [...r.warnings, ...unguardedFae(code)] };
    }
  }
}

export function checkText(file, text) {
  return extractBlocks(text).map((block) => {
    const marker = parseMarker(block.before);
    const at = (row) => block.line + row;
    const base = { file, line: block.line, lang: block.lang };
    const own = (message) => ({ rule: 'marker', line: block.line, message });
    if (block.unclosed) return { ...base, kind: 'unknown', status: 'error', errors: [own('fence is never closed')], warnings: [] };
    if (marker.error) return { ...base, kind: 'unknown', status: 'error', errors: [own(marker.error)], warnings: [] };
    if (marker.cap && !/^cds$/i.test(block.lang)) return { ...base, kind: 'unknown', status: 'error', errors: [own('the cap marker is only for cds fences')], warnings: [] };
    const r = checkCode(block.lang, block.code, marker.version);
    if (marker.cap) {
      return r.errors.length
        ? { ...base, kind: 'cap', status: 'skipped', reason: 'CAP CDS, not ABAP CDS', errors: [], warnings: [] }
        : { ...base, kind: r.kind, status: 'error', errors: [own('cap marker on a block that parses as ABAP CDS, remove the marker')], warnings: [] };
    }
    const place = (l) => l.map(({ rule, row, message }) => ({ rule, line: at(row), message }));
    const out = { ...base, kind: r.kind, errors: place(r.errors), warnings: place(r.warnings) };
    if (marker.skip) {
      return r.errors.length
        ? { ...out, status: 'skipped', reason: marker.skip, errors: [], warnings: [] }
        : { ...out, status: 'error', errors: [own('skip marker on a block that parses, remove the marker')] };
    }
    return { ...out, status: r.errors.length ? 'error' : 'ok' };
  });
}

/* ---------- self-test ---------- */

function selfTest() {
  const f = (lang, code, before = '') => `${before}\n\`\`\`${lang}\n${code}\n\`\`\`\n`;
  const one = (md) => checkText('t.md', md)[0];
  const skip = (r) => `<!-- abap-check: skip reason="${r}" -->`;
  const cap = '<!-- abap-check: cap -->';
  const view = 'define view entity ZI_A as select from zt { key f as F }';
  const cases = [
    ['valid ABAP passes', f('abap', 'DATA(x) = 1.'), 'ok'],
    ['missing period fails', f('abap', 'DATA(x) = 1'), 'error'],
    ['ellipsis fails', f('abap', "SELECT * FROM bseg WHERE bukrs = 'X' ..."), 'error'],
    ['open IF fails', f('abap', 'IF a = b.\n  c = d.'), 'error'],
    ['method fragment is wrapped', f('abap', 'METHOD a.\n  b = 1.\nENDMETHOD.'), 'ok'],
    ['broken method fragment fails', f('abap', 'METHOD a.\n  b = = 1.\nENDMETHOD.'), 'error'],
    ['METHODS fragment is wrapped', f('abap', 'METHODS a IMPORTING b TYPE i.'), 'ok'],
    ['valid CDS passes', f('cds', view), 'ok'],
    ['broken CDS fails', f('cds', view.replace('as select', 'select')), 'error'],
    ['ABAP comment in CDS fails', f('abap', `@A.b: true " no\n${view}`), 'error'],
    ['annotations are wrapped', f('cds', "@Semantics.amount.currencyCode: 'Currency'"), 'ok'],
    ['valid BDEF passes', f('abap', 'managed implementation in class zbp_a unique;\nstrict ( 2 );\ndefine behavior for ZI_A alias A\npersistent table zt\nlock master\nauthorization master ( global )\n{ create; }'), 'ok'],
    ['broken BDEF fails', f('abap', 'managed;\ndefine behavior for ZI_A\n{ creat }'), 'error'],
    ['DCL without mapping role fails', f('cds', "define role ZI_A { grant select on ZI_A where ( ) = aspect pfcg_auth( O, ACTVT = '03' ); }"), 'error'],
    ['marked CAP model is skipped', f('cds', 'namespace a.b;\nentity C { key ID : Integer; }', cap), 'skipped'],
    ['unmarked CAP model fails', f('cds', 'namespace a.b;\nentity C { key ID : Integer; }'), 'error'],
    ['broken projection in a cds fence fails', f('cds', 'entity ZI_X as projection on {{{ broken'), 'error'],
    ['broken ABAP that starts with service fails', f('abap', 'service call x = = 1.'), 'error'],
    ['cap marker on an abap fence fails', f('abap', 'service call x = = 1.', cap), 'error'],
    ['cap marker on ABAP CDS fails', f('cds', view, cap), 'error'],
    ['skip with reason works', f('abap', 'x ...', skip('shows a deliberately cut statement')), 'skipped'],
    ['skip without reason fails', f('abap', 'x ...', skip('no')), 'error'],
    ['stale skip fails', f('abap', 'x = 1.', skip('this block does parse correctly')), 'error'],
    ['new syntax fails on an old release', f('abap', 'x = VALUE t( a = 1 ).', '<!-- abap-check: version=v702 -->'), 'error'],
    ['indented fence is found', '- item\n  ```abap\n  x = = 1.\n  ```\n', 'error'],
  ];
  let failed = 0;
  for (const [name, md, want] of cases) {
    const got = one(md)?.status;
    if (got !== want) failed += 1;
    console.log(`${got === want ? 'ok  ' : 'FAIL'} ${name}${got === want ? '' : ` (want ${want}, got ${got})`}`);
  }
  const place = one('a\n\n```abap\nx = 1.\ny = = 2.\n```\n').errors[0]?.line;
  if (place !== 5) failed += 1;
  console.log(`${place === 5 ? 'ok  ' : 'FAIL'} error is reported on the markdown line`);
  const fae = 'SELECT a FROM b FOR ALL ENTRIES IN @d WHERE a = @d-a INTO TABLE @DATA(c).';
  const warn = (code) => one(f('abap', code)).warnings.some((w) => w.rule === 'unguarded_fae');
  const faeOk = warn(fae) && !warn(`IF d IS NOT INITIAL.\n${fae}\nENDIF.`);
  if (!faeOk) failed += 1;
  console.log(`${faeOk ? 'ok  ' : 'FAIL'} FOR ALL ENTRIES without an empty check warns`);
  console.log(`self-test: ${cases.length + 2 - failed}/${cases.length + 2} passed`);
  return failed ? 1 : 0;
}

/* ---------- main ---------- */

function main(argv) {
  const known = new Set(['--json', '--strict', '--self-test', '--help']);
  const bad = argv.find((a) => a.startsWith('--') && !known.has(a));
  if (bad || argv.includes('--help')) {
    console.log('usage: check-abap-snippets.mjs [--json] [--strict] [--self-test] [file.md ...]');
    return bad ? 2 : 0;
  }
  if (argv.includes('--self-test')) return selfTest();

  let files = argv.filter((a) => !a.startsWith('--')).map((a) => resolve(a));
  if (!files.length) {
    files = execFileSync('git', ['-C', ROOT, 'ls-files', '-z', '-co', '--exclude-standard', '--', '*.md'], { encoding: 'utf8' })
      .split('\0').filter(Boolean).map((p) => join(ROOT, p)).filter((p) => existsSync(p));
  }
  const missing = files.find((p) => !existsSync(p));
  if (missing) {
    console.error(`no such file: ${missing}`);
    return 2;
  }
  const blocks = files.flatMap((p) => checkText(relative(ROOT, p), readFileSync(p, 'utf8')));
  const count = (s) => blocks.filter((b) => b.status === s).length;
  const summary = {
    parser: `@abaplint/core ${core.Registry.abaplintVersion()}`,
    files: files.length,
    blocks: blocks.length,
    ok: count('ok'),
    skipped: count('skipped'),
    errors: count('error'),
    warnings: blocks.reduce((n, b) => n + b.warnings.length, 0),
  };
  if (argv.includes('--json')) {
    console.log(JSON.stringify({ summary, blocks }, null, 2));
  } else {
    for (const b of blocks) {
      for (const e of b.errors) console.log(`ERROR ${b.file}:${e.line} [${b.kind}/${e.rule}] ${e.message}`);
      for (const w of b.warnings) console.log(`WARN  ${b.file}:${w.line} [${b.kind}/${w.rule}] ${w.message}`);
      if (b.status === 'skipped') console.log(`SKIP  ${b.file}:${b.line} ${b.reason}`);
    }
    console.log(`${summary.parser}: ${summary.blocks} blocks in ${summary.files} files, ${summary.ok} ok, ${summary.skipped} skipped, ${summary.errors} errors, ${summary.warnings} warnings`);
  }
  return summary.errors || (argv.includes('--strict') && summary.warnings) ? 1 : 0;
}

process.exitCode = main(process.argv.slice(2));
