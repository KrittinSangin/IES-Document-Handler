# Architecture

Last updated: 2026-12-27 | Version: draft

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
    Container(proxy, "Reverse proxy", "Nginx", "One web address for the web app and the API")
    Container(web, "Web app", "Next.js (TypeScript)", "Pages for students and reviewers")
    Container(api, "API server", "Express.js (TypeScript)", "Business rules, roles, request status flow, PDF package generation")
    ContainerDb(db, "Database", "MySQL 8.0 (InnoDB)", "Users, requests, reviews, document records")
    ContainerDb(files, "File storage", "Cloudflare R2", "Uploaded and generated PDFs (private bucket)")
  }

  System_Ext(cmu, "CMU Account", "OpenID Connect login")
  System_Ext(mail, "Email service", "Status emails")
  System_Ext(uni, "University e-doc", "Approves requests")

  Rel(student, proxy, "Uses", "HTTPS")
  Rel(dept, proxy, "Uses", "HTTPS")
  Rel(center, proxy, "Uses", "HTTPS")
  Rel(proxy, web, "Serves pages", "HTTP")
  Rel(proxy, api, "Forwards API calls", "HTTP")
  Rel(web, api, "Calls", "REST (JSON)")
  Rel(api, db, "Reads and writes records", "SQL")
  Rel(api, files, "Stores and streams PDFs", "HTTPS (S3 API)")
  Rel(api, cmu, "Redirects to login, verifies token", "HTTPS")
  Rel(api, mail, "Sends status emails", "HTTPS API")
  Rel(center, uni, "Uploads package by hand", "Manual")
```

| Container | Technology | Responsibility | Runs on |
|---|---|---|---|
| Reverse proxy | Nginx | Puts the web app and the API under one web address and handles HTTPS | Docker container; staging machine, then university server |
| Web app | Next.js (TypeScript) | Screens for students and reviewers; no direct access to the database or files | Docker container; staging machine, then university server |
| API server | Express.js (TypeScript) | REST API, login with CMU Account, role checks, status flow, audit; also builds the main document and the merged PDF package as a background job | Docker container; staging machine, then university server |
| Database | MySQL 8.0 (InnoDB) | Users, requests, reviews, document records | Docker container; staging machine, then university server |
| File storage | Cloudflare R2 | Private PDF storage; only the object key is kept in MySQL | Cloud bucket (not a container) |

## 3. Deployment

| Deployment question | Our answer |
|---|---|
| Where does staging run? | On a team-managed machine (host to be named) using Docker Compose. One `docker-compose.yml` in the repo starts the reverse proxy, web app, API server and database. Files are stored in the Cloudflare R2 bucket. |
| Where will production run for Release 2? | On the university server, using the same Docker images and Compose setup as staging. Access to be confirmed with the client. |
| How does a merge to main reach staging? | GitHub Actions workflow `.github/workflows/ci.yml`: on every pull request it builds, lints and tests; on merge to main it deploys to staging by connecting over SSH and running `docker compose pull` and `docker compose up -d`. |
| Where are secrets and config kept? | In a `.env` file on the server, listed in `.gitignore` and never committed. It holds the database password, the R2 access keys and the email service API key. The repo holds only `.env.example` with fake values. The deploy SSH key and server address are stored as GitHub Actions secrets. |
| How is the database backed up or reset? | A nightly `mysqldump` of the database, keeping the last 7 backups. The R2 bucket is synced on a schedule to a second location (method confirmed by the DevOps lead). Staging is reset with `docker compose down -v` and a seed script that loads synthetic data. |

## 4. Data model

```mermaid
erDiagram
  USERS ||--o| STUDENT : "is a"
  USERS ||--o| REVIEWER : "is a"
  FACULTY ||--o{ DEPARTMENT : has
  DEPARTMENT ||--o{ STUDENT : "belongs to"
  DEPARTMENT |o--o{ REVIEWER : "works at"
  CENTER |o--o{ REVIEWER : "works at"
  REVIEWER |o--o{ REVIEWER : "approves account"
  STUDENT ||--o{ REQUEST : creates
  STUDENT ||--o{ DOCUMENT : owns
  REQUEST ||--o{ REQUEST_DOCUMENT : "uses"
  DOCUMENT ||--o{ REQUEST_DOCUMENT : "used in"
  REQUEST ||--o{ REVIEW : "gets"
  REVIEWER ||--o{ REVIEW : "writes"
  REVIEWER ||--o{ CAN_VIEW : "may view"
  DOCUMENT ||--o{ CAN_VIEW : "viewable by"
  REVIEWER |o--o{ CAN_VIEW : "grants"

  USERS {
    int UID PK
    string Email UK "CMU Account email"
    string FirstName
    string LastName
    string PhoneNumber "optional"
    string UserType "student or reviewer"
    timestamp CreatedAt
    timestamp VerifiedAt "optional"
  }
  STUDENT {
    int UID PK, FK
    string StudentID UK
    int DID FK
  }
  REVIEWER {
    int UID PK, FK
    string Level "department or center"
    string Position
    string AccountStatus "pending, active, suspended"
    timestamp ApprovedAt
    int ApprovedBy FK "Center reviewer"
    int DID FK "only if Level = department"
    int CID FK "only if Level = center"
  }
  FACULTY {
    int FID PK
    string FacultyName
  }
  DEPARTMENT {
    int DID PK
    string DepartmentName
    int FID FK
  }
  CENTER {
    int CID PK
    string CenterName
  }
  REQUEST {
    int ReqID PK
    int StudentUID FK
    string ReqType
    text Purpose
    string Country
    string City
    date DepartDate
    date ReturnDate
    date InsuranceStart
    date InsuranceEnd
    string HeaderNo "set by the Center"
    timestamp SubmitDate "empty while draft"
    string StatusType
    timestamp StatusUpdateDate
  }
  DOCUMENT {
    int DocNo PK
    int OwnerUID FK
    string DocType
    string Title
    timestamp UploadDate
    string DocPath "object key in R2"
  }
  REQUEST_DOCUMENT {
    int ReqID PK, FK
    int DocNo PK, FK
  }
  REVIEW {
    int ReqID PK, FK
    int ReviewerUID PK, FK
    int ReviewNo PK "round number"
    string ReviewStatus "pending, approved, returned"
    timestamp ReviewDate
    text Comment "required when returned"
  }
  CAN_VIEW {
    int ReviewerUID PK, FK
    int DocNo PK, FK
    int GrantedBy FK "Center reviewer"
    timestamp GrantedAt
  }
```

A reviewer has exactly one of DID or CID, matching Level.

- Schema file: [db/schema.sql](https://github.com/KrittinSangin/IES-Document-Handler/blob/srds-part2/db/schema.sql)
- API: [docs/api/openapi.yaml](https://github.com/KrittinSangin/IES-Document-Handler/blob/srds-part2/docs/api/openapi.yaml)
- Figma: https://www.figma.com/board/8QPIMk2Wb2iJauc58uIXBY/SE-s-Design?node-id=0-1

## 5. Decisions

See docs/adr/ (one ADR per decision).

- ADR-0001: Backend architecture (Express.js with TypeScript)
- ADR-0002: MySQL with InnoDB
- ADR-0003: File storage (Cloudflare R2)
- ADR-0004: Email service (Resend)
- ADR-0005: Frontend framework (Next.js)