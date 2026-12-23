/**
 * sapstack MCP T-code lookup tests
 * Starts the real server over stdio and calls check_tcode and list_tcodes_by_module
 * against the repository's own data/tcodes.yaml.
 *
 * Run: npx tsx tests/tcode-lookup.test.ts
 */

import assert from "node:assert/strict";
import * as path from "node:path";
import { after, before, test } from "node:test";
import { fileURLToPath } from "node:url";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StdioClientTransport, getDefaultEnvironment } from "@modelcontextprotocol/sdk/client/stdio.js";

const MCP_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

const client = new Client({ name: "tcode-lookup-test", version: "1.0.0" });

before(() =>
  client.connect(
    new StdioClientTransport({
      command: process.execPath,
      args: ["--import", "tsx", "server.ts"],
      cwd: MCP_DIR,
      env: { ...getDefaultEnvironment(), SAPSTACK_ROOT: path.resolve(MCP_DIR, "..") },
    })
  )
);

after(() => client.close());

async function call(name: string, args: Record<string, unknown>): Promise<any> {
  const result = await client.callTool({ name, arguments: args });
  const text = (result.content as { text: string }[])[0].text;
  assert.ok(!text.startsWith("Error:"), text);
  return JSON.parse(text);
}

test("check_tcode verifies a registered T-code", async () => {
  const result = await call("check_tcode", { tcode: "F110" });
  assert.equal(result.verified, true);
  assert.equal(result.details.code, "F110");
  assert.ok(result.details.modules.includes("FI"));
});

test("check_tcode accepts a lower-case T-code", async () => {
  const result = await call("check_tcode", { tcode: "f110" });
  assert.equal(result.verified, true);
});

test("check_tcode does not verify an unregistered T-code", async () => {
  const result = await call("check_tcode", { tcode: "ZZZ999" });
  assert.equal(result.verified, false);
  assert.equal(result.details, null);
});

test("list_tcodes_by_module returns only T-codes of that module", async () => {
  const result = await call("list_tcodes_by_module", { module: "FI" });
  assert.ok(result.tcodes.some((t: any) => t.code === "F110"));
  assert.ok(result.tcodes.every((t: any) => t.modules.includes("FI")));
});

test("a T-code shared by two modules is listed under both", async () => {
  for (const module of ["PM", "PP"]) {
    const result = await call("list_tcodes_by_module", { module });
    assert.ok(result.tcodes.some((t: any) => t.code === "CR01"), `CR01 missing from ${module}`);
  }
});

test("list_tcodes_by_module finds a module whose name is not all upper case", async () => {
  const result = await call("list_tcodes_by_module", { module: "Ariba" });
  assert.ok(result.count > 0);
});
