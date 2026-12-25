Credit Risk and Loan Portfolio Analytics (SQL and Power BI)

An end-to-end Data Analytics project analyzing 4,269 borrower loan applications using MySQL and Microsoft Power BI to identify key credit risk drivers, approval trends across CIBIL score tiers, and tenure-based lending patterns.

Dataset and Portfolio Overview
- Total Applications Analyzed: 4,269
- Overall Approval Rate: 62.22%
- Total Loan Volume: 65 Billion
- Average Applicant CIBIL Score: 599.94

Key Business Insights
- CIBIL Score as Primary Approval Driver: Applicants in the Excellent (750+), Good (650 to 749), and Fair (550 to 649) tiers achieved near-100% approval rates, while applicants below 550 experienced high rejection rates regardless of income or collateral assets.
- Tenure Impact on Approval: Shorter loan tenures (2 to 6 months) maintained higher approval consistency compared to longer repayment durations.
- Demographic Neutrality: Education level (Graduate vs. Not Graduate) and self-employment status showed minimal variance in approval rates when normalized for CIBIL score.

Tools and Techniques Used
- MySQL: Data cleaning, KPI aggregation, CASE-based risk segmentation, Common Table Expressions (CTEs), and window functions (DENSE_RANK) to rank high-value loans across tenures.
- Power BI: Power Query transformations (trimming whitespace, conditional CIBIL tiering, custom Total Assets calculation), DAX measures (Approval Rate %), and interactive executive dashboarding with demographic slicers.

Repository Files
- loan_risk_analysis.sql: Complete MySQL business analysis queries
- credit_risk_dashboard.pbix: Interactive Power BI Desktop report file
- dashboard_preview.png: Executive dashboard screenshot
