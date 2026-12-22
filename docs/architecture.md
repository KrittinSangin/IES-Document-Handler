# Architecture
Last updated: 2026-12-22 | Version: <commit or tag>

## 1. System context (C4 level 1)

```mermaid
C4Context
  title System context: IES Travel Document System

  Person(student, "Student", "Uploads documents, submits travel requests")
  Person(dept, "Department reviewer", "Reviews, approves or returns requests")
  Person(center, "International Center reviewer", "Final check, sets header number, sends package")

  System(ies, "IES – Travel Document System", "Collects, tracks and reviews travel documents")

  System_Ext(cmu, "CMU Account", "Signs users in")
  System_Ext(mail, "Email service", "Sends status notifications")
  System_Ext(uni, "University e-doc", "Approves the travel request")

  Rel(student, ies, "Uploads documents, submits requests")
  Rel(ies, student, "Shows status and returned comments")
  Rel(dept, ies, "Reviews, approves or returns")
  Rel(ies, dept, "Shows requests to review")
  Rel(center, ies, "Reviews, sets header number, grants file access")
  Rel(ies, center, "Shows requests and e-doc package")
  Rel(center, ies, "Records e-doc result")
  Rel(center, uni, "Uploads e-document by hand")
  Rel(uni, center, "Returns approval result")
  Rel(ies, cmu, "Authenticates all users via OpenID Connect")
  Rel(ies, mail, "Sends status emails via")
  Rel(mail, student, "Delivers status notification")
```

| Element | Type | Description |
|---|---|---|