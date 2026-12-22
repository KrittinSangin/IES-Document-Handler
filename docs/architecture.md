# Architecture

Last updated: 2026-12-22 | Version: draft

## 1. System context (C4 level 1)

```mermaid
C4Context
  title System context: IES Travel Document System
  UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")

  Person(student, "Student", "Uploads documents, submits travel requests")
  Person(dept, "Department reviewer", "Reviews, approves or returns requests")
  Person(center, "International Center reviewer", "Final check, sets header number, sends package")

  System_Ext(mail, "Email service", "Sends status notifications")
  System(ies, "IES – Travel Document System", "Collects, tracks and reviews travel documents")
  System_Ext(uni, "University e-doc", "Approves the travel request")

  System_Ext(cmu, "CMU Account", "Signs users in")

  BiRel(student, ies, "Uploads documents / sees status")
  BiRel(dept, ies, "Reviews and approves / sees requests")
  BiRel(center, ies, "Reviews, grants access / downloads package")
  BiRel(center, uni, "Uploads e-doc by hand / gets result")
  Rel_L(ies, mail, "Sends status emails")
  Rel_U(mail, student, "Delivers notification")
  Rel_D(ies, cmu, "Authenticates users via OpenID Connect")
```

| Element | Type | Description |
|---|---|---|
| Student | Person | Outbound-travel student who uploads documents, submits a request and tracks its status. |
| Department reviewer | Person | Department staff who review requests from their own department and approve or return them. |
| International Center reviewer | Person | Center staff who do the final check, set the header number, grant file access and send the package to the university. |
| IES – Travel Document System | System | The system being built; it collects documents, runs the review flow and generates the main document. |
| CMU Account | External system | University login service that signs every user in through OpenID Connect. |
| Email service | External system | Sends status notification emails to users. |
| University e-doc | External system | University system that approves the travel request; the Center submits to it by hand. |

## 2. Containers (C4 level 2)

```mermaid
C4Container
  title Containers: IES Travel Document System
  UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")

  Person(student, "Student")
  Person(dept, "Department reviewer")
  Person(center, "International Center reviewer")

  System_Boundary(b, "IES – Travel Document System") {
    Container(web, "Web app", "Next.js", "Pages for students and reviewers")
    Container(api, "API server", "Express / Elysia / Kotlin (TBD)", "Business rules, roles, request status flow")
    Container(gen, "E-doc generator", "Background job (TBD)", "Builds the main document and merged package PDF")
    ContainerDb(db, "Database", "MySQL", "Users, requests, reviews, document records")
    ContainerDb(files, "File storage", "S3 / MinIO / R2 (TBD)", "Uploaded and generated PDFs")
  }

  System_Ext(cmu, "CMU Account", "OpenID Connect login")
  System_Ext(mail, "Email service", "Status emails")
  System_Ext(uni, "University e-doc", "Approves requests")

  Rel(student, web, "Uses", "HTTPS")
  Rel(dept, web, "Uses", "HTTPS")
  Rel(center, web, "Uses", "HTTPS")
  Rel(web, api, "Calls", "HTTPS/JSON (REST)")
  Rel(web, cmu, "Redirects to login", "HTTPS")
  Rel(api, cmu, "Verifies login token", "HTTPS")
  Rel(api, db, "Reads and writes records", "SQL")
  Rel(api, files, "Stores and streams PDFs", "HTTPS")
  Rel(api, gen, "Starts job, gets result", "Queue / call")
  Rel(gen, db, "Reads data, updates status", "SQL")
  Rel(gen, files, "Reads files, saves main PDF", "HTTPS")
  Rel(api, mail, "Sends status emails", "SMTP / API")
  Rel(center, uni, "Uploads package by hand", "Manual")
```

| Container | Technology | Responsibility | Runs on |
|---|---|---|---|
| Web app | Next.js | Screens for students and reviewers; redirects to CMU login | Docker container; staging machine, then university server |
| API server | Express / Elysia / Kotlin (TBD) | REST API, role checks, status flow, audit | Docker container; staging machine, then university server |
| E-doc generator | TBD (separate container or module of the API server) | Builds the main document and merged PDF package | Docker container; staging machine, then university server |
| Database | MySQL | Users, requests, reviews, document records | Docker container; staging machine, then university server |
| File storage | S3 / MinIO / R2 (TBD) | Private PDF storage; only a path is kept in SQL | Docker container (MinIO) or cloud bucket; staging, then university server |

## 3. Deployment

| Deployment question | Our answer |
|---|---|
| Where does staging run? | On a team-managed machine (host to be named) using Docker Compose. One `docker-compose.yml` in the repo starts the web app, API server, database and file storage together. |
| Where will production run for Release 2? | On the university server, using the same Docker images and Compose setup as staging. Access to be confirmed with the client. |
| How does a merge to main reach staging? | GitHub Actions workflow `.github/workflows/ci.yml`: on every pull request it builds, lints and tests; on merge to main it deploys to staging by connecting over SSH and running `docker compose pull` and `docker compose up -d`. |
| Where are secrets and config kept? | In a `.env` file on the server, listed in `.gitignore` and never committed. The repo holds only `.env.example` with fake values. The deploy SSH key and server address are stored as GitHub Actions secrets. |
| How is the database backed up or reset? | A nightly `mysqldump` of the database and a copy of the file storage folder, keeping the last 7 backups. Staging is reset with `docker compose down -v` and a seed script that loads synthetic data. |

## 4. Data model

To be added: Mermaid erDiagram of the database (see the relational tables).

Schema file: to be added. API: to be added. Figma: to be added.

## 5. Decisions

See docs/adr/ (one ADR per decision).