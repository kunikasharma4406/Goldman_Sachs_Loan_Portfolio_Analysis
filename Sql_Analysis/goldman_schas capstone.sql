use goldman_sachs;

truncate table customer;
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customer.csv'
into table customer
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 lines
(customer_id, emp_title, emp_length, home_ownership, @ai, @aij,
verification_status, zip_code, addr_state, @acb, @tcb)
set annual_inc = nullif(@ai, ''), annual_inc_joint = nullif(@aij, ''),
avg_cur_bal = nullif(@acb, ''), Tot_cur_bal = nullif(@tcb, '');


truncate table loan;
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/loan.csv'
into table loan
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 lines
(loan_id, customer_id, loan_status, @la, state, @fa, term, @ir, @inst, grade,
issue_d, issue_date, @iy, pymnt_plan, type, purpose, description, notes)
set loan_amount = nullif(@la, ''), funded_amount = nullif(@fa, ''),
int_rate = nullif(@ir, ''), installment = nullif(@inst, ''), issue_year = nullif(@iy, '');


select count(*) from loan;

select count(*),
count(distinct loan_id)
from loan;

select count(*),
count(distinct customer_id)
from customer;

select count(*)
from state_region;

CREATE TABLE loan_purposes_fixed
 (purpose VARCHAR(100));

INSERT INTO loan_purposes_fixed (purpose)
VALUES
('other'),
('car'),
('medical'),
('debt_consolidation'),
('vacation'),
('house'),
('renewable_energy'),
('credit_card'),
('small_business'),
('moving'),
('wedding'),
('major_purchase'),
('home_improvement');

SELECT COUNT(*) AS total_purposes
FROM loan_purposes_fixed;

SELECT * FROM loan_purposes_fixed;

SELECT
    'loan' AS table_name,
    COUNT(*) AS total_rows,
    SUM(loan_id IS NULL) AS loan_id_null,
    SUM(customer_id IS NULL) AS customer_id_null,
    SUM(loan_status IS NULL) AS loan_status_null,
    SUM(loan_amount IS NULL) AS loan_amount_null,
    SUM(funded_amount IS NULL) AS funded_amount_null,
    SUM(term IS NULL) AS term_null,
    SUM(int_rate IS NULL) AS int_rate_null,
    SUM(installment IS NULL) AS installment_null,
    SUM(grade IS NULL) AS grade_null,
    SUM(issue_d IS NULL) AS issue_d_null,
    SUM(state IS NULL) AS state_null,
    SUM(purpose IS NULL) AS purpose_null
FROM loan;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT loan_id) AS unique_loan_ids
FROM loan;

SELECT
    'customer' AS table_name,
    COUNT(*) AS total_rows,
    SUM(customer_id IS NULL) AS customer_id_null,
    SUM(emp_title IS NULL) AS emp_title_null,
    SUM(emp_length IS NULL) AS emp_length_null,
    SUM(home_ownership IS NULL) AS home_ownership_null,
    SUM(annual_inc IS NULL) AS annual_inc_null,
    SUM(verification_status IS NULL) AS verification_status_null,
    SUM(zip_code IS NULL) AS zip_code_null,
    SUM(addr_state IS NULL) AS addr_state_null
FROM customer;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids
FROM customer;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT state) AS unique_states
FROM state_region;

SELECT
    SUM(state IS NULL) AS state_null,
    SUM(subregion IS NULL) AS subregion_null,
    SUM(region IS NULL) AS region_null
FROM state_region;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purpose) AS unique_purposes
FROM loan_purposes_fixed;

SELECT
    SUM(purpose IS NULL) AS purpose_null
FROM loan_purposes_fixed;

describe loan;

SELECT issue_d, issue_date, issue_year
FROM loan
LIMIT 10;

SELECT DISTINCT term
FROM loan;

ALTER TABLE loan
ADD COLUMN issue_date_clean DATE,
ADD COLUMN term_months INT;

SET SQL_SAFE_UPDATES = 0;

SELECT
    issue_d,
    TRIM(issue_d) AS cleaned_text,
    LENGTH(issue_d) AS text_length,
    STR_TO_DATE(TRIM(issue_d), '%b-%y') AS converted_date
FROM loan
LIMIT 20;

