# ADR-004: Email Service Selection

Status: Accepted
Date: 2026-12-26
Deciders: DevOps lead, Backend Developer
Related items: #25 (PDPA personal data control)

## Context
The system needs to send email notifications when the status of a travel request changes. The team needs an email service that is easy to integrate and maintain.

## Decision
We will Resend for sending transactional email notifications through its API.
Alternatives considered
- Gmail SMTP: Rejected due to sending limits and account restrictions.
- Amazon SES: Rejected because it requires additional AWS configuration.

## Consequences
Good:
- Simple integration with Node.js and TypeScript.
- No need to maintain a dedicated email server.
Bad / risks:
- Email sending is subject to service limits.
- A verified domain is required for sending emails to general recipients.
- Email delivery depends on an external service.