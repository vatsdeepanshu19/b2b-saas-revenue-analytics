-- =====================================================================
-- B2B SaaS Revenue & Retention Analytics
-- File: 01_schema_ddl.sql
-- Dialect: PostgreSQL 14+
-- =====================================================================

BEGIN;

DROP SCHEMA IF EXISTS saas_analytics CASCADE;
CREATE SCHEMA saas_analytics;
SET search_path TO saas_analytics, public;

CREATE TABLE accounts (
    account_id          VARCHAR(20) PRIMARY KEY,
    account_name        VARCHAR(150) NOT NULL,
    segment             VARCHAR(30) NOT NULL CHECK (segment IN ('SMB', 'Mid-Market', 'Enterprise')),
    industry            VARCHAR(80) NOT NULL,
    region              VARCHAR(40) NOT NULL,
    acquisition_channel VARCHAR(40) NOT NULL,
    signup_date         DATE NOT NULL,
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE subscriptions (
    subscription_id     VARCHAR(20) PRIMARY KEY,
    account_id          VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    plan_tier           VARCHAR(30) NOT NULL CHECK (plan_tier IN ('Starter', 'Growth', 'Scale', 'Enterprise')),
    billing_cycle       VARCHAR(20) NOT NULL CHECK (billing_cycle IN ('Monthly', 'Annual')),
    seat_count          INTEGER NOT NULL CHECK (seat_count > 0),
    monthly_amount_usd  NUMERIC(12, 2) NOT NULL CHECK (monthly_amount_usd >= 0),
    start_date          DATE NOT NULL,
    end_date            DATE NULL,
    status              VARCHAR(20) NOT NULL CHECK (status IN ('Active', 'Churned', 'Upgraded', 'Downgraded')),
    prior_subscription_id VARCHAR(20) NULL
);

CREATE TABLE invoices (
    invoice_id          VARCHAR(20) PRIMARY KEY,
    account_id          VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    subscription_id     VARCHAR(20) NOT NULL REFERENCES subscriptions(subscription_id),
    invoice_date        DATE NOT NULL,
    due_date            DATE NOT NULL,
    billing_period_start DATE NOT NULL,
    billing_period_end  DATE NOT NULL,
    billed_amount_usd   NUMERIC(12, 2) NOT NULL CHECK (billed_amount_usd >= 0),
    paid_amount_usd     NUMERIC(12, 2) NOT NULL CHECK (paid_amount_usd >= 0),
    payment_status      VARCHAR(20) NOT NULL CHECK (payment_status IN ('Paid', 'Partial', 'Overdue', 'Open')),
    paid_date           DATE NULL
);

CREATE INDEX idx_subscriptions_account_dates ON subscriptions (account_id, start_date, end_date);
CREATE INDEX idx_invoices_account_date ON invoices (account_id, invoice_date);
CREATE INDEX idx_invoices_status_due ON invoices (payment_status, due_date);

COMMIT;
