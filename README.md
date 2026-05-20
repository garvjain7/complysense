# ComplySense 🛡️

> **A multi-user, AI-assisted governance, risk, compliance, and audit-readiness platform designed specifically for Indian Universities.**

---

## 🌟 Core Vision & Platform Positioning

**ComplySense** is not just a static, one-time compliance assessment tool. It is an **active, daily operational compliance operating system** tailored to the unique regulatory, security, and administrative landscape of higher education institutions in India.

Indian universities face complex responsibilities: safeguarding student/staff data under the **Digital Personal Data Protection (DPDP) Act 2023**, securing distributed IT systems, managing third-party vendor risks, and preparing for national audits and accreditations (such as **NAAC** and **NBA**). 

ComplySense consolidates all of these activities into a single, cohesive SaaS platform—significantly reducing manual paperwork, preventing compliance drift, and ensuring continuous audit readiness.

```mermaid
graph TD
    A[🏫 University Onboarding] --> B[📋 Weighted Assessments]
    B --> C[🧮 Maturity Scoring Engine]
    C --> D[🔀 Multi-Framework Mapping]
    D --> E[🚧 Gap Identification]
    E --> F[🛠️ Prioritized Mitigation Planning]
    F --> G[✍️ AI Policy Generation]
    G --> H[📂 Evidence & Document Validation]
    H --> I[🛡️ Vendor & Tech Governance]
    I --> J[📄 Audit-Ready Reports]
    J -->|🔄 Continuous Compliance Loop| B
```

---

## 🚀 Key Differentiators

Unlike generic enterprise GRC (Governance, Risk, and Compliance) tools or basic AI wrappers, ComplySense is engineered specifically for **educational institutions**:
*   **Education-Specific Taxonomy**: Designed to understand registrar workflows, academic departments, student information systems (SIS), learning management systems (LMS), and academic senate governance structures.
*   **Continuous Compliance Lifecycle**: Rather than assessing compliance once and leaving, university roles return regularly as evidence updates, policies evolve, security gaps reopen, and new vendors are onboarded.
*   **India-Centric Regulatory Guardrails**: Direct, deep compliance mapping for the **DPDP Act 2023**, aligned alongside international frameworks (**ISO 27001 / ISO 27701** and **NIST CSF**).

---

## 👥 Role-Based Workflows (RBAC)

ComplySense supports robust multi-user collaboration via strict Role-Based Access Control (RBAC), aligning with institutional hierarchies:

| Role | Key Daily Activities |
| :--- | :--- |
| **🏫 University Admin** | Manages tenant environments, configures department spaces, defines user permissions, and maintains overall compliance dashboards. |
| **⚖️ Compliance Officer / DPO** | Oversees DPDP compliance, manages institutional risk registers, conducts policy reviews, and validates audit files. |
| **🛡️ IT Security Team** | Implements technical controls, runs security assessments, initiates vendor risk profiles, and manages mitigation tasks. |
| **📂 Department Representatives** | Uploads departmental document evidence, answers local questionnaires, and logs policy acknowledgments. |
| **🔍 External Auditors** | Performs read-only audits, inspects mapped evidence chains, and exports verified compliance sheets. |

---

## ⚙️ Core Modules & Features

### 📊 1. Weighted Assessment Engine
A comprehensive maturity evaluation system.
*   Structured questionnaires tailored to different university domains.
*   Weighted scoring logic to accurately reflect the impact of key controls.
*   Generates a dynamic maturity dashboard identifying active security gaps.

### 🔀 2. Multi-Framework Compliance Rules Engine
The core intelligence layer of ComplySense.
*   **Unified Control Library**: Map a single operational control or evidence artifact to multiple frameworks simultaneously (**DPDP**, **ISO 27001**, **ISO 27701**, and **NIST CSF**).
*   Avoids duplicate compliance efforts across separate auditing systems.

### ✍️ 3. Context-Aware AI Policy Generator
Generates tailor-made security and data protection policy drafts.
*   Consumes institutional parameters (university type, systems used, identified gaps, active frameworks) to create highly relevant policy texts rather than generic templates.
*   Feeds drafts into an integrated rich-text editor and approval lifecycle.

### 🔎 4. RAG-Based Document & Evidence Validator
Speeds up the evidence auditing workflow.
*   Uses Retrieval-Augmented Generation (RAG) to ingest and parse uploaded evidence PDFs and text documents.
*   Automatically validates whether uploaded files satisfy, partially satisfy, or fail to satisfy specified compliance control requirements, identifying document gaps.

### 🏢 5. Third-Party Vendor Risk Assessment
Evaluates data risk of university SaaS, cloud, and LMS platforms.
*   Examines data residency compliance, Data Processing Agreements (DPA), LLM model-training permissions, and cross-border transfer safety under DPDP.
*   Combines a pre-seeded vendor intelligence base with AI-driven risk reports.

### 🛠️ 6. Prioritized Mitigation Planner
Generates actionable remediation pathways to address security findings.
*   Remediation tasks are prioritized using **regulatory exposure, security severity, and implementation effort**.
*   Assigns responsibilities, sets deadlines, and defines the minimum acceptable evidence required.

