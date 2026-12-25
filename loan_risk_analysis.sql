CREATE DATABASE loan_analytics;
USE loan_analytics;
CREATE DATABASE IF NOT EXISTS loan_analytics;
USE loan_analytics;

-- 1. Executive Portfolio KPI Summary
SELECT 
    COUNT(*) AS total_applications,
    SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) AS approved_loans,
    SUM(CASE WHEN TRIM(loan_status) = 'Rejected' THEN 1 ELSE 0 END) AS rejected_loans,
    ROUND(SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS approval_rate_pct,
    ROUND(AVG(loan_amount), 0) AS avg_loan_amount,
    ROUND(AVG(income_annum), 0) AS avg_annual_income,
    ROUND(AVG(cibil_score), 0) AS avg_cibil_score
FROM loan_applications;

-- 2. Approval Rate by CIBIL Score Tier (Primary Credit Risk Driver)
SELECT 
    CASE 
        WHEN cibil_score >= 750 THEN '1. Excellent (750+)'
        WHEN cibil_score >= 650 THEN '2. Good (650-749)'
        WHEN cibil_score >= 550 THEN '3. Fair (550-649)'
        ELSE '4. Poor (<550)'
    END AS cibil_tier,
    COUNT(*) AS total_applicants,
    SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) AS approved_count,
    ROUND(SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS approval_rate_pct,
    ROUND(AVG(loan_amount), 0) AS avg_loan_requested
FROM loan_applications
GROUP BY cibil_tier
ORDER BY cibil_tier;

-- 3. Loan-to-Income (LTI) Burden Impact on Approval Rate
SELECT 
    CASE 
        WHEN (loan_amount / NULLIF(income_annum, 0)) <= 2.0 THEN 'Low Burden (<= 2x Income)'
        WHEN (loan_amount / NULLIF(income_annum, 0)) <= 3.5 THEN 'Moderate Burden (2x - 3.5x)'
        ELSE 'High Burden (> 3.5x Income)'
    END AS lti_burden_tier,
    COUNT(*) AS total_applications,
    ROUND(SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS approval_rate_pct,
    ROUND(AVG(cibil_score), 0) AS avg_cibil_score
FROM loan_applications
GROUP BY lti_burden_tier
ORDER BY approval_rate_pct DESC;

-- 4. Collateral Coverage Ratio (Total Assets vs. Requested Loan Amount)
SELECT 
    CASE 
        WHEN (residential_assets_value + commercial_assets_value + luxury_assets_value + bank_asset_value) >= loan_amount 
            THEN 'Fully Collateralized (Assets >= Loan)'
        ELSE 'Under-Collateralized (Assets < Loan)'
    END AS collateral_status,
    COUNT(*) AS applicant_count,
    ROUND(SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS approval_rate_pct,
    ROUND(AVG(loan_amount), 0) AS avg_loan_amount
FROM loan_applications
GROUP BY collateral_status;

-- 5. Applicant Demographic Segment Analysis (CTE: Education & Self-Employment)
WITH demographic_summary AS (
    SELECT 
        TRIM(education) AS education_level,
        TRIM(self_employed) AS employment_type,
        COUNT(*) AS total_apps,
        SUM(CASE WHEN TRIM(loan_status) = 'Approved' THEN 1 ELSE 0 END) AS approved_apps,
        ROUND(AVG(income_annum), 0) AS avg_income,
        ROUND(AVG(loan_amount), 0) AS avg_loan_size
    FROM loan_applications
    GROUP BY TRIM(education), TRIM(self_employed)
)
SELECT 
    education_level,
    employment_type,
    total_apps,
    approved_apps,
    ROUND(approved_apps * 100.0 / total_apps, 2) AS approval_rate_pct,
    avg_income,
    avg_loan_size
FROM demographic_summary
ORDER BY approval_rate_pct DESC;

-- 6. Top 3 Largest Loan Applications per Loan Tenure (Window Function)
SELECT * FROM (
    SELECT 
        loan_id,
        loan_term,
        income_annum,
        loan_amount,
        cibil_score,
        (residential_assets_value + commercial_assets_value + luxury_assets_value + bank_asset_value) AS total_assets,
        TRIM(loan_status) AS loan_status,
        DENSE_RANK() OVER (PARTITION BY loan_term ORDER BY loan_amount DESC) AS tenure_loan_rank
    FROM loan_applications
) ranked_loans
WHERE tenure_loan_rank <= 3
ORDER BY loan_term, tenure_loan_rank;