/*
===============================================================================
 COMPLYSENSE — FINAL POSTGRESQL DATABASE SCHEMA
===============================================================================

PROJECT:
AI-Enabled Risk Assessment & Compliance Platform
for Indian Universities

PURPOSE:
This database supports:
- multi-tenant SaaS architecture
- RBAC authorization
- compliance workflows
- assessments
- evidence management
- audit logging
- mitigation tracking
- role assumption sessions
- enterprise governance workflows

DESIGN PHILOSOPHY:
- fixed static roles
- strict tenant isolation
- audit-first architecture
- workflow-centric design
- enterprise-grade traceability
- realistic 45-day MVP scope

DATABASE:
PostgreSQL

UUID STRATEGY:
uuid-ossp extension with uuid_generate_v4()

===============================================================================
*/


/*
===============================================================================
 EXTENSIONS
===============================================================================
*/

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

/*
===============================================================================
 INSTITUTIONS
===============================================================================

PURPOSE:
Each university/college/customer is one tenant.

WHY NECESSARY:
Entire platform is multi-tenant SaaS.
All data isolation happens institution-wise.

EXAMPLE:
- Rajasthan Technical University
- IIT Hyderabad
- Private Medical College

IMPORTANT:
Almost every business table references institution_id.
*/

CREATE TABLE institutions (
    institution_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_name VARCHAR(255) NOT NULL,
    institution_type VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100) DEFAULT 'India',
    student_count INTEGER,
    staff_count INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_institutions_name
ON institutions(institution_name);

/*
===============================================================================
 ROLES
===============================================================================

PURPOSE:
Static fixed system roles.

IMPORTANT:
Roles are NOT dynamic.
Institution users cannot create custom roles.

WHY:
Compliance systems require predictable authorization.

FINALIZED ROLES:
- Super Admin
- Institution Admin
- Compliance Officer
- IT Security Officer
- Auditor
- Department Reviewer
- Vendor Reviewer
- Policy Approver
- Read-Only Assessor
*/

