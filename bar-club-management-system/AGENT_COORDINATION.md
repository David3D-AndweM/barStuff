# Agent Coordination Guide

## How to Work with the Agent-Based Development System

This document explains how to interact with the four specialized agents to develop the Bar/Club Management System.

---

## Agent Overview

### 1. Documentation Agent
**Config:** `.agents/documentation-agent.md`
**Focus:** Requirements, Design Docs, Testing Docs, User Manuals

**When to Use:**
- Need to understand requirements
- Need to create/update documentation
- Need to clarify system design
- Need to create user guides or training materials

**Example Prompts:**
- "Documentation Agent: Create use case diagram for waiter order workflow"
- "Documentation Agent: Write API documentation for the orders endpoint"
- "Documentation Agent: Create user manual section for cash-up process"

### 2. Backend Agent
**Config:** `.agents/backend-agent.md`
**Focus:** Django, DRF, Database, APIs, Business Logic

**When to Use:**
- Need to implement backend features
- Need to design database schema
- Need to create APIs
- Need to implement business logic
- Need to add Celery tasks or WebSocket handlers

**Example Prompts:**
- "Backend Agent: Implement the Order model with all required fields"
- "Backend Agent: Create REST API endpoints for inventory management"
- "Backend Agent: Implement the stock deduction logic when an order is placed"
- "Backend Agent: Set up Django Channels for real-time dashboard updates"

### 3. Frontend Agent
**Config:** `.agents/frontend-agent.md`
**Focus:** Flutter, UI/UX, Offline Mode, Mobile Apps

**When to Use:**
- Need to implement Flutter apps
- Need to design UI/UX
- Need to implement offline functionality
- Need to implement state management
- Need to integrate with backend APIs

**Example Prompts:**
- "Frontend Agent: Create the POS order screen with product grid and cart"
- "Frontend Agent: Implement offline storage for orders using SQLite"
- "Frontend Agent: Create the sync mechanism to upload offline orders"
- "Frontend Agent: Implement the owner dashboard with real-time metrics"

### 4. Integration Agent
**Config:** `.agents/integration-agent.md`
**Focus:** DevOps, Docker, CI/CD, Deployment, Monitoring

**When to Use:**
- Need to set up development environment
- Need to configure Docker/Kubernetes
- Need to set up CI/CD pipelines
- Need to deploy applications
- Need to configure monitoring/logging

**Example Prompts:**
- "Integration Agent: Set up the development environment with Docker Compose"
- "Integration Agent: Create CI/CD pipeline for automated testing"
- "Integration Agent: Deploy the backend to production"
- "Integration Agent: Set up monitoring with Prometheus and Grafana"

---

## Workflow Examples

### Example 1: Implementing a New Feature

**Feature:** Add support for order discounts

**Step 1: Requirements (Documentation Agent)**
```
"Documentation Agent: Add requirements for order discount feature to the SRS.
The feature should allow managers to apply percentage or fixed-amount discounts
to orders, require manager authorization, and log all discounts in audit trail."
```

**Step 2: Database Design (Backend Agent)**
```
"Backend Agent: Design and implement database schema for order discounts.
Include discount type (percentage/fixed), amount, authorized_by, reason, and
timestamp. Add relationship to Order model."
```

**Step 3: API Implementation (Backend Agent)**
```
"Backend Agent: Implement REST API endpoints for applying discounts to orders:
POST /api/v1/orders/{id}/apply-discount/
Include manager authorization check and audit logging."
```

**Step 4: UI Implementation (Frontend Agent)**
```
"Frontend Agent: Add discount button to POS order screen. When clicked, show
dialog for manager to enter PIN, select discount type, enter amount, and provide
reason. Call the backend API and update order total."
```

**Step 5: Testing (All Agents)**
```
"Backend Agent: Write unit tests for discount API endpoint"
"Frontend Agent: Write widget tests for discount dialog"
"Integration Agent: Add integration test for end-to-end discount flow"
```