SELECT
    STR_TO_DATE('Jun-13', '%b-%y') AS test_date,
    STR_TO_DATE('2013-06-01', '%Y-%m-%d') AS second_test;
    
    SELECT
    issue_d,
    STR_TO_DATE(
        CONCAT(
            '20',
            RIGHT(issue_d, 2),
            '-',
            CASE LEFT(issue_d, 3)
                WHEN 'Jan' THEN '01'
                WHEN 'Feb' THEN '02'
                WHEN 'Mar' THEN '03'
                WHEN 'Apr' THEN '04'
                WHEN 'May' THEN '05'
                WHEN 'Jun' THEN '06'
                WHEN 'Jul' THEN '07'
                WHEN 'Aug' THEN '08'
                WHEN 'Sep' THEN '09'
                WHEN 'Oct' THEN '10'
                WHEN 'Nov' THEN '11'
                WHEN 'Dec' THEN '12'
            END,
            '-01'
        ),
        '%Y-%m-%d'
    ) AS converted_date
FROM loan
LIMIT 15;

UPDATE loan
SET issue_date_clean =
    STR_TO_DATE(
        CONCAT(
            '20',
            RIGHT(issue_d, 2),
            '-',
            CASE LEFT(issue_d, 3)
                WHEN 'Jan' THEN '01'
                WHEN 'Feb' THEN '02'
                WHEN 'Mar' THEN '03'
                WHEN 'Apr' THEN '04'
                WHEN 'May' THEN '05'
                WHEN 'Jun' THEN '06'
                WHEN 'Jul' THEN '07'
                WHEN 'Aug' THEN '08'
                WHEN 'Sep' THEN '09'
                WHEN 'Oct' THEN '10'
                WHEN 'Nov' THEN '11'
                WHEN 'Dec' THEN '12'
            END,
            '-01'
        ),
        '%Y-%m-%d'
    )
WHERE issue_d IS NOT NULL;

SELECT
    issue_d,
    issue_date_clean
FROM loan
LIMIT 20;

UPDATE loan
SET term_months = CAST(
    REPLACE(TRIM(term), ' months', '') AS UNSIGNED
)
WHERE term IS NOT NULL;

SELECT DISTINCT term, term_months
FROM loan
ORDER BY term_months;

SELECT DISTINCT type
FROM loan;

UPDATE loan
SET type = TRIM(UPPER(type))
WHERE type IS NOT NULL;


SELECT
    issue_d,
    STR_TO_DATE(issue_d, '%b-%y') AS converted_date
FROM loan
LIMIT 15;


UPDATE customer
SET emp_title = UPPER(TRIM(emp_title))
WHERE emp_title IS NOT NULL;

SELECT DISTINCT emp_title
FROM customer
LIMIT 30;

SELECT DISTINCT emp_length
FROM customer
ORDER BY emp_length;

ALTER TABLE customer
ADD COLUMN emp_length_years INT;

UPDATE customer
SET emp_length_years =
CASE
    WHEN TRIM(emp_length) = '< 1 year' THEN 0
    WHEN TRIM(emp_length) = '10+ years' THEN 10
    WHEN TRIM(emp_length) REGEXP '^[0-9]+'
    THEN CAST(SUBSTRING_INDEX(TRIM(emp_length), ' ', 1) AS UNSIGNED)
    ELSE NULL
END;

SELECT DISTINCT
    emp_length,
    emp_length_years
FROM customer
ORDER BY emp_length_years;

SELECT
    COUNT(*) AS total_rows,
    SUM(annual_inc IS NULL) AS null_values,
    MIN(annual_inc) AS minimum_income,
    MAX(annual_inc) AS maximum_income,
    ROUND(AVG(annual_inc), 2) AS average_income
FROM customer;

SELECT annual_inc
FROM customer
WHERE annual_inc > 500000
ORDER BY annual_inc DESC
LIMIT 20;

SELECT COUNT(*) AS high_income_records
FROM customer
WHERE annual_inc > 500000;

SELECT
    MIN(annual_inc) AS Q1,
    MAX(annual_inc) AS Q3
FROM (
    SELECT
        annual_inc,
        NTILE(4) OVER (ORDER BY annual_inc) AS quartile
    FROM customer
    WHERE annual_inc IS NOT NULL
) AS income_data
WHERE quartile IN (1, 3);

SELECT
    MAX(CASE WHEN quartile = 1 THEN annual_inc END) AS Q1,
    MAX(CASE WHEN quartile = 3 THEN annual_inc END) AS Q3