CREATE TABLE roles (
    role_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    role_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


/*
===============================================================================
 PERMISSIONS
===============================================================================

PURPOSE:
Permission catalog.

IMPORTANT:
Permission mappings handled by developers.
No dynamic permission editing in MVP.

EXAMPLES:
- view_assessment
- approve_evidence
- export_reports
*/

CREATE TABLE permissions (
    permission_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    permission_key VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


/*
===============================================================================
 ROLE PERMISSIONS
===============================================================================

PURPOSE:
Maps fixed permissions to fixed roles.

WHY NECESSARY:
Authorization layer for backend APIs.

IMPORTANT:
Permission checks always happen server-side.
*/

CREATE TABLE role_permissions (
    role_permission_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    role_id UUID NOT NULL REFERENCES roles(role_id)
    ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES permissions(permission_id)
    ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(role_id, permission_id)
);


/*
===============================================================================
 USERS
===============================================================================

PURPOSE:
Platform users belonging to institutions.

IMPORTANT:
Each user has ONE primary role.

NO dynamic role inheritance.

WHY:
Simpler security model for MVP.

ROLE CONTEXT:
Higher-level users may temporarily assume
other operational roles through sessions.
*/

CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID NOT NULL REFERENCES institutions(institution_id)
    ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES roles(role_id),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    phone VARCHAR(50),
    designation VARCHAR(100),
    department VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_institution ON users(institution_id);
CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_users_email ON users(email);

/*
===============================================================================
 PASSWORD RESET TOKENS
===============================================================================

PURPOSE:
Secure password recovery.

WHY NECESSARY:
Authentication workflow support.
*/

CREATE TABLE password_reset_tokens (
    token_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    token TEXT NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 USER SESSIONS
===============================================================================

PURPOSE:
Tracks active login sessions.

IMPORTANT:
Stores active operational role context.

WHY:
Supports:
- role assumption
- workspace switching
- session auditing
*/

CREATE TABLE user_sessions (
    session_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    active_role_id UUID REFERENCES roles(role_id),
    ip_address VARCHAR(100),
    user_agent TEXT,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 ALLOWED ROLE TRANSITIONS
===============================================================================

PURPOSE:
Defines which roles can assume which roles.

WHY NECESSARY:
Prevents privilege escalation.

EXAMPLE:
Institution Admin
→ can assume Reviewer role

Reviewer
→ cannot assume Institution Admin
*/

CREATE TABLE allowed_role_transitions (
    transition_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    from_role_id UUID NOT NULL REFERENCES roles(role_id),
    to_role_id UUID NOT NULL REFERENCES roles(role_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(from_role_id, to_role_id)
);

/*
===============================================================================
 ROLE ASSUMPTION SESSIONS
===============================================================================

PURPOSE:
Tracks temporary role switching.

ENTERPRISE CONCEPT:
Similar to AWS IAM AssumeRole.

WHY IMPORTANT:
Higher-level users may temporarily
work inside another operational workspace.

AUDIT REQUIREMENT:
System must always know:
- who the real user was
- which role was assumed
*/

CREATE TABLE role_assumption_sessions (
    role_session_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(user_id),
    institution_id UUID NOT NULL REFERENCES institutions(institution_id),
    from_role_id UUID NOT NULL REFERENCES roles(role_id),
    to_role_id UUID NOT NULL REFERENCES roles(role_id),
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP,
    ended_at TIMESTAMP,
    reason TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

/*
===============================================================================
 ASSESSMENTS
===============================================================================

PURPOSE:
Stores assessment runs.

EXAMPLE:
Quarterly compliance assessment.

ONE assessment contains:
- domain scores
- answers
- compliance results
*/

CREATE TABLE assessments (
    assessment_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID NOT NULL REFERENCES institutions(institution_id),
    assessment_name VARCHAR(255),
    assessment_status VARCHAR(50),
    started_by UUID REFERENCES users(user_id),
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP
);

CREATE INDEX idx_assessments_institution ON assessments(institution_id);

/*
===============================================================================
 ASSESSMENT RESPONSES
===============================================================================

PURPOSE:
Stores answers submitted during assessments.

WHY IMPORTANT:
Historical assessment tracking.

Allows:
- reassessment comparisons
- maturity trend analysis
- audit traceability
*/

CREATE TABLE assessment_responses (
    response_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    assessment_id UUID NOT NULL REFERENCES assessments(assessment_id) ON DELETE CASCADE,
    question_id VARCHAR(100),
    control_id VARCHAR(100),
    response_value TEXT,
    score_value NUMERIC(5,2),
    answered_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 COMPLIANCE RESULTS
===============================================================================

PURPOSE:
Stores framework-wise compliance outputs.

FRAMEWORKS:
- DPDP
- ISO 27001
- ISO 27701
- NIST CSF

WHY IMPORTANT:
Core platform intelligence output.
*/

CREATE TABLE compliance_results (
    compliance_result_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    assessment_id UUID REFERENCES assessments(assessment_id),
    framework_name VARCHAR(100),
    compliance_percentage NUMERIC(5,2),
    compliant_controls INTEGER,
    partial_controls INTEGER,
    non_compliant_controls INTEGER,
    critical_gap_count INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 COMPLIANCE GAPS
===============================================================================

PURPOSE:
Tracks identified gaps.

EXAMPLES:
- missing breach notification policy
- no DPO assigned
- weak vendor agreement

WHY IMPORTANT:
Everything operational flows from gaps.
*/

CREATE TABLE compliance_gaps (
    gap_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    assessment_id UUID REFERENCES assessments(assessment_id),
    control_id VARCHAR(100),
    severity VARCHAR(50),
    framework_name VARCHAR(100),
    title TEXT,
    description TEXT,
    remediation_status VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 MITIGATION TASKS
===============================================================================

PURPOSE:
Operational remediation workflow.

WHY IMPORTANT:
Turns compliance into actionable work.

EXAMPLES:
- draft policy
- upload evidence
- assign DPO
*/

CREATE TABLE mitigation_tasks (
    task_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    gap_id UUID REFERENCES compliance_gaps(gap_id),
    assigned_to UUID REFERENCES users(user_id),
    task_title TEXT,
    task_description TEXT,
    priority VARCHAR(50),
    task_status VARCHAR(50),
    due_date TIMESTAMP,
    created_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 EVIDENCE DOCUMENTS
===============================================================================

PURPOSE:
Stores uploaded compliance evidence metadata.

FILES MAY INCLUDE:
- policies
- audit documents
- screenshots
- SOPs
- agreements

IMPORTANT:
Actual files stored externally/object storage.
*/

CREATE TABLE evidence_documents (
    evidence_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    related_control_id VARCHAR(100),
    file_name TEXT,
    file_path TEXT,
    mime_type VARCHAR(100),
    uploaded_by UUID REFERENCES users(user_id),
    approved_by UUID REFERENCES users(user_id),
    approval_status VARCHAR(50),
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 VENDORS
===============================================================================

PURPOSE:
Stores institution vendors.

EXAMPLES:
- Moodle
- Google Workspace
- SAP ERP
*/

CREATE TABLE vendors (
    vendor_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    vendor_name VARCHAR(255),
    product_name VARCHAR(255),
    processing_location VARCHAR(100),
    dpa_available BOOLEAN,
    model_training_allowed BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


/*
===============================================================================
 VENDOR RISK ASSESSMENTS
===============================================================================

PURPOSE:
Stores vendor risk analysis outputs.

WHY IMPORTANT:
DPDP processor/vendor governance.
*/

CREATE TABLE vendor_risk_assessments (
    vendor_risk_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vendor_id UUID REFERENCES vendors(vendor_id),
    risk_level VARCHAR(50),
    assessment_summary TEXT,
    recommendations TEXT,
    assessed_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 GENERATED POLICIES
===============================================================================

PURPOSE:
Stores AI-generated policy drafts.

EXAMPLES:
- Information Security Policy
- Incident Response Policy
- Data Retention Policy

WHY IMPORTANT:
Policies may later become evidence artifacts.
*/

CREATE TABLE generated_policies (
    policy_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    related_control_id VARCHAR(100),
    policy_name VARCHAR(255),
    policy_content TEXT,
    policy_status VARCHAR(50),
    generated_by UUID REFERENCES users(user_id),
    approved_by UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 AUDIT REPORTS
===============================================================================

PURPOSE:
Tracks generated PDF audit reports.

EXAMPLES:
- NAAC submission report
- ISO readiness report
- DPDP assessment export
*/

CREATE TABLE audit_reports (
    report_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    assessment_id UUID REFERENCES assessments(assessment_id),
    report_name VARCHAR(255),
    report_type VARCHAR(100),
    file_path TEXT,
    generated_by UUID REFERENCES users(user_id),
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 AUDIT LOGS
===============================================================================

PURPOSE:
Central enterprise audit trail.

CRITICAL TABLE.

Tracks:
- who did what
- when
- from which role context
- from which IP

VERY IMPORTANT:
Actual user identity ALWAYS stored.
Even during role assumption sessions.
*/

CREATE TABLE audit_logs (
    audit_log_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    user_id UUID REFERENCES users(user_id),
    active_role_id UUID REFERENCES roles(role_id),
    assumed_role_session_id UUID REFERENCES role_assumption_sessions(role_session_id),
    action_type VARCHAR(100),
    entity_type VARCHAR(100),
    entity_id UUID,
    action_details JSONB,
    ip_address VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);



/*
===============================================================================
 NOTIFICATIONS
===============================================================================

PURPOSE:
System notifications.

EXAMPLES:
- assessment assigned
- evidence approved
- mitigation overdue
*/

CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(institution_id),
    user_id UUID REFERENCES users(user_id),
    title VARCHAR(255),
    message TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

/*
===============================================================================
 ROLE SEED DATA
===============================================================================
*/

INSERT INTO roles (role_name, description)
VALUES
('Super Admin', 'Platform-level administrator'),
('Institution Admin', 'Institution-wide administrative authority'),
('Compliance Officer', 'Manages compliance workflows and assessments'),
('IT Security Officer', 'Handles technical security operations'),
('Auditor', 'Audit and review authority'),
('Department Reviewer', 'Department-level reviewer'),
('Vendor Reviewer', 'Reviews vendor and processor risks'),
('Policy Approver', 'Approves generated policies'),
('Read-Only Assessor', 'View-only access to dashboards and reports');

/*
===============================================================================
 END OF SCHEMA
===============================================================================
*/