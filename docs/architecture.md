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

  BiRel_D(student, ies, "Uploads documents / sees status")
  BiRel_D(dept, ies, "Reviews and approves / sees requests")
  BiRel_D(center, ies, "Reviews, grants access / downloads package")
  BiRel_D(center, uni, "Uploads e-doc by hand / gets result")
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