# DMERS — Disaster Management and Emergency Response System

> **1st Place — Database Management System Case Study, Class Level**

DMERS (Disaster Management and Emergency Response System) is a database-driven disaster management solution designed to organize and manage information related to disaster response, rescue operations, affected individuals, shelters, volunteers, medical assistance, and relief resource distribution.

The project aims to provide a structured and reliable information management system that can support coordinated disaster response operations, improve resource visibility, and maintain consistent records across different operational modules.

## Table of Contents

- [Overview](#overview)
- [Problem Statement](#problem-statement)
- [Objectives](#objectives)
- [System Modules](#system-modules)
- [Database Design](#database-design)
- [Technology Stack](#technology-stack)
- [Project Documentation](#project-documentation)
- [Database Implementation](#database-implementation)
- [Future Development](#future-development)
- [Project Status](#project-status)
- [Author](#author)

## Overview

Disaster management involves coordinating multiple activities, including identifying affected populations, organizing rescue teams, arranging temporary shelters, distributing relief resources, and providing medical assistance.

DMERS addresses the information management aspect of these operations through a structured relational database designed to maintain interconnected records, enforce data integrity, and support efficient retrieval and management of disaster-related information.

The project was initially developed as a Database Management System case study, with a focus on database architecture, relational modeling, normalization, integrity constraints, and SQL-based implementation and validation.

## Problem Statement

Disaster response operations involve multiple stakeholders and large volumes of interconnected information. Managing these records independently or through unstructured systems can result in:

- Inconsistent or duplicated records
- Difficulty tracking victims and rescue operations
- Poor visibility into shelter capacity and availability
- Inefficient relief resource inventory management
- Challenges in coordinating volunteers and rescue teams
- Limited traceability of resource distribution and system activities

DMERS aims to address these challenges by providing a centralized and logically structured database system for managing disaster response information.

## Objectives

- Design a normalized relational database for disaster response management.
- Maintain structured records of disasters and affected individuals.
- Support coordination between rescue teams and volunteers.
- Manage shelters, their capacity, and occupancy information.
- Track relief resources and distribution activities.
- Maintain medical assistance records.
- Enforce referential integrity and database consistency.
- Support efficient querying, reporting, and information retrieval.
- Maintain audit records for system activities.

## System Modules

### 1. Disaster and Victim Management
Maintains disaster-related information and records of individuals affected by disasters.

### 2. Rescue Team and Volunteer Management
Organizes rescue teams, volunteer information, and assignment relationships to support coordinated response activities.

### 3. Shelter Management
Maintains information about temporary shelters, their capacity, availability, and accommodation records.

### 4. Resource Inventory and Relief Distribution
Tracks available relief resources, inventory balances, and resource distribution activities to support accountable resource management.

### 5. Medical Assistance
Maintains medical assistance records and information related to the healthcare needs of affected individuals.

### 6. System Administration and Audit
Supports system administration and maintains records of relevant system activities for traceability and accountability.

## Database Design

The database was designed using a structured relational modeling approach.

Key design components include:

- Requirements analysis and Software Requirements Specification (SRS)
- Entity-Relationship (ER) modeling
- Modular ER diagram design
- Relational schema mapping
- Identification of primary and foreign keys
- Relationship and cardinality analysis
- Database normalization
- Integrity constraints
- Transaction and inventory consistency considerations
- Audit logging
- SQL-based database testing and validation

The database implementation contains **37 relations**, verified through the project's database validation tests.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database management system |
| SQL | Database implementation and querying |
| ER Modeling | Conceptual database design |
| Relational Modeling | Logical database architecture |
| Normalization | Reducing redundancy and improving consistency |

## Project Documentation

The project includes documentation covering:

- Software Requirements Specification
- Functional and non-functional requirements
- Modular ER diagrams
- Relational schema
- Normalization decisions
- Database implementation
- SQL validation and testing

## Database Implementation

The database was implemented using PostgreSQL.

The implementation includes relational structures, integrity constraints, interconnected records, and validation procedures to verify the correctness and consistency of the database.

### Database Validation

Testing was performed to verify database structure and consistency, including:

- Verification of the implemented database relations
- Inventory total and batch balance consistency
- Referential integrity and database constraints
- Validation of database implementation requirements

## Future Development

DMERS is planned to evolve from a database-focused case study into a full-stack disaster management application.

Planned enhancements include:

- Web-based administrative dashboard
- Frontend interfaces for disaster and victim management
- Backend REST APIs
- Authentication and role-based access control
- Rescue team and volunteer coordination interfaces
- Shelter capacity and availability dashboard
- Interactive relief inventory and distribution management
- Reporting and analytics
- Map-based disaster visualization
- Improved validation, testing, and deployment

These features will be implemented incrementally as the project evolves.

## Project Status

- [x] Requirements analysis
- [x] SRS documentation
- [x] Modular ER modeling
- [x] Relational schema design
- [x] Database normalization
- [x] PostgreSQL implementation
- [x] Database validation and consistency testing
- [ ] Backend API development
- [ ] Frontend application development
- [ ] Full-stack integration
- [ ] Deployment

## Author

**Sarvari Khatoon**

B.Tech — Computer Science and Engineering

Database Management System Case Study Project

---

*DMERS is an academic database management project being developed further into a full-stack disaster response management application.*