**Step 6: Documentation (Documentation Agent)**
```
"Documentation Agent: Update user manual with instructions for applying discounts.
Update API documentation for the new endpoint."
```

---

### Example 2: Setting Up Development Environment

**Goal:** Get the project running locally

**Step 1: Infrastructure (Integration Agent)**
```
"Integration Agent: Initialize the development environment using Docker Compose.
Set up PostgreSQL, Redis, Django backend, and Nginx."
```

**Step 2: Backend Setup (Backend Agent)**
```
"Backend Agent: Initialize Django project structure, configure settings for
development, create initial migrations, and set up testing framework."
```

**Step 3: Frontend Setup (Frontend Agent)**
```
"Frontend Agent: Create Flutter project structure for all three apps (POS, Manager,
Owner Dashboard). Set up shared package with common code."
```

**Step 4: Verify (Integration Agent)**
```
"Integration Agent: Verify all services are running correctly. Test backend API
endpoints and database connectivity."
```

---

### Example 3: Implementing Real-Time Dashboard

**Goal:** Owner dashboard shows live sales updates

**Step 1: Design (Documentation Agent + Backend Agent)**
```
"Documentation Agent: Document the real-time dashboard design including what
metrics are shown, update frequency, and WebSocket event structure."

"Backend Agent: Design WebSocket event structure for dashboard updates. Define
what data is pushed and when."
```

**Step 2: Backend WebSocket (Backend Agent)**
```
"Backend Agent: Implement Django Channels consumer for dashboard updates.
Push updates when new orders are created, when cash-ups are completed, and
when stock alerts occur."
```

**Step 3: Frontend WebSocket (Frontend Agent)**
```
"Frontend Agent: Implement WebSocket client in Owner Dashboard app. Connect
to backend WebSocket, listen for events, and update dashboard UI in real-time."
```

**Step 4: Testing (All Agents)**
```
"Backend Agent: Test WebSocket consumer with multiple concurrent connections"
"Frontend Agent: Test dashboard updates when WebSocket events are received"
"Integration Agent: Test WebSocket connections through Nginx reverse proxy"
```

---

## Agent Communication Patterns

### Sequential Work (One agent depends on another)

**Pattern:** Backend → Frontend
```
1. "Backend Agent: Create API endpoint for GET /api/v1/products/"
2. [Wait for completion]
3. "Frontend Agent: Consume the products API and display in POS product grid"
```

### Parallel Work (Independent tasks)

**Pattern:** Multiple agents work simultaneously
```
In a single session:
1. "Backend Agent: Implement user authentication API"
2. "Frontend Agent: Design login screen UI"
3. "Integration Agent: Set up CI/CD pipeline"
4. "Documentation Agent: Write API documentation for authentication"
```

### Collaborative Work (Joint effort)

**Pattern:** Multiple agents collaborate on one feature
```
Design Phase:
1. "Backend Agent: Design database schema for inventory management"
2. "Frontend Agent: Review the schema and provide feedback on what data
   the UI needs"
3. "Backend Agent: Update schema based on frontend requirements"
```

---

## Best Practices

### 1. Be Specific
❌ Bad: "Backend Agent: Add products"
✅ Good: "Backend Agent: Implement the Product model with fields: name, category,
price, barcode, active status. Include validation for price > 0 and unique barcode."

### 2. Provide Context
❌ Bad: "Frontend Agent: Fix the bug"
✅ Good: "Frontend Agent: Fix the bug where the cart total doesn't update when
changing item quantity. The issue is in the CartNotifier's updateQuantity method."

### 3. Reference Requirements
✅ Good: "Backend Agent: Implement FR-3.2.1-4 from the SRS - validate stock
availability before confirming order"

### 4. Follow Waterfall Process
- Requirements first (Documentation Agent)
- Design second (All agents collaborate)
- Implementation third (Backend, Frontend, Integration)
- Testing fourth (All agents)
- Deployment fifth (Integration Agent)

