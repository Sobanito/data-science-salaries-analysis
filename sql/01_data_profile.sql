-- Inspect available columns and confirm the size and period of the sample.
PRAGMA table_info(data_science_salaries);

SELECT
    COUNT(*) AS salary_records,
    MIN(work_year) AS first_year,
    MAX(work_year) AS last_year
FROM data_science_salaries;

-- Count unusable values in the fields used for the salary analysis.
SELECT
    COUNT(CASE WHEN salary_in_usd IS NULL THEN 1 END) AS missing_usd_salary,
    COUNT(CASE WHEN salary_in_usd <= 0 THEN 1 END) AS non_positive_usd_salary,
    COUNT(CASE WHEN NULLIF(TRIM(job_title), '') IS NULL THEN 1 END) AS missing_title,
    COUNT(CASE WHEN NULLIF(TRIM(experience_level), '') IS NULL THEN 1 END) AS missing_level
FROM data_science_salaries;

-- Find groups with identical values across the original CSV fields.
SELECT
    work_year,
    experience_level,
    employment_type,
    job_title,
    salary,
    salary_currency,
    salary_in_usd,
    employee_residence,
    remote_ratio,
    company_location,
    company_size,
    COUNT(*) AS records
FROM data_science_salaries
GROUP BY
    work_year, experience_level, employment_type, job_title, salary,
    salary_currency, salary_in_usd, employee_residence, remote_ratio,
    company_location, company_size
HAVING COUNT(*) > 1
ORDER BY records DESC, work_year, job_title;

-- Check salary data quality by year.
-- Identify missing, zero, and negative salaries.
SELECT work_year,
       COUNT(*)                                            as observations,
       COUNT(CASE WHEN salary_in_usd IS NULL THEN 1.0 END) as missing_salaries,
       COUNT(CASE WHEN salary_in_usd = 0 THEN 1.0 END)     as zero_salaries,
       COUNT(CASE WHEN salary_in_usd < 0 THEN 1.0 END)     AS negative_salaries
from data_science_salaries
GROUP BY work_year
ORDER BY work_year;

-- Calculate the number and percentage of additional records
-- across all repeated combinations of employment and salary attributes.
WITH repeated_groups AS (
    SELECT
        COUNT(*) - 1 AS additional_records,
        work_year,
        experience_level,
        employment_type,
        job_title,
        salary,
        salary_currency,
        salary_in_usd,
        employee_residence,
        remote_ratio,
        company_location,
        company_size
    FROM data_science_salaries
    GROUP BY
        work_year,
        experience_level,
        employment_type,
        job_title,
        salary,
        salary_currency,
        salary_in_usd,
        employee_residence,
        remote_ratio,
        company_location,
        company_size
    HAVING COUNT(*) > 1
)
SELECT
    SUM(additional_records) AS sum_of_additional_records,
    ROUND(
        100.0 * SUM(additional_records) /
        (SELECT COUNT(*) FROM data_science_salaries),
        1
    ) AS percentage
FROM repeated_groups;
