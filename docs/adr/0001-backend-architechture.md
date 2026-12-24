# ADR-002: Backend Architecture

Status: Accepted
Date: 2026-12-26
Deciders: DevOps lead, Backend Developer, Frontend Developer
Related items: #25 (PDPA personal data control)

## Context
The IES system requires a backend API to manage travel document submissions, document reviews and request statuses.
The backend must integrate with the Next.js frontend, CMU Account and existing system components. Security and privacy are important, as students must not access other students’ documents.
The backend team consists of two developers with limited development time.

## Decision
We will use Express.js with TypeScript on Node.js to develop the REST API.
Express.js provides a lightweight framework for handling API requests, while TypeScript helps reduce programming errors and maintain consistent data structures.

## Alternatives considered
- Elysia.js: Rejected because it has a smaller ecosystem and fewer community resources compared to Express.js.
- Kotlin with Spring Boot: Rejected because it may require additional learning and setup time.

## Consequences
Good:
- Simple and flexible API development.
- Large ecosystem and community support.
- TypeScript helps detect errors during development.
- Easier collaboration with the TypeScript frontend.
Bad / risks:
- Express.js does not enforce a project structure. We will agree on shared coding conventions.
- TypeScript does not validate incoming requests at runtime. We will implement input validation.
- Incorrect permission checks may expose documents. We will test access permissions for each user role.