FROM (
    SELECT
        annual_inc,
        NTILE(4) OVER (ORDER BY annual_inc) AS quartile
    FROM customer
    WHERE annual_inc IS NOT NULL
) AS income_data;

SELECT
    quartile,
    MIN(annual_inc) AS min_income,
    MAX(annual_inc) AS max_income
FROM (
    SELECT
        annual_inc,
        NTILE(4) OVER (ORDER BY annual_inc) AS quartile
    FROM customer
    WHERE annual_inc IS NOT NULL
) AS t
GROUP BY quartile
ORDER BY quartile;

SELECT COUNT(*) AS outlier_count
FROM customer
WHERE annual_inc > 166472;

ALTER TABLE customer
ADD COLUMN annual_inc_clean DOUBLE;

UPDATE customer
SET annual_inc_clean =
    CASE
        WHEN annual_inc IS NULL THEN NULL
        WHEN annual_inc > 166472 THEN 166472
        ELSE annual_inc
    END;
    
    SELECT
    MIN(annual_inc_clean) AS min_income,
    MAX(annual_inc_clean) AS max_income,
    SUM(annual_inc_clean IS NULL) AS null_values,
    SUM(annual_inc_clean = 166472) AS capped_records
FROM customer;

SELECT
    COUNT(DISTINCT notes) AS unique_notes,
    COUNT(*) AS total_rows
FROM loan;

ALTER TABLE loan
DROP COLUMN notes;

SELECT
    COUNT(*) AS total_rows,
    SUM(issue_date_clean IS NULL) AS missing_dates,
    SUM(term_months IS NULL) AS missing_terms,
    COUNT(DISTINCT term_months) AS different_terms
FROM loan;

SELECT
    COUNT(*) AS matched_records,
    COUNT(DISTINCT l.customer_id) AS unique_customers
FROM loan l
INNER JOIN customer c
    ON l.customer_id = c.customer_id;
    
    SELECT
    COUNT(*) AS matched_records,
    COUNT(DISTINCT l.state) AS unique_states
FROM loan l
INNER JOIN state_region sr
    ON l.state = sr.state;
    
    
   -- Analyzing borrower distribution, income levels and credit quality across geographical regions.
WITH customer_region AS (    SELECT        sr.region,    
    COUNT(DISTINCT c.customer_id) AS unique_customers,     
    ROUND(AVG(c.annual_inc), 2) AS avg_annual_income   
    FROM customer c  
    JOIN state_region sr     
    ON c.addr_state = sr.state   
    GROUP BY sr.region),loan_region AS 
    (SELECT        sr.region,       
    COUNT(l.loan_id) AS total_loans,    
    SUM(CASE WHEN l.grade IN ('A', 'B') THEN 1 ELSE 0 END) AS prime_loans,   
    SUM(CASE WHEN l.grade IN ('E', 'F', 'G') THEN 1 ELSE 0 END) AS subprime_loans   
    FROM loan l   
    JOIN customer c ON l.customer_id = c.customer_id   
    JOIN state_region sr ON c.addr_state = sr.state 
    GROUP BY sr.region)
SELECT cr.region, cr.unique_customers, cr.avg_annual_income,   
 ROUND(lr.prime_loans * 100.0 / NULLIF(lr.total_loans, 0), 2) AS prime_share_pct,   
 ROUND(lr.subprime_loans * 100.0 / NULLIF(lr.total_loans, 0), 2) AS subprime_share_pct,  
 RANK() OVER (ORDER BY lr.prime_loans * 100.0 / NULLIF(lr.total_loans, 0) DESC  
 ) AS prime_share_rank FROM customer_region cr 
 JOIN loan_region lr ON cr.region = lr.region ORDER BY prime_share_rank;
 
 -- Evaluating loan status distribution, overall portfolio quality and repayment outcomes.
SELECT loan_status,  
  COUNT(*) AS total_loans,  
  ROUND(COUNT(*) * 100.0 /(SELECT COUNT(*) FROM loan),2) AS loan_percentage 
  FROM loan GROUP BY loan_status 
  ORDER BY total_loans DESC;
  