### 📄 7. Audit-Ready PDF Reporting
Generates comprehensive audit packs at the click of a button.
*   Produces detailed executive summaries, maturity progress reports, gaps logs, and mapped evidence indexes tailored for **NAAC, NBA, or internal board reviews**.

---

## 🏗️ Technical Architecture & Stack

ComplySense utilizes a scalable, modern **multi-service architecture** built on a TypeScript and Python foundation:

```
                  ┌───────────────────────┐
                  │   React/Vite App      │ (Zustand State, Tailwind & Custom CSS)
                  └───────────┬───────────┘
                              │ HTTP / REST APIs
                              ▼
                  ┌───────────────────────┐
                  │  Express.js Backend   │ (TypeScript Core, Tenant Isolation, RBAC)
                  └────┬─────────────┬────┘
                       │             │ Redis Queue
                       ▼             ▼
       ┌───────────────────┐    ┌──────────────────┐
       │   PostgreSQL DB   │    │  FastAPI service │ (Python 3.10+, RAG Engine)
       │ (with pgvector)   │    └────────┬─────────┘
       └───────────────────┘             │ Local LLM
                                         ▼
                                ┌──────────────────┐
                                │      Ollama      │ (Local, private offline inference)
                                └──────────────────┘
```

*   **Frontend**: Single Page Application using **React**, **Vite**, **TypeScript**, and **Zustand** for performant client-side state. Uses premium, customized responsive vanilla CSS themes optimized for ease of use.
*   **Backend**: A modular **Express.js API** (TypeScript) enforcing multi-tenant isolation and audit logging middleware. Offloads heavy file parsing and report building using a **Redis-backed background worker queue**.
*   **AI Service**: A high-performance **FastAPI** service (Python) orchestrating local offline vector indexing and retrieval (**RAG** via **pgvector**) and local text-generation through **Ollama**.
*   **Infrastructure**: Orchestrated locally via **Docker Compose** for developer productivity and seamless multi-service execution.

---

## 📁 Repository Structure

```
complysense/
├── frontend/                 # React + Vite frontend application
│   ├── public/               # Static assets
│   └── src/
│       ├── app/              # Router, global providers, App bootstrap
│       ├── layouts/          # Auth, Dashboard, and Public page layouts
│       ├── pages/            # Page components (Auth, Compliance, Assessments, etc.)
│       ├── components/       # Shared UI components, forms, layout wrappers, and charts
│       ├── services/         # Axios API connection layers
│       ├── store/            # Zustand global state management
│       └── styles/           # Main theme configurations and global stylesheets
├── backend/                  # Node/Express TypeScript server
│   ├── src/
│   │   ├── config/           # Database, Redis, and logger setups
│   │   ├── middleware/       # Auth, Tenant isolation, RBAC, and Audit loggers
│   │   ├── modules/          # Core domain modules (Auth, Users, Assessments, Compliance)
│   │   └── integrations/     # AI clients, mailer, and file storage adapters
│   └── uploads/              # Local storage for evidence, reports, and temp files
├── ai-service/               # Python-based FastAPI AI & RAG service
│   ├── app/
│   │   ├── routers/          # Endpoints for RAG, policies, mitigation, and vendors
│   │   ├── services/         # Business logic (Ollama interaction, embeddings, analysis)
│   │   ├── prompts/          # Optimized LLM system prompts
│   │   └── rag/              # Vector retrieval, chunking, and document parser logic
│   └── Dockerfile            # Container configuration
├── database/                 # SQL database migrations, seeds, and schemas
├── docs/                     # Technical, product, and compliance guides
├── infrastructure/           # Docker environments, deployment, and monitoring scripts
├── docker-compose.yml        # Multi-service local environment orchestrator
└── package.json              # Monorepo configuration
```

---

## 🛠️ Quick Start & Local Setup

### Prerequisites
*   [Node.js](https://nodejs.org/) (v18+)
*   [Docker & Docker Compose](https://www.docker.com/products/docker-desktop/)
*   [Ollama](https://ollama.com/) (running locally)

### Step 1: Clone and Set Up Environments
Clone the repository and copy the environment template:
```bash
cp .env.example .env
```

### Step 2: Boot Services via Docker Compose
To run all core services (Frontend, Backend, PostgreSQL with pgvector, and Redis):
```bash
docker-compose up --build
```

### Step 3: Run the AI Service & Model
Ensure Ollama is running on your system, then pull the required local model:
```bash
ollama pull llama3
```

---

## 🔒 Security & Privacy by Design
ComplySense keeps institutional data security at its forefront:
1.  **On-Premises AI**: All RAG and policy drafting run locally using private models via **Ollama**. No academic or personal data is sent to external, third-party APIs.
2.  **Tenant Isolation**: Strong row-level or database partitioning ensures absolute division of departmental files, logs, and assessments.
3.  **Strict Audit Trails**: Every modification, assessment answer, and policy export is recorded permanently in the backend activity ledger for transparency.