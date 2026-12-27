# IES Test Plan

International Travel Document Management System (IES) · 261361 Software Engineering 2/2026

Tools assume a TypeScript web app and API. Confirm them when the stack is set up (#1, #2).

## 1. Who leads QA

**QA lead: ธีทัต ราษีสิทธิ์ (670610707)**

- The QA lead owns this plan, reviews acceptance criteria and checks items on staging.
- Each developer writes the tests for their own code.
- The PR reviewer checks that those tests are included.
- The Product Owner, วรรัฐ บุญเชียง, accepts finished stories.

2. TEST LEVELS

Unit (Vitest, every PR)
  Validation, checklist rules, status changes

Integration (Vitest, every PR)
  API, database, roles, file access

End-to-end (Cypress, every PR once the flow exists)
  Sign-in (mock) to approval or send-back

Smoke (Playwright, after each staging deploy)
  Home page, health check, sign-in on desktop and mobile

Acceptance (manual on staging, before Done)
  Given/When/Then, including failure cases


3. NON-FUNCTIONAL TESTS

#24 Access and PDPA (Vitest, Sprint 2)
  100% of role and URL tests pass; private files; mock data only

#32 Performance (browser DevTools, Sprint 2)
  With 20 testers on staging: 95% of pages load within 3 s;
  5 MB upload within 10 s

#33 Security (npm audit and Gitleaks, Sprint 2)
  No open high or critical findings at release

#42 Accessibility (Lighthouse and manual check, Sprint 4)
  Score 90+ on 5 main pages in Thai and English;
  requests can be submitted by keyboard only

## 4. What runs in CI (GitHub Actions)

**On every pull request:** lint, type check, unit tests, integration tests, build, secret scan and dependency scan. Cypress end-to-end tests are added once the main flow exists.

**After merge to main:** deploy to staging, then run Playwright smoke tests.

A pull request cannot merge into `main` if a required check fails or it has no approval (#1). Secret scanning starts with the first CI setup, ahead of the Sprint 2 deadline for #33.

## 5. Test data

Use made-up users, passports, visas and documents only. Keep at least two students and two departments so that access tests can check one cannot see the other's data.

## 6. Bugs

Record each bug as a GitHub issue with the `bug` label, steps to reproduce, expected result and actual result. A story with an open bug against its acceptance criteria is not Done. High or critical security bugs block a release.

## 7. Release check

Before tagging v1.0.0 or v2.0.0, all Must items for the release are Done, CI is green, the main flow passes on staging and the targets due by then are met.
