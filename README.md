# B2B SaaS Revenue, MRR Bridge & Cohort Retention Analytics

End-to-end PostgreSQL 14+ analytics project modeling B2B SaaS subscriptions, billing cycles, revenue movements (New, Expansion, Contraction, Churned, Reactivation), Net Dollar Retention (NDR), and invoice collection health.

## Repository Structure

```text
b2b-saas-revenue-analytics/
├── README.md
├── .gitignore
├── data/
│   ├── accounts.csv
│   ├── subscriptions.csv
│   └── invoices.csv
└── sql/
    ├── 01_schema_ddl.sql
    ├── 02_seed_data.sql
    ├── 03_mrr_arr_bridge.sql
    ├── 04_cohort_ndr_retention.sql
    └── 05_revenue_leakage_and_billing.sql
```

## Core Metrics & Definitions

- **Normalized MRR:** Monthly recurring revenue standardized across monthly and annual billing terms (`annual_contract_value / 12` for annual contracts; monthly rate for monthly contracts).
- **Net New MRR:** `New MRR + Expansion MRR + Reactivation MRR - Contraction MRR - Churned MRR`.
- **ARR:** `Active MRR * 12` at period end.
- **Net Dollar Retention (NDR):** `(Starting Cohort MRR + Expansion MRR - Contraction MRR - Churned MRR) / Starting Cohort MRR`.
- **Uncollected / Overdue Balance:** Billed invoice amounts minus settled payments past due date.

## Execution Order (PostgreSQL 14+)

```bash
psql -U postgres -d saas_analytics -f sql/01_schema_ddl.sql
psql -U postgres -d saas_analytics -f sql/02_seed_data.sql
psql -U postgres -d saas_analytics -f sql/03_mrr_arr_bridge.sql
psql -U postgres -d saas_analytics -f sql/04_cohort_ndr_retention.sql
psql -U postgres -d saas_analytics -f sql/05_revenue_leakage_and_billing.sql
```
