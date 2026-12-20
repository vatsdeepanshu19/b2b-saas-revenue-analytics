-- =====================================================================
-- B2B SaaS Revenue & Retention Analytics
-- File: 02_seed_data.sql
-- Dialect: PostgreSQL 14+
-- =====================================================================

BEGIN;
SET search_path TO saas_analytics, public;

INSERT INTO accounts (account_id, account_name, segment, industry, region, acquisition_channel, signup_date) VALUES
  ('ACC-101', 'Northstar Logistics', 'Mid-Market', 'Supply Chain', 'North America', 'Inbound', '2025-07-05'),
  ('ACC-102', 'Vanguard FinTech Labs', 'Enterprise', 'Financial Services', 'North America', 'Outbound', '2025-07-12'),
  ('ACC-103', 'Kinetix Retail Group', 'SMB', 'Retail', 'Europe', 'Product-Led', '2025-07-18'),
  ('ACC-104', 'Meridian Health Systems', 'Enterprise', 'Healthcare Tech', 'North America', 'Outbound', '2025-08-03'),
  ('ACC-105', 'BrightPath EdTech', 'SMB', 'Education', 'APAC', 'Partner', '2025-08-14'),
  ('ACC-106', 'Cobalt Cloud Security', 'Mid-Market', 'Cybersecurity', 'Europe', 'Inbound', '2025-08-22'),
  ('ACC-107', 'Silverline Manufacturing', 'Mid-Market', 'Industrial', 'North America', 'Outbound', '2025-09-04'),
  ('ACC-108', 'PixelCraft Media', 'SMB', 'Media', 'APAC', 'Product-Led', '2025-09-16'),
  ('ACC-109', 'Aether BioAnalytics', 'Enterprise', 'Biotech', 'Europe', 'Outbound', '2025-10-02'),
  ('ACC-110', 'Harborview Property Co', 'Mid-Market', 'Real Estate', 'North America', 'Partner', '2025-10-15'),
  ('ACC-111', 'Zenith Commerce', 'SMB', 'E-Commerce', 'APAC', 'Inbound', '2025-11-06'),
  ('ACC-112', 'Stratos Energy Grid', 'Enterprise', 'Utilities', 'North America', 'Outbound', '2025-11-19');

INSERT INTO subscriptions (subscription_id, account_id, plan_tier, billing_cycle, seat_count, monthly_amount_usd, start_date, end_date, status, prior_subscription_id) VALUES
  ('SUB-201', 'ACC-101', 'Growth', 'Monthly', 24, 1200.0, '2025-07-05', '2025-08-31', 'Upgraded', NULL),
  ('SUB-202', 'ACC-101', 'Scale', 'Monthly', 42, 2100.0, '2025-09-01', NULL, 'Active', 'SUB-201'),
  ('SUB-203', 'ACC-102', 'Enterprise', 'Annual', 90, 4500.0, '2025-07-12', '2025-09-30', 'Upgraded', NULL),
  ('SUB-204', 'ACC-102', 'Enterprise', 'Annual', 120, 6000.0, '2025-10-01', NULL, 'Active', 'SUB-203'),
  ('SUB-205', 'ACC-103', 'Starter', 'Monthly', 10, 400.0, '2025-07-18', '2025-09-30', 'Churned', NULL),
  ('SUB-206', 'ACC-103', 'Growth', 'Monthly', 12, 500.0, '2025-11-01', NULL, 'Active', 'SUB-205'),
  ('SUB-207', 'ACC-104', 'Scale', 'Annual', 72, 3600.0, '2025-08-03', NULL, 'Active', NULL),
  ('SUB-208', 'ACC-105', 'Starter', 'Monthly', 8, 350.0, '2025-08-14', '2025-09-30', 'Downgraded', NULL),
  ('SUB-209', 'ACC-105', 'Starter', 'Monthly', 5, 200.0, '2025-10-01', NULL, 'Active', 'SUB-208'),
  ('SUB-210', 'ACC-106', 'Growth', 'Monthly', 30, 1500.0, '2025-08-22', '2025-11-30', 'Churned', NULL),
  ('SUB-211', 'ACC-107', 'Growth', 'Annual', 36, 1800.0, '2025-09-04', NULL, 'Active', NULL),
  ('SUB-212', 'ACC-108', 'Starter', 'Monthly', 6, 300.0, '2025-09-16', NULL, 'Active', NULL),
  ('SUB-213', 'ACC-109', 'Enterprise', 'Annual', 100, 5000.0, '2025-10-02', NULL, 'Active', NULL),
  ('SUB-214', 'ACC-110', 'Scale', 'Monthly', 48, 2400.0, '2025-10-15', NULL, 'Active', NULL),
  ('SUB-215', 'ACC-111', 'Growth', 'Monthly', 15, 600.0, '2025-11-06', NULL, 'Active', NULL),
  ('SUB-216', 'ACC-112', 'Enterprise', 'Monthly', 110, 5500.0, '2025-11-19', NULL, 'Active', NULL);

