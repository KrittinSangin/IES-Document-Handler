# ADR-003: File Storage Selection

Status: Accepted
Date: 2026-12-26
Deciders: DevOps lead, Backend Developer
Related items: #25 (PDPA personal data control)

## Context
The system needs private storage for uploaded PDF documents and generated documents. Files must be accessible only to authorized users. The team has limited time and budget for maintaining infrastructure.

## Decision
We will use Cloudflare R2 for private document storage. File metadata and object keys will be stored in MySQL.
Alternatives considered
- Amazon S3: Rejected due to potential data transfer costs.
- MinIO: Rejected because self-hosting requires additional server maintenance and backup management.

## Consequences
Good:
- No direct egress fees.
- S3-compatible API.
- No storage server maintenance required.
Bad / risks:
- Storage and operation costs may increase with usage.
- Private bucket permissions must be configured correctly.
- University data storage requirements must be confirmed before production use.