-- PORTFOLIO RISK METRICS 
WITH loan_metrics AS (
SELECT COUNT(*) AS total_loans, 
SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) AS bad_loans,    
  SUM(CASE WHEN loan_status IN ('Fully Paid', 'Charged Off') THEN 1 ELSE 0 END) AS resolved_loans,        
  SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS resolved_bad_loans   
  FROM loan) 
  SELECT total_loans, bad_loans,   
  ROUND(bad_loans * 100.0 / total_loans, 2) AS overall_bad_loan_rate, resolved_loans,   
  ROUND(resolved_bad_loans * 100.0 / NULLIF(resolved_loans, 0), 2 ) AS resolved_bad_loan_rate
  FROM loan_metrics;
  
  select
  count(*) as total_rows,
  count(distinct loan_id) as unique_loan_ids
  from loan;
  
 -- Classifying loans into High, Medium and Low risk categories using borrower income, loan grade and repayment burden.
WITH customer_income AS (  
  SELECT customer_id, annual_inc,      
  NTILE(5) OVER (ORDER BY annual_inc) AS income_band  
  FROM customer    WHERE annual_inc IS NOT NULL), 
  risk_data AS ( 
  SELECT l.loan_id, l.loan_status, l.funded_amount,     
  CASE WHEN (CASE WHEN l.grade IN ('E','F','G') THEN 1 ELSE 0 END + CASE WHEN ci.income_band = 1 THEN 1 ELSE 0 END +
  CASE WHEN l.loan_amount > 20000 OR (l.installment * 12.0 /NULLIF(ci.annual_inc, 0)) * 100 > 15 THEN 1 ELSE 0 END) = 3 THEN 'High'     
  WHEN (CASE WHEN l.grade IN ('E','F','G') THEN 1 ELSE 0 END              
  + CASE WHEN ci.income_band = 1 THEN 1 ELSE 0 END       
  + CASE WHEN l.loan_amount > 20000 OR (l.installment * 12.0 /NULLIF(ci.annual_inc, 0)) * 100 > 15 THEN 1 ELSE 0 END) = 2 THEN 'Medium'   
  ELSE 'Low'       
  END AS risk_flag   
  FROM loan l   
  JOIN customer_income ci 
  ON l.customer_id = ci.customer_id)
  SELECT rd.risk_flag, 
  COUNT(*) AS loan_count,   
  ROUND(SUM(rd.funded_amount), 2) AS total_funded_amount,   
  ROUND(AVG(CASE WHEN rd.loan_status IN ('Charged Off','Default') THEN 1.0 ELSE 0.0 END) * 100, 2) AS bad_loan_rate
  FROM risk_data rd
  GROUP BY rd.risk_flag
  ORDER BY CASE rd.risk_flag WHEN 'High' THEN 1 WHEN 'Medium' THEN 2 WHEN 'Low' THEN 3 END;
  
 -- Identifying geographical variations in credit risk and evaluating whether higher-risk states are charged higher interest rates.
 WITH state_performance AS (   
  SELECT state,        
  COUNT(*) AS total_loans,      
  SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) AS bad_loans,      
  Round(SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS bad_loan_rate,     
  ROUND(AVG(loan_amount), 2) AS avg_loan_amount,    
  ROUND(AVG(int_rate), 2) AS avg_interest_rate   
  FROM loan    WHERE state IS NOT NULL  
  GROUP BY state    
  HAVING COUNT(*) >= 500),ranked_states AS (  
  SELECT *,
  ROW_NUMBER() OVER (ORDER BY bad_loan_rate ASC) AS safest_rank,       
  ROW_NUMBER() OVER (ORDER BY bad_loan_rate DESC) AS riskiest_rank   
  FROM state_performance)
  SELECT state, total_loans, bad_loans, bad_loan_rate, avg_loan_amount, avg_interest_rate,   
  CASE WHEN safest_rank <= 5 THEN 'Safest 5' 
  WHEN riskiest_rank <= 5 THEN 'Riskiest 5'    
  END AS state_category 
  FROM ranked_states
  WHERE safest_rank <= 5 OR riskiest_rank <= 5 
  ORDER BY bad_loan_rate;