INSERT INTO invoices (invoice_id, account_id, subscription_id, invoice_date, due_date, billing_period_start, billing_period_end, billed_amount_usd, paid_amount_usd, payment_status, paid_date) VALUES
  ('INV-5001', 'ACC-101', 'SUB-201', '2025-07-05', '2025-07-20', '2025-07-01', '2025-07-31', 1200.0, 1200.0, 'Paid', '2025-07-14'),
  ('INV-5002', 'ACC-101', 'SUB-201', '2025-08-01', '2025-08-16', '2025-08-01', '2025-08-31', 1200.0, 1200.0, 'Paid', '2025-08-12'),
  ('INV-5003', 'ACC-101', 'SUB-202', '2025-09-01', '2025-09-16', '2025-09-01', '2025-09-30', 2100.0, 2100.0, 'Paid', '2025-09-15'),
  ('INV-5004', 'ACC-101', 'SUB-202', '2025-10-01', '2025-10-16', '2025-10-01', '2025-10-31', 2100.0, 2100.0, 'Paid', '2025-10-10'),
  ('INV-5005', 'ACC-101', 'SUB-202', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 2100.0, 1400.0, 'Partial', '2025-11-15'),
  ('INV-5006', 'ACC-102', 'SUB-203', '2025-07-12', '2025-08-11', '2025-07-01', '2025-09-30', 13500.0, 13500.0, 'Paid', '2025-08-05'),
  ('INV-5007', 'ACC-102', 'SUB-204', '2025-10-01', '2025-10-31', '2025-10-01', '2025-11-30', 12000.0, 12000.0, 'Paid', '2025-10-25'),
  ('INV-5008', 'ACC-103', 'SUB-205', '2025-07-18', '2025-08-02', '2025-07-01', '2025-07-31', 400.0, 400.0, 'Paid', '2025-07-28'),
  ('INV-5009', 'ACC-103', 'SUB-205', '2025-08-01', '2025-08-16', '2025-08-01', '2025-08-31', 400.0, 400.0, 'Paid', '2025-08-14'),
  ('INV-5010', 'ACC-103', 'SUB-205', '2025-09-01', '2025-09-16', '2025-09-01', '2025-09-30', 400.0, 0.0, 'Overdue', NULL),
  ('INV-5011', 'ACC-103', 'SUB-206', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 500.0, 500.0, 'Paid', '2025-11-11'),
  ('INV-5012', 'ACC-104', 'SUB-207', '2025-08-03', '2025-09-02', '2025-08-01', '2025-10-31', 10800.0, 10800.0, 'Paid', '2025-08-29'),
  ('INV-5013', 'ACC-104', 'SUB-207', '2025-11-01', '2025-12-01', '2025-11-01', '2025-11-30', 3600.0, 0.0, 'Overdue', NULL),
  ('INV-5014', 'ACC-105', 'SUB-208', '2025-08-14', '2025-08-29', '2025-08-01', '2025-08-31', 350.0, 350.0, 'Paid', '2025-08-22'),
  ('INV-5015', 'ACC-105', 'SUB-208', '2025-09-01', '2025-09-16', '2025-09-01', '2025-09-30', 350.0, 350.0, 'Paid', '2025-09-12'),
  ('INV-5016', 'ACC-105', 'SUB-209', '2025-10-01', '2025-10-16', '2025-10-01', '2025-10-31', 200.0, 200.0, 'Paid', '2025-10-14'),
  ('INV-5017', 'ACC-105', 'SUB-209', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 200.0, 0.0, 'Overdue', NULL),
  ('INV-5018', 'ACC-106', 'SUB-210', '2025-08-22', '2025-09-06', '2025-08-01', '2025-08-31', 1500.0, 1500.0, 'Paid', '2025-09-01'),
  ('INV-5019', 'ACC-106', 'SUB-210', '2025-09-01', '2025-09-16', '2025-09-01', '2025-09-30', 1500.0, 1500.0, 'Paid', '2025-09-14'),
  ('INV-5020', 'ACC-106', 'SUB-210', '2025-10-01', '2025-10-16', '2025-10-01', '2025-10-31', 1500.0, 1500.0, 'Paid', '2025-10-15'),
  ('INV-5021', 'ACC-106', 'SUB-210', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 1500.0, 0.0, 'Overdue', NULL),
  ('INV-5022', 'ACC-107', 'SUB-211', '2025-09-04', '2025-10-04', '2025-09-01', '2025-11-30', 5400.0, 5400.0, 'Paid', '2025-09-28'),
  ('INV-5023', 'ACC-108', 'SUB-212', '2025-09-16', '2025-10-01', '2025-09-01', '2025-09-30', 300.0, 300.0, 'Paid', '2025-09-25'),
  ('INV-5024', 'ACC-108', 'SUB-212', '2025-10-01', '2025-10-16', '2025-10-01', '2025-10-31', 300.0, 300.0, 'Paid', '2025-10-12'),
  ('INV-5025', 'ACC-108', 'SUB-212', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 300.0, 300.0, 'Paid', '2025-11-10'),
  ('INV-5026', 'ACC-109', 'SUB-213', '2025-10-02', '2025-11-01', '2025-10-01', '2025-11-30', 10000.0, 10000.0, 'Paid', '2025-10-29'),
  ('INV-5027', 'ACC-110', 'SUB-214', '2025-10-15', '2025-10-30', '2025-10-01', '2025-10-31', 2400.0, 2400.0, 'Paid', '2025-10-28'),
  ('INV-5028', 'ACC-110', 'SUB-214', '2025-11-01', '2025-11-16', '2025-11-01', '2025-11-30', 2400.0, 2400.0, 'Paid', '2025-11-14'),
  ('INV-5029', 'ACC-111', 'SUB-215', '2025-11-06', '2025-11-21', '2025-11-01', '2025-11-30', 600.0, 600.0, 'Paid', '2025-11-18'),
  ('INV-5030', 'ACC-112', 'SUB-216', '2025-11-19', '2025-12-19', '2025-11-01', '2025-11-30', 5500.0, 5500.0, 'Paid', '2025-12-05');

COMMIT;