### 5. Maintain Documentation
After any significant change:
```
"Documentation Agent: Update the API documentation to reflect the new
discount endpoint we just implemented"
```

---

## Escalation Process

### Requirements Issues
**Who:** Documentation Agent
**When:** Ambiguous or conflicting requirements
**Action:** Schedule clarification meeting, update SRS

### Technical Blockers
**Who:** Integration Agent
**When:** Infrastructure issues, deployment problems
**Action:** Investigate and resolve, or escalate to external support

### Design Conflicts
**Who:** All Agents
**When:** Backend and Frontend disagree on approach
**Action:** Design review meeting, document decision

### Timeline Delays
**Who:** Documentation Agent (Process Manager)
**When:** Phase behind schedule
**Action:** Assess impact, adjust timeline, inform stakeholders

---

## Phase-Specific Agent Focus

### Phase 1: Requirements (Weeks 1-2)
**Primary:** Documentation Agent
**Supporting:** All agents review and provide input

### Phase 2: Design (Weeks 3-5)
**Primary:** Backend Agent, Frontend Agent, Integration Agent
**Supporting:** Documentation Agent consolidates

### Phase 3: Implementation (Weeks 6-16)
**Primary:** Backend Agent (weeks 6-11), Frontend Agent (weeks 8-16)
**Supporting:** Integration Agent (infrastructure), Documentation Agent (API docs)

### Phase 4: Testing (Weeks 17-19)
**Primary:** All Agents
**Supporting:** Documentation Agent (test documentation)

### Phase 5: Deployment (Week 20)
**Primary:** Integration Agent
**Supporting:** Documentation Agent (deployment guides, user manuals)

### Phase 6: Maintenance (Ongoing)
**Primary:** All Agents as needed

---

## Quick Reference

### Start Development
```
"Integration Agent: Start the development environment with docker-compose up"
```

### Run Tests
```
"Backend Agent: Run all backend tests and show coverage report"
"Frontend Agent: Run all Flutter widget tests"
```

### Create Database Migration
```
"Backend Agent: Create and run migration for the new discount field on Order model"
```

### Build Flutter App
```
"Frontend Agent: Build release APK for POS app"
```

### Deploy to Production
```
"Integration Agent: Deploy the latest version to production"
```

### Update Documentation
```
"Documentation Agent: Update user manual with the new discount feature"
```

---

## Monitoring Agent Progress

Each agent should provide:
- Status updates (what they're working on)
- Completion notifications
- Blocker alerts
- Deliverable confirmations

Request status:
```
"Backend Agent: What is the status of the inventory API implementation?"
"Frontend Agent: How much progress on the POS app?"
```

---

## Tips for Effective Collaboration

1. **One Task at a Time:** Focus agents on completing one task before moving to the next
2. **Clear Acceptance Criteria:** Define what "done" looks like
3. **Review Work:** Always review agent output before proceeding
4. **Test Early:** Don't wait until Phase 4 to test
5. **Document Decisions:** Keep a record of important decisions
6. **Celebrate Milestones:** Acknowledge phase completions

---

## Common Commands

### Initialize Everything
```bash
# Integration Agent sets up infrastructure
cd deployment/docker
docker-compose up -d

# Backend Agent initializes Django
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate

# Frontend Agent initializes Flutter
cd frontend/shared
flutter pub get
```

### Development Workflow
```bash
# Make changes (via agents)
# Run tests
pytest                    # Backend
flutter test             # Frontend

# Commit
git add .
git commit -m "Implement feature X"
git push
```

---

**Happy Collaborating with Your Agent Team!** 🤖

For questions about:
- **Requirements & Docs** → Documentation Agent
- **Backend & APIs** → Backend Agent
- **Flutter & UI** → Frontend Agent
- **DevOps & Deploy** → Integration Agent