-- Analyzing annual loan growth, funded amount trends and changes in borrowing demand across loan purposes.
WITH yearly_loans AS (  
  SELECT issue_year,        
  COUNT(*) AS total_loans, 
  SUM(funded_amount) AS total_funded_amount   
  FROM loan  
  WHERE issue_year IS NOT NULL  
  GROUP BY issue_year), 
  growth AS (   
  SELECT issue_year, total_loans, total_funded_amount,       
  LAG(total_loans) OVER (ORDER BY issue_year) AS previous_year_loans,      
  LAG(total_funded_amount) OVER (ORDER BY issue_year) AS previous_year_funded   
  FROM yearly_loans)
  SELECT issue_year, total_loans, 
  ROUND(total_funded_amount, 2) AS total_funded_amount,  
  ROUND((total_loans - previous_year_loans) * 100.0 / NULLIF(previous_year_loans, 0), 2    ) AS loan_growth_pct,
  ROUND((total_funded_amount - previous_year_funded) * 100.0 / NULLIF(previous_year_funded, 0), 2) AS funded_amount_growth_pct
  FROM growth ORDER BY issue_year;
  #Part B
  WITH purpose_growth AS (  
  SELECT purpose,        
  SUM(CASE WHEN issue_year = 2015 THEN funded_amount ELSE 0 END) AS funded_2015,       
  SUM(CASE WHEN issue_year = 2019 THEN funded_amount ELSE 0 END) AS funded_2019   
  FROM loan 
  WHERE issue_year IN (2015, 2019)  
  GROUP BY purpose)
  SELECT purpose,   
  ROUND(funded_2015, 2) AS funded_2015,    
  ROUND(funded_2019, 2) AS funded_2019,  
  ROUND((funded_2019 - funded_2015)* 100.0 / NULLIF(funded_2015, 0),2) AS growth_percentage
  FROM purpose_growth
  WHERE funded_2015 > 0 ORDER BY growth_percentage DESC;
  
  -- Evaluating repayment performance across borrower home ownership and income verification categories.
SELECT c.home_ownership,    
COUNT(l.loan_id) AS total_loans, 
ROUND(AVG(l.loan_amount), 2) AS avg_loan_amount,   
ROUND(SUM(CASE WHEN l.loan_status = 'Fully Paid' THEN 1 ELSE 0 END) * 100.0 / COUNT(l.loan_id), 2) AS repayment_rate,   
ROUND(SUM(CASE WHEN l.loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) * 100.0 / COUNT(l.loan_id), 2) AS bad_loan_rate
FROM loan l
JOIN customer c ON l.customer_id = c.customer_id
GROUP BY c.home_ownership
ORDER BY total_loans DESC;
SELECT c.verification_status,    
COUNT(l.loan_id) AS total_loans,   
 ROUND(AVG(l.loan_amount), 2) AS avg_loan_amount,   
ROUND(SUM(CASE WHEN l.loan_status = 'Fully Paid' THEN 1 ELSE 0 END) * 100.0 / COUNT(l.loan_id), 2) AS repayment_rate,    
ROUND(SUM(CASE WHEN l.loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) * 100.0 / COUNT(l.loan_id), 2) AS bad_loan_rate
FROM loan l
JOIN customer c ON l.customer_id = c.customer_id
GROUP BY c.verification_status
ORDER BY bad_loan_rate DESC;

-- Evaluating how loan pricing varies across credit grades, loan purposes and geographical regions.
SELECT  grade,  
COUNT(*) AS total_loans,   
ROUND(AVG(int_rate), 2) AS avg_interest_rate
FROM loan
GROUP BY grade
ORDER BY grade;
#Part B — Average interest rate by purpose
SELECT purpose,    
COUNT(*) AS total_loans, 
ROUND(AVG(int_rate), 2) AS avg_interest_rate
FROM loan
GROUP BY purpose
ORDER BY avg_interest_rate DESC;
#Part C — Average interest rate by region
SELECT sr.region,   
COUNT(l.loan_id) AS total_loans,  
ROUND(AVG(l.int_rate), 2) AS avg_interest_rate
FROM loan l
JOIN customer c   
ON l.customer_id = c.customer_id
JOIN state_region sr   
ON c.addr_state = sr.state
GROUP BY sr.region
ORDER BY avg_interest_rate DESC;
#Part D — Interest rate vs bad-loan rate by grade
SELECT grade,  
COUNT(*) AS total_loans,   
ROUND(AVG(int_rate), 2) AS avg_interest_rate, 
SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) AS bad_loans,   
ROUND(SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS bad_loan_rate
FROM loan
GROUP BY grade
ORDER BY grade;

-- Evaluating loan purpose demand, funding concentration and credit risk to identify opportunities for portfolio optimization.
WITH purpose_analysis AS (  
  SELECT purpose,     
  COUNT(*) AS total_loans,      
  SUM(funded_amount) AS total_funded_amount,  
  SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) AS bad_loans,    
  SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN funded_amount ELSE 0 END) AS bad_loan_funded_amount  
  FROM loan   
  GROUP BY purpose),
  purpose_metrics AS ( 
  SELECT *,   
  ROUND(bad_loans * 100.0 / NULLIF(total_loans, 0), 2) AS bad_loan_rate,      
  ROUND(bad_loan_funded_amount * 100.0 /NULLIF(SUM(bad_loan_funded_amount) OVER (), 0), 2) AS share_of_total_principal_lost, 
  RANK() OVER (ORDER BY total_loans DESC) AS loan_count_rank, 
  RANK() OVER (ORDER BY total_funded_amount DESC) AS funded_amount_rank  
  FROM purpose_analysis)
  SELECT purpose, total_loans, loan_count_rank,  
  ROUND(total_funded_amount, 2) AS total_funded_amount, funded_amount_rank, bad_loans, bad_loan_rate,  
  ROUND(bad_loan_funded_amount, 2) AS bad_loan_funded_amount, share_of_total_principal_lost
  FROM purpose_metrics
  ORDER BY loan_count_rank;
  
  -- Examining how borrower income levels influence loan characteristics, repayment burden and credit risk.
