# DMERS — Disaster Management and Emergency Response System

## Case Study & Original Work

**Project Type:** Database Design and Implementation Case Study  
**Domain:** Disaster Management and Emergency Response  
**Database:** PostgreSQL 16  
**Database Name:** `dmers_db`  
**Achievement:** First Place — Class DBMS Case Study Competition  
**Project Status:** Academic database prototype

---

## 1. Overview

The Disaster Management and Emergency Response System (DMERS) is a database-driven case study designed to organize and manage critical information involved in disaster response operations.

During a disaster, information regarding affected individuals, rescue teams, shelters, relief resources, and medical assistance must be maintained accurately and consistently. Poor data organization can lead to resource inconsistencies, inefficient coordination, and difficulty tracking response activities.

DMERS addresses these database management challenges through a structured relational database designed to represent disaster response operations, maintain data integrity, and support meaningful information retrieval.

The project focuses on the database engineering lifecycle, from requirements analysis and conceptual modeling to relational schema design, normalization, implementation, and validation using PostgreSQL.

## 2. Problem Statement

Disaster response operations involve multiple interconnected entities and activities:

- Disaster registration and lifecycle management
- Victim and affected-person records
- Rescue team coordination and volunteer assignments
- Shelter availability and occupancy management
- Resource inventory and relief distribution
- Medical assistance tracking
- User activity and audit records

A well-designed database must represent these relationships while preventing duplication, maintaining referential integrity, and ensuring that operational data remains consistent.

The objective of DMERS was to design and implement a normalized relational database capable of representing these requirements and supporting reliable data management and verification.

## 3. Project Objectives

- Analyze the functional requirements of a disaster response management system.
- Develop a structured Software Requirements Specification (SRS).
- Design conceptual and module-wise Entity Relationship Diagrams.
- Map entities and relationships into a relational schema.
- Apply normalization principles to reduce redundancy and update anomalies.
- Implement the database using PostgreSQL.
- Enforce primary keys, foreign keys, integrity constraints, and business rules.
- Develop SQL queries to retrieve and analyze operational information.
- Test database behavior through structured test cases and integrity checks.
- Document the complete design, implementation, and validation process.

## 4. Database Design

The database models the major components of disaster response through interconnected relational entities.

### Core Entities

| Entity | Purpose |
|---|---|
| Disaster | Records disaster incidents and their details |
| Victim | Maintains affected-person information |
| RescueTeam | Stores rescue team information |
| Volunteer | Maintains volunteer records |
| Shelter | Tracks shelter facilities and occupancy |
| ResourceInventory | Manages available relief resources |
| ReliefDistribution | Records resource distribution activities |
| MedicalAssistance | Tracks medical assistance provided |
| User | Represents system users |
| AuditLog | Maintains activity records |

### Relationship Modeling

The schema represents relationships between disasters, victims, rescue teams, shelters, resources, and other operational entities.

The design includes one-to-many relationships and associative modeling for relationships requiring multiple assignments, such as rescue team and volunteer coordination.

The ER models were developed both module-wise and as an integrated database design to make the system easier to understand and validate.

## 5. Normalization and Integrity

Normalization was applied to organize the data into well-structured relations and minimize unnecessary redundancy.

The database design emphasizes:

- Appropriate primary key selection
- Foreign key relationships
- Referential integrity
- Data consistency across related entities
- Validation of operational and inventory constraints
- Reduction of insertion, update, and deletion anomalies

The design decisions were documented as part of the database engineering process.

## 6. Implementation

The database was implemented using PostgreSQL 16.

The implementation includes:

- Schema creation and organization
- Relational table definitions
- Primary and foreign key constraints
- Data integrity rules
- Sample records for testing
- SQL queries for retrieval and analysis
- Validation queries and database integrity checks

The database was created and tested using the `dmers_db` database environment.

The implementation script is included in this repository to make the database design and testing process reproducible.

## 7. Testing and Validation

The implemented schema was evaluated through structured SQL testing.

Testing covered:

- Verification of the expected database relations
- Referential integrity
- Inventory and stock-batch consistency
- Shelter occupancy and lifecycle behavior
- Operational query correctness
- Constraint enforcement
- Data consistency across related tables

The recorded Phase 1 implementation audit verified all 37 relations, and 16 PostgreSQL integrity tests passed.

The testing process also included synthetic sample data and demonstration queries to validate expected database behavior.

## 8. Documentation and Deliverables

The original project documentation includes:

- IEEE-format Software Requirements Specification
- Module-wise and integrated ER diagrams
- Relational schema design
- Normalization and design decisions
- PostgreSQL implementation
- SQL testing and validation
- Formal project report
- Demonstration queries and screenshots

These artifacts are preserved as part of the repository to document the complete case study.

## 9. Scope and Limitations

DMERS is an academic database prototype focused on database design, implementation, and validation.

The database uses synthetic sample data and is not connected to real disaster response organizations or live emergency operations.

A production deployment would require additional application development, authentication and authorization, operational integrations, security hardening, and extensive real-world validation.

## 10. Outcome

DMERS demonstrates the application of relational database engineering principles to a complex real-world-inspired domain.

The project was awarded first place in the class DBMS case-study competition.

Beyond the academic outcome, the work represents a complete database engineering exercise involving requirements analysis, conceptual design, relational modeling, normalization, implementation, testing, and technical documentation.

## 11. Repository Contents

| File | Description |
|---|---|
| `about.md` | Project overview, case study, design approach, and engineering work |
| `DMERS_Report.md` | Formal project report in Markdown |
| `dmers_implementation.sql` | PostgreSQL implementation, sample data, and SQL testing |
| `design/` | Supporting design artifacts and diagrams |
| `testing/` | Test cases and validation documentation |
| `screenshots/` | Selected implementation and query evidence |

---

**DMERS — Disaster Management and Emergency Response System**

A database engineering case study built around structured design, data integrity, and operational consistency.
