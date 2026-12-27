# IES walking skeleton

Use Node.js 24, pnpm 11 and MySQL 8.0. From the backend directory:

1. Create an empty database named ies in MySQL Workbench. Select it as the default schema and run ../db/schema.sql once. Skip this step for an existing populated database.
2. Copy .env.example to .env and set DB_HOST, DB_PORT, DB_USER, DB_PASSWORD and DB_NAME. Use a dedicated account with access to ies. Do not share .env.
3. For local MySQL 8 caching_sha2_password set DB_PUBLIC_KEY_PATH to the trusted MySQL server public_key.pem (never a private key). For remote MySQL use DB_CA_PATH pointing to the trusted TLS CA and a matching hostname.
4. Run pnpm install --frozen-lockfile, then pnpm test (includes build), then pnpm start. For a build without tests use pnpm build.

Open http://localhost:3000/ or the configured PORT. The small standalone Express page checks GET /api/health on load, on retry and every 15 seconds. It can be replaced by the team’s Next.js frontend.

- 200 ok / connected after SELECT 1 succeeds in the configured database.
- 503 error / disconnected when unconfigured, offline or timed out. The page shows Service unavailable.

The probe checks connectivity only. It does not verify all tables. Unit tests use injected checks. For a live smoke test stop only a disposable test database, retry, restart the database and retry again without restarting the API. Expect 200, 503, 200.

Deploy the backend directory as the working directory. Supply environment variables separately. The ZIP does not include a running database, credentials or dependencies.