SELECT    income_band,   
 COUNT(*) AS total_loans,  
 ROUND(AVG(loan_amount), 2) AS avg_loan_amount,  
 ROUND(AVG(int_rate), 2) AS avg_interest_rate,   
 ROUND(AVG(estimated_pti), 2) AS avg_estimated_pti_pct,  
 ROUND(SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END) * 100.0 /COUNT(*), 2) AS bad_loan_rate
 FROM (SELECT l.loan_id, l.loan_amount, l.int_rate, l.installment, l.loan_status,       
 NTILE(5) OVER (ORDER BY c.annual_inc) AS income_band,    
 (l.installment / (c.annual_inc / 12.0)) * 1 AS estimated_pti   
 FROM loan l   
 JOIN customer c ON l.customer_id = c.customer_id  
 WHERE c.annual_inc IS NOT NULL   
 AND c.annual_inc > 0) AS borrower_data
 GROUP BY income_band
 ORDER BY income_band;
 
-- Identifying overdue loans, prioritising delinquency severity and quantifying outstanding credit exposure
WITH delinquent_loans AS (  
SELECT l.loan_id, l.customer_id, l.state, l.grade, l.loan_amount, l.funded_amount, l.installment, l.loan_status,      
ROUND((l.installment / (c.annual_inc / 12.0)) * 100, 2) AS estimated_pti,   
CASE WHEN l.loan_status = 'Late (31-120 days)' THEN 1 WHEN l.loan_status = 'Late (16-30 days)' THEN 2      
      WHEN l.loan_status = 'In Grace Period' THEN 3       
      END AS severity_priority   
      FROM loan l  
      JOIN customer c ON l.customer_id = c.customer_id  
      WHERE l.loan_status IN ('In Grace Period', 'Late (16-30 days)', 'Late (31-120 days)')  
      AND c.annual_inc > 0),ranked_loans AS ( 
      SELECT *,       
      DENSE_RANK() OVER (PARTITION BY state          
      ORDER BY severity_priority ASC,        
      funded_amount DESC) AS state_rank  
      FROM delinquent_loans)
      SELECT customer_id, state, grade, loan_amount, installment, estimated_pti, loan_status, funded_amount, state_rank
      FROM ranked_loans
      WHERE state_rank <= 10
      ORDER BY state, state_rank;
      SELECT loan_status,  
      COUNT(*) AS total_delinquent_loans,  
      ROUND(SUM(funded_amount), 2) AS total_funded_amount_at_risk,   
      ROUND(AVG(funded_amount), 2) AS avg_funded_amount
      FROM loan
      WHERE loan_status IN ('In Grace Period', 'Late (16-30 days)','Late (31-120 days)')
      GROUP BY loan_status
      ORDER BY CASE loan_status      
      WHEN 'Late (31-120 days)' THEN 1    
      WHEN 'Late (16-30 days)' THEN 2      
      WHEN 'In Grace Period' THEN 3 END;

select issue_d, issue_date 
from loan 
limit 5;


select issue_d, issue_date, issue_date_clean
from loan 
limit 5;

select count(*) 
from loan 
where issue_date_clean is null;

