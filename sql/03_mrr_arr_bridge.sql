-- =====================================================================
-- B2B SaaS Revenue & Retention Analytics
-- File: 03_mrr_arr_bridge.sql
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
account_monthly_mrr AS (
    SELECT
        ms.month_start,
        s.account_id,
        COALESCE(SUM(s.monthly_amount_usd), 0.00)::NUMERIC(12, 2) AS mrr
    FROM month_spine ms
    LEFT JOIN subscriptions s
        ON s.start_date <= (ms.month_start + INTERVAL '1 month - 1 day')::DATE
       AND (s.end_date IS NULL OR s.end_date >= ms.month_start)
    GROUP BY ms.month_start, s.account_id
    HAVING s.account_id IS NOT NULL
),
mrr_with_history AS (
    SELECT
        month_start,
        account_id,
        mrr AS current_mrr,
        COALESCE(
            LAG(mrr) OVER (PARTITION BY account_id ORDER BY month_start),
            0.00
        )::NUMERIC(12, 2) AS prev_mrr,
        MIN(CASE WHEN mrr > 0 THEN month_start END) OVER (PARTITION BY account_id) AS first_active_month,
        MAX(CASE WHEN mrr > 0 THEN month_start END) OVER (PARTITION BY account_id) AS last_active_month
    FROM account_monthly_mrr
),
classified_movements AS (
    SELECT
        month_start,
        account_id,
        prev_mrr,
        current_mrr,
        CASE
            WHEN prev_mrr = 0 AND current_mrr > 0 AND month_start = first_active_month
                THEN current_mrr
            ELSE 0.00
        END AS new_mrr,
        CASE
            WHEN prev_mrr = 0 AND current_mrr > 0 AND month_start > first_active_month
                THEN current_mrr
            ELSE 0.00
        END AS reactivation_mrr,
        CASE
            WHEN prev_mrr > 0 AND current_mrr > prev_mrr
                THEN (current_mrr - prev_mrr)
            ELSE 0.00
        END AS expansion_mrr,
        CASE
            WHEN prev_mrr > 0 AND current_mrr > 0 AND current_mrr < prev_mrr
                THEN (prev_mrr - current_mrr)
            ELSE 0.00
        END AS contraction_mrr,
        CASE
            WHEN prev_mrr > 0 AND current_mrr = 0
                THEN prev_mrr
            ELSE 0.00
        END AS churned_mrr
    FROM mrr_with_history
)
SELECT
    month_start,
    SUM(current_mrr)::NUMERIC(12, 2) AS ending_mrr_usd,
    (SUM(current_mrr) * 12)::NUMERIC(14, 2) AS run_rate_arr_usd,
    SUM(new_mrr)::NUMERIC(12, 2) AS new_mrr_usd,
    SUM(reactivation_mrr)::NUMERIC(12, 2) AS reactivation_mrr_usd,
    SUM(expansion_mrr)::NUMERIC(12, 2) AS expansion_mrr_usd,
    SUM(contraction_mrr)::NUMERIC(12, 2) AS contraction_mrr_usd,
    SUM(churned_mrr)::NUMERIC(12, 2) AS churned_mrr_usd,
    (
        SUM(new_mrr)
        + SUM(reactivation_mrr)
        + SUM(expansion_mrr)
        - SUM(contraction_mrr)
        - SUM(churned_mrr)
    )::NUMERIC(12, 2) AS net_new_mrr_usd
FROM classified_movements
GROUP BY month_start
ORDER BY month_start;
