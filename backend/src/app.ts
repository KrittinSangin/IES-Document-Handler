import express from "express";

export type DatabaseCheck = () => Promise<boolean>;

export function createApp(checkDatabase: DatabaseCheck, timeoutMs = 2000) {
  const app = express();
  app.disable("x-powered-by");

  app.get("/api/health", async (_req, res) => {
    res.set("Cache-Control", "no-store");
    let timer: NodeJS.Timeout | undefined;
    try {
      const timeout = new Promise<boolean>((resolve) => {
        timer = setTimeout(() => resolve(false), timeoutMs);
      });
      if (await Promise.race([checkDatabase(), timeout])) {
        return res.status(200).json({ status: "ok", database: "connected" });
      }
    } catch {
      // Never expose database errors or connection details to clients.
    } finally {
      clearTimeout(timer);
    }
    return res.status(503).json({ status: "error", database: "disconnected" });
  });

  app.use(express.static("public"));
  return app;
}

