# Software Requirements Specification (SRS)

## Bar/Club/Nightclub Management System

**Version:** 1.0
**Date:** 2025-11-19
**Status:** DRAFT

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Overall Description](#2-overall-description)
3. [System Features and Requirements](#3-system-features-and-requirements)
4. [External Interface Requirements](#4-external-interface-requirements)
5. [Non-Functional Requirements](#5-non-functional-requirements)
6. [Other Requirements](#6-other-requirements)

---

## 1. Introduction

### 1.1 Purpose
This document specifies the software requirements for an enterprise-grade Bar/Club/Nightclub Management System. The system provides point-of-sale (POS), inventory management, financial tracking, and performance analytics for hospitality businesses.

### 1.2 Scope
The system will:
- Manage orders from waiters and direct bar/till sales
- Track inventory from store to bars/tills
- Monitor financial transactions and cash-ups
- Provide real-time analytics to owners
- Support offline operations with automatic synchronization
- Detect and alert on suspicious activities (theft detection)
- Support multi-branch operations

### 1.3 Definitions and Acronyms

| Term | Definition |
|------|------------|
| POS | Point of Sale |
| SRS | Software Requirements Specification |
| API | Application Programming Interface |
| JWT | JSON Web Token |
| REST | Representational State Transfer |
| UI/UX | User Interface / User Experience |
| CRUD | Create, Read, Update, Delete |
| DRF | Django REST Framework |

### 1.4 References
- System Architecture Document
- AGENT_ARCHITECTURE.md
- WATERFALL_METHODOLOGY.md

### 1.5 Overview
This SRS describes the functional and non-functional requirements for all system components including backend APIs, frontend applications, database, and infrastructure.

---

## 2. Overall Description

### 2.1 Product Perspective
The system is a new, self-contained product consisting of:
- Backend: Django REST API with WebSocket support
- Frontend: Flutter applications (POS, Manager, Owner Dashboard)
- Database: PostgreSQL
- Cache/Queue: Redis
- Background Jobs: Celery

### 2.2 Product Functions
Major functions include:
- Order Management (Waiter and Bar/Till direct orders)
- Inventory Management (Stock tracking, transfers, requests)
- Financial Management (Cash-ups, expenses, receipts)
- Performance Analytics (Waiter, bar, product analytics)
- Real-time Dashboard (Live sales, alerts)
- Offline Mode (Local storage with automatic sync)
- Theft Detection (Suspicious activity monitoring)
- Multi-Branch Management (Centralized control)

### 2.3 User Classes and Characteristics

| User Role | Description | Technical Expertise | Frequency of Use |
|-----------|-------------|---------------------|------------------|
| Owner | Business owner, monitors all operations | Low | Daily |
| Manager | Manages daily operations, approves requests | Medium | Daily |
| Waiter | Takes customer orders | Low | Daily |
| Cashier | Processes payments | Low | Daily |
| Storeman | Manages inventory | Low | Daily |
| Administrator | System configuration and maintenance | High | Weekly |

### 2.4 Operating Environment
- **Backend:** Linux server (Ubuntu 22.04+)
- **Database:** PostgreSQL 14+
- **POS:** Android tablets (Android 10+) or iPad (iOS 14+)
- **Manager/Owner Apps:** Android/iOS smartphones and tablets
- **Network:** Internet connectivity required for sync; offline mode available

### 2.5 Design and Implementation Constraints
- Backend must be developed in Python using Django framework
- Frontend must be developed using Flutter
- Database must be PostgreSQL
- Must support offline operation for minimum 24 hours
- Real-time updates must have latency < 2 seconds
- System must comply with data protection regulations

### 2.6 Assumptions and Dependencies
- Users have basic smartphone/tablet literacy
- Stable internet connection available most of the time
- Thermal printers available for receipt printing
- Sufficient local storage on POS devices (minimum 8GB)

---

## 3. System Features and Requirements

### 3.1 Account Structure

#### 3.1.1 Store Management
**Priority:** High

**Description:**
The system must support multiple stores (branches), each with independent operations but centralized reporting.

**Functional Requirements:**
- FR-3.1.1-1: System shall allow creation of store accounts
- FR-3.1.1-2: Each store shall have a unique identifier
- FR-3.1.1-3: Store shall have profile information (name, address, contact)
- FR-3.1.1-4: System shall support multiple stores under one owner account

#### 3.1.2 Bar/Till Management
**Priority:** High

**Description:**
Each store can have multiple bars or tills (point-of-sale terminals).

**Functional Requirements:**
- FR-3.1.2-1: System shall allow creation of bars/tills within a store
- FR-3.1.2-2: Each bar/till shall have a unique identifier and name
- FR-3.1.2-3: Bar/till can operate in two modes:
  - Waiter-assisted (orders placed by waiters)
  - Direct customer (orders placed directly at till)
- FR-3.1.2-4: System shall track all transactions by bar/till
- FR-3.1.2-5: System shall maintain opening/closing times for each bar/till

#### 3.1.3 User Management
**Priority:** High

**Description:**
System must support multiple user roles with different permissions.

**Functional Requirements:**
- FR-3.1.3-1: System shall support the following roles:
  - Owner
  - Manager
  - Waiter
  - Cashier
  - Storeman
- FR-3.1.3-2: Each user shall be assigned to one or more bars/tills
- FR-3.1.3-3: System shall authenticate users using username/password
- FR-3.1.3-4: Owners shall have access to all stores and branches
- FR-3.1.3-5: Managers shall have access to assigned stores
- FR-3.1.3-6: Waiters/Cashiers/Storemen shall have access to assigned bars/tills

---

### 3.2 Order Management

#### 3.2.1 Order Creation
**Priority:** High

**Description:**
System must allow order creation by waiters and direct at bars/tills.

**Functional Requirements:**
- FR-3.2.1-1: Waiter shall be able to create an order
- FR-3.2.1-2: Bar/till shall be able to create direct customer order (no waiter)
- FR-3.2.1-3: Order shall include:
  - Order number (auto-generated)
  - Timestamp
  - Bar/till identifier
  - Waiter identifier (if applicable)
  - List of items with quantities
  - Total amount
- FR-3.2.1-4: System shall validate stock availability before confirming order
- FR-3.2.1-5: System shall automatically deduct stock upon order confirmation
- FR-3.2.1-6: Order shall support modifiers (e.g., "no ice", "extra lime")

#### 3.2.2 Order Modification
**Priority:** Medium

**Description:**
System must allow modification of orders before payment.

**Functional Requirements:**
- FR-3.2.2-1: User shall be able to add items to unpaid order
- FR-3.2.2-2: User shall be able to remove items from unpaid order
- FR-3.2.2-3: User shall be able to update item quantities
- FR-3.2.2-4: System shall log all order modifications in audit log
- FR-3.2.2-5: Manager approval required for modifications after payment

#### 3.2.3 Order Payment
**Priority:** High

**Description:**
System must process payments and generate receipts.

**Functional Requirements:**
- FR-3.2.3-1: System shall support payment methods:
  - Cash
  - Mobile Money (e.g., M-Pesa)
  - Card (optional)
- FR-3.2.3-2: System shall calculate change for cash payments
- FR-3.2.3-3: System shall generate digital receipt
- FR-3.2.3-4: System shall print receipt on thermal printer
- FR-3.2.3-5: Receipt shall include:
  - Store name and address
  - Order number
  - Date and time
  - Items and prices
  - Total amount
  - Payment method
  - Waiter name (if applicable)

#### 3.2.4 Order Cancellation/Void
**Priority:** Medium

**Description:**
System must allow order cancellation with proper authorization.

**Functional Requirements:**
- FR-3.2.4-1: Manager approval required for order cancellation
- FR-3.2.4-2: Reason must be provided for cancellation
- FR-3.2.4-3: System shall restore stock for cancelled orders
- FR-3.2.4-4: All cancellations logged in audit log
- FR-3.2.4-5: System shall flag excessive cancellations for review

---

### 3.3 Inventory Management

#### 3.3.1 Stock Receiving
**Priority:** High

**Description:**
Store must be able to receive stock from suppliers.

**Functional Requirements:**
- FR-3.3.1-1: Storeman shall be able to record stock receipt
- FR-3.3.1-2: Stock receipt shall include:
  - Supplier name
  - Receipt date
  - Items and quantities
  - Unit cost (optional)
  - Total cost
- FR-3.3.1-3: System shall update store inventory upon receipt
- FR-3.3.1-4: System shall support barcode scanning for stock items

#### 3.3.2 Stock Issuance to Bars/Tills
**Priority:** High

**Description:**
Store must be able to issue stock to bars/tills.

**Functional Requirements:**
- FR-3.3.2-1: Storeman shall be able to issue stock to bars/tills
- FR-3.3.2-2: Stock issuance shall include:
  - Bar/till identifier
  - Issue date and time
  - Items and quantities
  - Issued by (user)
- FR-3.3.2-3: System shall deduct from store inventory
- FR-3.3.2-4: System shall add to bar/till inventory
- FR-3.3.2-5: System shall track variance between issued and received quantities

#### 3.3.3 Stock Requests
**Priority:** Medium

**Description:**
Bars/tills can request stock from store.

**Functional Requirements:**
- FR-3.3.3-1: Bar/till staff shall be able to create stock request
- FR-3.3.3-2: Request shall include items and quantities
- FR-3.3.3-3: Manager shall be able to approve or reject request
- FR-3.3.3-4: Upon approval, system shall create stock issuance
- FR-3.3.3-5: System shall notify requester of approval/rejection

#### 3.3.4 Stock Adjustments
**Priority:** Medium

**Description:**
System must allow stock adjustments for wastage, breakage, returns.

**Functional Requirements:**
- FR-3.3.4-1: Manager shall be able to record stock adjustments
- FR-3.3.4-2: Adjustment types:
  - Wastage
  - Breakage
  - Return to store
  - Expired
  - Theft
- FR-3.3.4-3: Reason must be provided for all adjustments
- FR-3.3.4-4: System shall update inventory accordingly
- FR-3.3.4-5: All adjustments logged in audit log

#### 3.3.5 Stock Alerts
**Priority:** Medium

**Description:**
System must alert when stock levels are low.

**Functional Requirements:**
- FR-3.3.5-1: Each item shall have minimum stock level threshold
- FR-3.3.5-2: System shall alert when stock below threshold
- FR-3.3.5-3: Alerts sent to manager and storeman
- FR-3.3.5-4: System shall suggest reorder quantities
- FR-3.3.5-5: Alerts shall be visible on dashboard

#### 3.3.6 Stock Reports
**Priority:** Medium

**Description:**
System must generate stock reports.

**Functional Requirements:**
- FR-3.3.6-1: System shall generate current stock report
- FR-3.3.6-2: System shall generate stock movement report
- FR-3.3.6-3: System shall generate variance report
- FR-3.3.6-4: Reports shall be exportable to PDF/Excel
- FR-3.3.6-5: Reports shall be filterable by date range, bar/till, item

---

### 3.4 Financial Management

#### 3.4.1 Cash-Up
**Priority:** High

**Description:**
System must support daily cash reconciliation.

**Functional Requirements:**
- FR-3.4.1-1: Manager shall perform daily cash-up for each bar/till
- FR-3.4.1-2: Cash-up shall include:
  - Expected cash (from system)
  - Actual cash counted
  - Variance (over/short)
  - Mobile money transactions
  - Card transactions (if applicable)
- FR-3.4.1-3: System shall flag variances above threshold
- FR-3.4.1-4: Manager must provide reason for variance
- FR-3.4.1-5: All cash-ups logged in audit log

#### 3.4.2 Expense Tracking
**Priority:** Medium

**Description:**
System must track business expenses.

**Functional Requirements:**
- FR-3.4.2-1: Manager shall be able to record expenses
- FR-3.4.2-2: Expense shall include:
  - Date
  - Category (utilities, supplies, wages, etc.)
  - Amount
  - Description
  - Receipt (optional photo)
- FR-3.4.2-3: Manager approval required for expenses above threshold
- FR-3.4.2-4: System shall categorize expenses for reporting

#### 3.4.3 Financial Reports
**Priority:** High

**Description:**
System must generate financial reports.

**Functional Requirements:**
- FR-3.4.3-1: System shall generate daily sales report
- FR-3.4.3-2: System shall generate profit & loss report
- FR-3.4.3-3: System shall generate cash flow report
- FR-3.4.3-4: Reports shall be exportable to PDF/Excel
- FR-3.4.3-5: Reports shall be filterable by date range, store, bar/till

#### 3.4.4 Digital Receipts
**Priority:** Medium

**Description:**
System must store and retrieve digital receipts.

**Functional Requirements:**
- FR-3.4.4-1: System shall store all receipts digitally
- FR-3.4.4-2: Receipts shall be searchable by order number, date, amount
- FR-3.4.4-3: System shall allow reprint of receipts
- FR-3.4.4-4: Receipts shall be exportable

---

### 3.5 Performance Analytics

#### 3.5.1 Waiter Performance
**Priority:** Medium

**Description:**
System must track waiter performance.

**Functional Requirements:**
- FR-3.5.1-1: System shall track per waiter:
  - Total sales
  - Number of orders
  - Average order value
  - Tips received
  - Order fulfillment time
- FR-3.5.1-2: System shall rank waiters by performance
- FR-3.5.1-3: Leaderboard visible to all waiters
- FR-3.5.1-4: Performance data exportable

#### 3.5.2 Bar/Till Performance
**Priority:** Medium

**Description:**
System must track bar/till performance.

**Functional Requirements:**
- FR-3.5.2-1: System shall track per bar/till:
  - Total sales
  - Number of orders
  - Stock issued
  - Stock variance
- FR-3.5.2-2: System shall identify top-performing bars
- FR-3.5.2-3: System shall identify underperforming bars

#### 3.5.3 Product Analytics
**Priority:** Medium

**Description:**
System must analyze product sales.

**Functional Requirements:**
- FR-3.5.3-1: System shall track per product:
  - Total quantity sold
  - Total revenue
  - Sales trend over time
- FR-3.5.3-2: System shall identify best-selling products
- FR-3.5.3-3: System shall identify slow-moving products
- FR-3.5.3-4: Analytics visible on owner dashboard

---

### 3.6 Real-Time Dashboard

#### 3.6.1 Owner Dashboard
**Priority:** High

**Description:**
Owner must have real-time view of all operations.

**Functional Requirements:**
- FR-3.6.1-1: Dashboard shall display in real-time:
  - Current sales (today)
  - Cash on hand
  - Top-selling products
  - Top-performing waiters
  - Top-performing bars/tills
  - Low stock alerts
  - Suspicious activity alerts
- FR-3.6.1-2: Dashboard shall support multi-branch view
- FR-3.6.1-3: Dashboard shall refresh automatically (< 5 seconds)
- FR-3.6.1-4: Dashboard shall be accessible on mobile and web

#### 3.6.2 Alerts and Notifications
**Priority:** High

**Description:**
System must send real-time alerts.

**Functional Requirements:**
- FR-3.6.2-1: System shall send alerts for:
  - Low stock
  - Cash variance
  - Excessive voids/cancellations
  - Suspicious discounts
  - Failed payments
- FR-3.6.2-2: Alerts sent via push notification
- FR-3.6.2-3: Alerts visible on dashboard
- FR-3.6.2-4: Alert history stored and searchable

---

### 3.7 Offline Mode

#### 3.7.1 Offline Operation
**Priority:** High

**Description:**
POS must continue operating without internet.

**Functional Requirements:**
- FR-3.7.1-1: POS shall store orders locally when offline
- FR-3.7.1-2: POS shall deduct stock from local inventory
- FR-3.7.1-3: POS shall print receipts when offline
- FR-3.7.1-4: POS shall display offline indicator
- FR-3.7.1-5: POS shall support minimum 24 hours offline operation

#### 3.7.2 Automatic Synchronization
**Priority:** High

**Description:**
System must sync data when connection restored.

**Functional Requirements:**
- FR-3.7.2-1: System shall detect internet connection restoration
- FR-3.7.2-2: System shall automatically sync queued data
- FR-3.7.2-3: System shall resolve conflicts (last-write-wins for most data)
- FR-3.7.2-4: System shall notify user of sync status
- FR-3.7.2-5: System shall log all sync operations

---

### 3.8 Theft Detection

#### 3.8.1 Suspicious Activity Detection
**Priority:** Medium

**Description:**
System must detect and alert on suspicious activities.

**Functional Requirements:**
- FR-3.8.1-1: System shall detect:
  - Excessive voids/cancellations by user
  - Large discounts without authorization
  - Stock discrepancies exceeding threshold
  - Unusual cash drawer opens
  - Pattern of free drinks
- FR-3.8.1-2: System shall alert manager and owner immediately
- FR-3.8.1-3: System shall log all suspicious activities
- FR-3.8.1-4: System shall generate theft detection report

---

### 3.9 Multi-Branch Support

#### 3.9.1 Branch Management
**Priority:** Medium

**Description:**
System must support multiple branches under one owner.

**Functional Requirements:**
- FR-3.9.1-1: Owner shall have centralized view of all branches
- FR-3.9.1-2: Each branch operates independently for daily operations
- FR-3.9.1-3: Owner dashboard aggregates data across branches
- FR-3.9.1-4: System shall support branch-to-branch stock transfers
- FR-3.9.1-5: System shall support branch-level permissions

---

## 4. External Interface Requirements

### 4.1 User Interfaces

#### 4.1.1 POS Application
- Touch-optimized interface for tablets
- Large buttons for easy selection
- Quick access to common items
- Order summary always visible
- Dark mode support for nighttime use

#### 4.1.2 Manager Application
- Mobile-optimized interface
- Dashboard with key metrics
- Approval workflows
- Report viewing

#### 4.1.3 Owner Dashboard
- Multi-device support (mobile, tablet, web)
- Real-time data visualization
- Charts and graphs
- Alert notifications

### 4.2 Hardware Interfaces

#### 4.2.1 Thermal Printer
- Support for ESC/POS protocol
- Bluetooth and network connectivity
- 80mm receipt paper

#### 4.2.2 Barcode Scanner
- USB and Bluetooth barcode scanners
- Support for common barcode formats (EAN, UPC, QR)

### 4.3 Software Interfaces

#### 4.3.1 Backend API
- RESTful API using Django REST Framework
- JSON data format
- JWT authentication
- WebSocket for real-time updates

#### 4.3.2 Database
- PostgreSQL 14+
- Supports ACID transactions
- Connection pooling

#### 4.3.3 Payment Gateways (Optional)
- Mobile money API integration (e.g., M-Pesa API)
- Card payment gateway (optional)

---

## 5. Non-Functional Requirements

### 5.1 Performance Requirements

**NFR-5.1-1:** System shall support minimum 100 concurrent users
**NFR-5.1-2:** API response time shall be < 200ms for 95% of requests
**NFR-5.1-3:** Database queries shall complete in < 100ms
**NFR-5.1-4:** Dashboard shall update within 5 seconds of data change
**NFR-5.1-5:** Offline sync shall complete within 5 minutes for typical day's data

### 5.2 Security Requirements

**NFR-5.2-1:** All communication shall use HTTPS/TLS encryption
**NFR-5.2-2:** Passwords shall be hashed using bcrypt or Argon2
**NFR-5.2-3:** API shall use JWT for authentication
**NFR-5.2-4:** Owner accounts shall support two-factor authentication
**NFR-5.2-5:** All financial and audit data shall be immutable (append-only)
**NFR-5.2-6:** System shall log all user actions in audit log
**NFR-5.2-7:** User sessions shall timeout after 30 minutes of inactivity

### 5.3 Reliability Requirements

**NFR-5.3-1:** System uptime shall be > 99.5%
**NFR-5.3-2:** System shall support automatic failover
**NFR-5.3-3:** Database shall be backed up daily
**NFR-5.3-4:** System shall recover from crash within 5 minutes
**NFR-5.3-5:** POS shall operate offline for minimum 24 hours

### 5.4 Availability Requirements

**NFR-5.4-1:** System shall be available 24/7
**NFR-5.4-2:** Planned maintenance shall be scheduled during low-traffic hours
**NFR-5.4-3:** Maintenance downtime shall not exceed 2 hours per month

### 5.5 Maintainability Requirements

**NFR-5.5-1:** Code shall follow PEP 8 (Python) and Effective Dart standards
**NFR-5.5-2:** All code shall have inline documentation
**NFR-5.5-3:** All APIs shall have OpenAPI documentation
**NFR-5.5-4:** System shall have comprehensive logging

### 5.6 Scalability Requirements

**NFR-5.6-1:** System shall scale horizontally to support 1000+ concurrent users
**NFR-5.6-2:** Database shall support partitioning for large datasets
**NFR-5.6-3:** System shall support 100+ branches

### 5.7 Usability Requirements

**NFR-5.7-1:** New users shall complete basic training in < 2 hours
**NFR-5.7-2:** Common tasks (create order, cash-up) shall be completable in < 5 clicks
**NFR-5.7-3:** Error messages shall be clear and actionable
**NFR-5.7-4:** UI shall support English and local languages (future)

---

## 6. Other Requirements

### 6.1 Legal Requirements

**LR-6.1-1:** System shall comply with local tax regulations
**LR-6.1-2:** System shall comply with data protection laws
**LR-6.1-3:** Digital receipts shall meet legal requirements

### 6.2 Regulatory Requirements

**RR-6.2-1:** Financial data shall be stored for minimum 7 years
**RR-6.2-2:** Audit logs shall be tamper-proof

---

## Appendix A: Use Cases

### UC-1: Waiter Creates Order
**Actor:** Waiter
**Precondition:** Waiter is logged in
**Main Flow:**
1. Waiter selects bar/till
2. Waiter selects items from menu
3. Waiter specifies quantities
4. System calculates total
5. Waiter confirms order
6. System deducts stock
7. System generates order number
8. Waiter proceeds to payment

**Postcondition:** Order created and recorded

### UC-2: Bar Creates Direct Customer Order
**Actor:** Cashier at Bar/Till
**Precondition:** Cashier is logged in at bar/till
**Main Flow:**
1. Cashier selects items from menu
2. Cashier specifies quantities
3. System calculates total
4. Cashier selects payment method
5. System processes payment
6. System deducts stock
7. System generates receipt
8. System prints receipt

**Postcondition:** Order completed and paid

### UC-3: Manager Performs Cash-Up
**Actor:** Manager
**Precondition:** Manager is logged in
**Main Flow:**
1. Manager selects bar/till for cash-up
2. System displays expected cash
3. Manager enters actual cash counted
4. System calculates variance
5. If variance > threshold, manager enters reason
6. Manager confirms cash-up
7. System records cash-up

**Postcondition:** Cash-up completed

---

## Appendix B: Data Dictionary

| Entity | Attributes | Description |
|--------|------------|-------------|
| Store | id, name, address, phone, email, created_at | A physical store/branch |
| Bar/Till | id, store_id, name, location, type, created_at | A point of sale terminal |
| User | id, username, password_hash, role, email, phone | System user |
| Order | id, order_number, bar_till_id, waiter_id, total, status, created_at | Customer order |
| OrderItem | id, order_id, product_id, quantity, price | Line item in order |
| Product | id, name, category, price, barcode, active | Sellable product |
| Inventory | id, location_id, product_id, quantity, updated_at | Stock level at location |
| StockMovement | id, from_location, to_location, product_id, quantity, type, created_at | Stock transfer record |

---

## Approval

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Product Owner | | | |
| Technical Lead | | | |
| Stakeholder | | | |

---

**Document End**
