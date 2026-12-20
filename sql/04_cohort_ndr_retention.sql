-- =====================================================================
-- B2B SaaS Revenue & Retention Analytics
-- File: 04_cohort_ndr_retention.sql
-- Dialect: PostgreSQL 14+
-- =====================================================================

SET search_path TO saas_analytics, public;

WITH month_spine AS (
    SELECT generate_series(
        DATE '2025-07-01',
        DATE '2025-11-01',
        INTERVAL '1 month'
    )::DATE AS month_start
),
account_cohorts AS (
    SELECT
        account_id,
        segment,
        DATE_TRUNC('month', signup_date)::DATE AS cohort_month
    FROM accounts
),
cohort_monthly_mrr AS (
    SELECT
        ac.cohort_month,
        ac.segment,
        ms.month_start,
        (
            (EXTRACT(YEAR FROM age(ms.month_start, ac.cohort_month)) * 12)
            + EXTRACT(MONTH FROM age(ms.month_start, ac.cohort_month))
        )::INT AS months_since_cohort,
        ac.account_id,
        COALESCE(SUM(s.monthly_amount_usd), 0.00)::NUMERIC(12, 2) AS active_mrr
    FROM account_cohorts ac
    CROSS JOIN month_spine ms
    LEFT JOIN subscriptions s
        ON s.account_id = ac.account_id
       AND s.start_date <= (ms.month_start + INTERVAL '1 month - 1 day')::DATE
       AND (s.end_date IS NULL OR s.end_date >= ms.month_start)
    WHERE ms.month_start >= ac.cohort_month
    GROUP BY ac.cohort_month, ac.segment, ms.month_start, ac.account_id
),
cohort_period_summary AS (
    SELECT
        cohort_month,
        segment,
        month_start,
        months_since_cohort,
        COUNT(DISTINCT CASE WHEN active_mrr > 0 THEN account_id END) AS active_accounts,
        SUM(active_mrr)::NUMERIC(12, 2) AS period_mrr_usd
    FROM cohort_monthly_mrr
    GROUP BY cohort_month, segment, month_start, months_since_cohort
)
SELECT
    cohort_month,
    segment,
    month_start,
    months_since_cohort,
    active_accounts,
    FIRST_VALUE(active_accounts) OVER (
        PARTITION BY cohort_month, segment ORDER BY months_since_cohort
    ) AS cohort_initial_accounts,
    ROUND(
        (
            active_accounts::NUMERIC
            / NULLIF(FIRST_VALUE(active_accounts) OVER (
                PARTITION BY cohort_month, segment ORDER BY months_since_cohort
            ), 0)
        ) * 100,
        2
    ) AS logo_retention_pct,
    period_mrr_usd,
    FIRST_VALUE(period_mrr_usd) OVER (
        PARTITION BY cohort_month, segment ORDER BY months_since_cohort
    ) AS cohort_starting_mrr_usd,
    ROUND(
        (
            period_mrr_usd
            / NULLIF(FIRST_VALUE(period_mrr_usd) OVER (
                PARTITION BY cohort_month, segment ORDER BY months_since_cohort
            ), 0)
        ) * 100,
        2
    ) AS net_dollar_retention_pct
FROM cohort_period_summary
ORDER BY cohort_month, segment, months_since_cohort;
