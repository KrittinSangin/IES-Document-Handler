# ADR-0001: Use MySQL for all application data

Status: Accepted
Date: 2026-12-27
Deciders: Architect, DevOps lead, Backend Developer
Related items: #25 (PDPA personal data control)

## Context
IES stores users, travel requests, reviews and document records. The data is strongly relational: 
 - A student creates many requests.
 - A request is reviewed in rounds by department and Center reviewers. 
 - Documents are attached to requests and shared with reviewers. 
 Several rules must always hold, e.g. 
 - A reviewer works at exactly one of a department or the Center. 
 - A returned review needs a comment
 - The return date cannot be before the departure date.

 The system holds personal data such as passport documents, so wrong or half-written records must be impossible, and personal data is kept for about one year. The files themselves are not stored in the database (see the file storage decision); only the object key is kept. The team also has previous experience with MySQL from coursework, and the same database must run on a developer machine, on staging (Docker Compose) and on the university server in production.

 Forces that matter: data integrity (foreign keys and constraints), the PDPA requirement, a simple Docker deployment, easy backup and reset, and the team's existing skills with limited development time.

The system holds personal data such as passport documents, so wrong or half-written records must be impossible, and personal data is kept for about one year. 
The files themselves are not stored in the database (see the file storage decision); only a path is kept. The team needs a database that runs the same way on a developer machine, on staging (Docker Compose) and on the university server in production.

Forces that matter: data integrity (foreign keys and constraints), the PDPA requirement, a simple Docker deployment, easy backup and reset, and tools the team can use today.

## Decision
We will use MySQL 8.0 with InnoDB as the database for all application data, run as a container in Docker Compose. The schema is in db/schema.sql. Foreign keys and CHECK constraints in the schema enforce the rules above.

## Alternatives considered
- PostgreSQL: rejected because both databases meet our needs and the team already knows MySQL, so switching would add learning time with no benefit for this data model.
- MongoDB (document database): rejected because our data is relational with many foreign keys, composite keys and cross-table rules; a document database would move that integrity checking into application code.
- SQLite: rejected because the system has several users at the same time and a separate database container on staging and production, which suits a database server better than a single file.
- Storing the PDF files inside the database: rejected because large binary files make the database slow to back up and restore; files go to object storage and only the path is stored.

## Consequences
Good:
- Foreign keys and CHECK constraints stop invalid records at the database, so a bug in the API cannot save a reviewer with both a department and a Center.
- The official MySQL image runs the same on every machine, and DBeaver can be used to inspect the data.
- Backup and reset are simple: mysqldump for backups, and recreating the container with the seed script for staging.
Bad / risks: 
- CHECK constraints are enforced only from MySQL 8.0.16, so every environment must run 8.0.16 or later. We handle this by fixing the image version (mysql:8.0) in Docker Compose.
- Some rules cannot be written as a simple constraint, for example "only a Center reviewer can grant file access". The API must check them, and tests must cover them.
- Moving to another database later would mean rewriting the schema file and some queries. We accept this because the system is small.