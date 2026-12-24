# ADR-0005: Frontend Framework

Status: Accepted
Date: 2026-12-26
Deciders: Frontend Developer
Related items: #25 (PDPA personal data control)

## Context
We need a public web app where international students submit travel documents safely, and staff review them.
- Data: passports, visas and similar files. Some may reveal health, religion or ethnic origin, which PDPA treats as sensitive.
- Most important NFR: security and privacy. A student must never see another student’s data.
- Legal: Thailand’s PDPA applies. We need a privacy notice, a lawful basis, limited retention and breach handling.
- Users: non-Thai students, often on phones. The interface needs clear English and room for other languages.
- Team: a small student team with limited time and budget.
- Access: students and staff sign in before using the system, so search engine ranking matters little.

## Decision
We will build the frontend with Next.js 16 LTS and TypeScript.
- UI-only scope: Next.js handles the user interface only, with no direct database or file storage access. All sensitive decisions—login, permissions, validation and file access—stay outside the frontend.
- Same-origin routing: serve the frontend under the same web address as the API, with file uploads bypassing the Next.js server instead of passing through the frontend layer.
- Sessions: use HttpOnly, Secure, SameSite cookies with CSRF protection—no login tokens in localStorage. Staff sign in through CMU Account; we will confirm whether it supports multi-factor login.
- No shared caching of personal data: pages showing user data are rendered per request.
- Smaller attack surface: permission checks never rely on Next.js proxy (middleware). Data changes do not use Server Actions. Image optimization is off.

## Alternatives considered
- React with Vite: produces only static files, so there is less to secure. Rejected because we would have to assemble routing, layouts and server rendering ourselves.
- Angular: structured and TypeScript-based. Rejected because we assume it takes the team longer to learn.
- Vue with Vite: also a sound option. Rejected because we assume the team is closer to React.

## Consequences
Good:
- Routing, layouts and server rendering are built in.
- Security enforcement stays centralized outside the UI layer.
- TypeScript catches many mistakes before release, and API types can be generated from an OpenAPI description.
Bad / risks, and how we handle them:
- A Node.js server to secure: run supported versions, limit its network access and give it no database or storage credentials.
- Security flaws in Next.js: there were several advisories on 15 December 2026, some rated High. Use the latest patched release 16.5.2 or later, turn on Dependabot and watch the advisories page.
- Server and browser code can be confused: keep secrets in server-only code and review this in every PR.
- One user’s data cached for another: disable caching for personal data and test with two student accounts.
- Cross-site scripting could act as the user: avoid raw HTML, set a Content Security Policy and review dependencies.
- PDPA duties remain: no framework provides compliance. A data breach may need reporting to the regulator within 72 hours, so we name who does it.
- Sensitive data and hosting abroad: confirm with the university’s data protection officer about explicit consent and cross-border transfer before launch.
