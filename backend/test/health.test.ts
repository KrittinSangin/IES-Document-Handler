import assert from "node:assert/strict";
import { once } from "node:events";
import { test } from "node:test";
import { createApp, type DatabaseCheck } from "../src/app.js";

async function health(check: DatabaseCheck) {
  const server = createApp(check, 50).listen(0, "127.0.0.1");
  try {
    await once(server, "listening");
    const address = server.address();
    assert(address && typeof address !== "string");
    const response = await fetch("http://127.0.0.1:" + address.port + "/api/health");
    assert.equal(response.headers.get("cache-control"), "no-store");
    return { code: response.status, body: await response.json() };
  } finally {
    server.close();
  }
}

test("successful database check", async () => {
  assert.deepEqual(await health(async () => true), {
    code: 200, body: { status: "ok", database: "connected" }
  });
});

const failures: Record<string, DatabaseCheck> = {
  disconnected: async () => false,
  exception: async () => { throw new Error("private connection details"); },
  timeout: () => new Promise<boolean>(() => {})
};

for (const [name, check] of Object.entries(failures)) {
  test(name, { timeout: 3000 }, async () => {
    assert.deepEqual(await health(check), {
      code: 503, body: { status: "error", database: "disconnected" }
    });
  });
}
