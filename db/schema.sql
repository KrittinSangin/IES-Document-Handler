-- IES Travel Document System: MySQL 8.0 schema
-- Source: Relation Table / ER diagram (docs/architecture.md, section 4)
-- Run order matters: tables are created so every foreign key points to a table that already exists.

SET NAMES utf8mb4;

CREATE TABLE Faculty (
  FID         INT AUTO_INCREMENT PRIMARY KEY,
  FacultyName VARCHAR(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Department (
  DID            INT AUTO_INCREMENT PRIMARY KEY,
  DepartmentName VARCHAR(200) NOT NULL,
  FID            INT NOT NULL,
  CONSTRAINT fk_department_faculty FOREIGN KEY (FID) REFERENCES Faculty (FID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Center (
  CID        INT AUTO_INCREMENT PRIMARY KEY,
  CenterName VARCHAR(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Superclass of Student and Reviewer (disjoint, total). No password: login is through CMU Account.
CREATE TABLE Users (
  UID         INT AUTO_INCREMENT PRIMARY KEY,
  Email       VARCHAR(255) NOT NULL UNIQUE,
  FirstName   VARCHAR(100) NOT NULL,
  LastName    VARCHAR(100) NOT NULL,
  PhoneNumber VARCHAR(20) NULL,
  UserType    VARCHAR(10) NOT NULL,
  CreatedAt   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  VerifiedAt  TIMESTAMP NULL,
  CONSTRAINT chk_users_type CHECK (UserType IN ('student', 'reviewer'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Assumption: a student belongs to a department (confirm with the team).
CREATE TABLE Student (
  UID       INT PRIMARY KEY,
  StudentID VARCHAR(20) NOT NULL UNIQUE,
  DID       INT NOT NULL,
  CONSTRAINT fk_student_user       FOREIGN KEY (UID) REFERENCES Users (UID),
  CONSTRAINT fk_student_department FOREIGN KEY (DID) REFERENCES Department (DID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Reviewer (
  UID           INT PRIMARY KEY,
  Level         VARCHAR(10)  NOT NULL,
  Position      VARCHAR(150) NOT NULL,
  AccountStatus VARCHAR(10)  NOT NULL DEFAULT 'pending',
  ApprovedAt    TIMESTAMP NULL,
  ApprovedBy    INT NULL,   -- Center reviewer who approved the account; empty for the first one
  DID           INT NULL,   -- only when Level = 'department'
  CID           INT NULL,   -- only when Level = 'center'
  CONSTRAINT fk_reviewer_user       FOREIGN KEY (UID)        REFERENCES Users (UID),
  CONSTRAINT fk_reviewer_approvedby FOREIGN KEY (ApprovedBy) REFERENCES Reviewer (UID),
  CONSTRAINT fk_reviewer_department FOREIGN KEY (DID)        REFERENCES Department (DID),
  CONSTRAINT fk_reviewer_center     FOREIGN KEY (CID)        REFERENCES Center (CID),
  CONSTRAINT chk_reviewer_level  CHECK (Level IN ('department', 'center')),
  CONSTRAINT chk_reviewer_status CHECK (AccountStatus IN ('pending', 'active', 'suspended')),
  -- Exactly one of the two 'work at' links applies, chosen by Level
  CONSTRAINT chk_reviewer_unit CHECK (
    (Level = 'department' AND DID IS NOT NULL AND CID IS NULL) OR
    (Level = 'center'     AND CID IS NOT NULL AND DID IS NULL)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Request (
  ReqID            INT AUTO_INCREMENT PRIMARY KEY,   -- issued when the student creates the draft
  StudentUID       INT NOT NULL,
  ReqType          VARCHAR(30) NOT NULL,
  Purpose          TEXT NOT NULL,
  Country          VARCHAR(100) NOT NULL,
  City             VARCHAR(100) NOT NULL,
  DepartDate       DATE NOT NULL,
  ReturnDate       DATE NOT NULL,
  InsuranceStart   DATE NULL,
  InsuranceEnd     DATE NULL,
  HeaderNo         VARCHAR(50) NULL,                 -- filled in by the Center
  SubmitDate       TIMESTAMP NULL,                   -- student's final confirmation; empty while draft
  StatusType       VARCHAR(30) NOT NULL DEFAULT 'draft',
  StatusUpdateDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_request_student FOREIGN KEY (StudentUID) REFERENCES Student (UID),
  CONSTRAINT chk_request_type CHECK (ReqType IN
    ('Conference', 'Workshop', 'Short term Exchange', 'Co-op', 'Research', 'Study Visit')),
  CONSTRAINT chk_request_dates CHECK (ReturnDate >= DepartDate)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Document (
  DocNo      INT AUTO_INCREMENT PRIMARY KEY,
  OwnerUID   INT NOT NULL,
  DocType    VARCHAR(30)  NOT NULL,                  -- 'main' = generated main document
  Title      VARCHAR(255) NOT NULL,
  UploadDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  DocPath    VARCHAR(500) NOT NULL,                  -- storage key in the private S3/MinIO bucket
  CONSTRAINT fk_document_owner FOREIGN KEY (OwnerUID) REFERENCES Student (UID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Used_In: which documents are attached to which request (many to many)
CREATE TABLE Request_Document (
  ReqID INT NOT NULL,
  DocNo INT NOT NULL,
  PRIMARY KEY (ReqID, DocNo),
  CONSTRAINT fk_reqdoc_request  FOREIGN KEY (ReqID) REFERENCES Request (ReqID),
  CONSTRAINT fk_reqdoc_document FOREIGN KEY (DocNo) REFERENCES Document (DocNo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Review (
  ReqID       INT NOT NULL,
  ReviewerUID INT NOT NULL,
  ReviewNo    INT NOT NULL,                          -- round number (partial key)
  ReviewStatus VARCHAR(10) NOT NULL DEFAULT 'pending',
  ReviewDate  TIMESTAMP NULL,                        -- empty until the reviewer decides
  Comment     TEXT NULL,
  PRIMARY KEY (ReqID, ReviewerUID, ReviewNo),
  CONSTRAINT fk_review_request  FOREIGN KEY (ReqID)       REFERENCES Request (ReqID),
  CONSTRAINT fk_review_reviewer FOREIGN KEY (ReviewerUID) REFERENCES Reviewer (UID),
  CONSTRAINT chk_review_status CHECK (ReviewStatus IN ('pending', 'approved', 'returned')),
  -- a comment is required when the request is returned
  CONSTRAINT chk_review_comment CHECK (ReviewStatus <> 'returned' OR Comment IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Can view: which reviewer may read which document (granted by the Center only)
CREATE TABLE Can_View (
  ReviewerUID INT NOT NULL,
  DocNo       INT NOT NULL,
  GrantedBy   INT NOT NULL,                          -- must be a Center reviewer (checked in the API)
  GrantedAt   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ReviewerUID, DocNo),
  CONSTRAINT fk_canview_reviewer  FOREIGN KEY (ReviewerUID) REFERENCES Reviewer (UID),
  CONSTRAINT fk_canview_document  FOREIGN KEY (DocNo)       REFERENCES Document (DocNo),
  CONSTRAINT fk_canview_grantedby FOREIGN KEY (GrantedBy)   REFERENCES Reviewer (UID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;