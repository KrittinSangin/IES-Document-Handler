# IES-Document-Handler

International Travel Document Management System (IES) — CMU CPE 261361 Software Engineering (Group `se05`).

- **Staging URL:** http://se05.cpecmu.com/
- **Health Check:** http://se05.cpecmu.com/api/health

## Project Structure

```text
IES-Document-Handler/
├── .github/workflows/
│   ├── ci.yml                 # PR & branch CI: lint, build, test (Node 24, pnpm 11)
│   └── docker-publish.yml     # Build & push backend image to Docker Hub on main / tags v*.*.*
├── backend/                   # Express.js + TypeScript API & walking skeleton status page
├── db/schema.sql              # MySQL 8.0 database schema (11 tables)
├── docs/                      # Architecture, ADRs, OpenAPI spec, Definition of Done
├── docker-compose.yml         # Staging stack (MySQL 8.0 + backend, isolated per PROJECT_NAME)
└── .env.example               # Template for staging environment variables
```

## Local Backend Development

Requires **Node.js 24** and **pnpm 11** (see `backend/README.md` for local MySQL setup):

```bash
cd backend
pnpm install --frozen-lockfile
pnpm lint
pnpm build
pnpm test
pnpm start
```

## Deploying to Staging (Course Server — Group `se05`)

1. Ensure GitHub Repository Secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` are set so `.github/workflows/docker-publish.yml` pushes `<DOCKERHUB_USERNAME>/ies-backend:latest` on merges to `main` (or `v*.*.*` tags).
2. SSH into the staging server (requires CMU network or CMU VPN) and clone/pull this repository.
3. Create `.env` from `.env.example` and fill in `BACKEND_IMAGE_NAME`, `DB_PASSWORD`, and `MYSQL_ROOT_PASSWORD` (do **not** commit `.env`):
   ```bash
   cp .env.example .env
   ```
4. Pull the latest image and start the stack:
   ```bash
   docker compose pull
   docker compose up -d --force-recreate
   ```
5. Verify staging health:
   - Open `http://se05.cpecmu.com/` and `http://se05.cpecmu.com/api/health` → expect HTTP `200` with `{"status":"ok","database":"connected"}`.
   - Smoke-test DB failure recovery:
     ```bash
     docker compose stop db
     # Refresh / or click "Check again" → expect HTTP 503 and "Service unavailable"
     docker compose start db
     # Click "Check again" → expect HTTP 200 without restarting backend
     ```
