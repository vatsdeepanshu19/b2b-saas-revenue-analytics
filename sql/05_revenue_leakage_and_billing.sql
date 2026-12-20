-- =====================================================================
-- B2B SaaS Revenue & Retention Analytics
-- File: 05_revenue_leakage_and_billing.sql
-- Dialect: PostgreSQL 14+
-- =====================================================================

SET search_path TO saas_analytics, public;

WITH invoice_aging AS (
    SELECT
        i.invoice_id,
        i.account_id,
        a.account_name,
        a.segment,
        a.region,
        s.plan_tier,
        s.billing_cycle,
        i.invoice_date,
        i.due_date,
        i.payment_status,
        i.billed_amount_usd,
        i.paid_amount_usd,
        (i.billed_amount_usd - i.paid_amount_usd)::NUMERIC(12, 2) AS outstanding_balance_usd,
        CASE
            WHEN i.payment_status IN ('Overdue', 'Partial') AND i.due_date < DATE '2025-12-01'
                THEN (DATE '2025-12-01' - i.due_date)
            ELSE 0
        END AS days_past_due
    FROM invoices i
    JOIN accounts a ON a.account_id = i.account_id
    JOIN subscriptions s ON s.subscription_id = i.subscription_id
)
SELECT
    segment,
    billing_cycle,
    COUNT(*) AS total_invoices,
    SUM(billed_amount_usd)::NUMERIC(12, 2) AS total_billed_usd,
    SUM(paid_amount_usd)::NUMERIC(12, 2) AS total_collected_usd,
    SUM(outstanding_balance_usd)::NUMERIC(12, 2) AS total_uncollected_usd,
    ROUND(
        (SUM(paid_amount_usd) / NULLIF(SUM(billed_amount_usd), 0)) * 100,
        2
    ) AS collection_rate_pct,
    MAX(days_past_due) AS max_days_past_due
FROM invoice_aging
GROUP BY segment, billing_cycle
ORDER BY total_uncollected_usd DESC, segment, billing_cycle;
