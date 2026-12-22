-- 1. How many records and what average salary does each year have?
SELECT
    work_year,
    COUNT(*) AS salary_records,
    ROUND(AVG(salary_in_usd), 2) AS avg_salary_usd
FROM data_science_salaries
WHERE salary_in_usd > 0
    AND work_year IS NOT NULL
GROUP BY work_year
ORDER BY work_year;

-- 2. How do salaries compare across experience levels?
WITH normalized_levels AS (
    SELECT
        CASE TRIM(experience_level)
            WHEN 'EN' THEN 'Junior'
            WHEN 'MI' THEN 'Mid'
            WHEN 'SE' THEN 'Senior'
            WHEN 'EX' THEN 'Lead'
            ELSE TRIM(experience_level)
        END AS experience_level,
        salary_in_usd
    FROM data_science_salaries
    WHERE salary_in_usd > 0
        AND NULLIF(TRIM(experience_level), '') IS NOT NULL
)
SELECT
    experience_level,
    COUNT(*) AS salary_records,
    ROUND(AVG(salary_in_usd), 2) AS avg_salary_usd,
    MIN(salary_in_usd) AS min_salary_usd,
    MAX(salary_in_usd) AS max_salary_usd
FROM normalized_levels
GROUP BY experience_level
ORDER BY CASE experience_level
    WHEN 'Junior' THEN 1
    WHEN 'Mid' THEN 2
    WHEN 'Senior' THEN 3
    WHEN 'Lead' THEN 4
    ELSE 5
END, experience_level;

-- 3. Which job titles have the highest average among titles with 10+ records?
SELECT
    TRIM(job_title) AS title,
    COUNT(*) AS salary_records,
    ROUND(AVG(salary_in_usd), 2) AS avg_salary_usd
FROM data_science_salaries
WHERE salary_in_usd > 0
    AND NULLIF(TRIM(job_title), '') IS NOT NULL
GROUP BY TRIM(job_title)
HAVING COUNT(*) >= 10
ORDER BY avg_salary_usd DESC, title
LIMIT 10;

-- 4. How are salary records distributed across USD salary bands?
SELECT CASE
           WHEN salary_in_usd IS NULL THEN 'Unknown'
           WHEN salary_in_usd < 50000 THEN '< 50 k'
           WHEN salary_in_usd < 100000 THEN '50-100 k'
           ELSE '100 k or more'
           END                                                                   AS salary_band,
       COUNT(*)                                                                  AS observations,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM data_science_salaries), 1) AS percentage
FROM data_science_salaries
GROUP BY salary_band
ORDER BY CASE salary_band
    WHEN '100 k or more' THEN 1
    WHEN '50-100 k'     THEN 2
    WHEN '< 50 k'       THEN 3
    ELSE 4
END ASC;

-- 5. What share of salary records reached $100,000 or more each year?
SELECT work_year, COUNT(*) AS total_records, COUNT(CASE WHEN salary_in_usd >= 100000 THEN 1.0 END) AS records_at_or_above_100k, ROUND(100.0 * COUNT(CASE WHEN salary_in_usd >= 100000 THEN 1.0 END) / COUNT(*), 1) AS percentage
FROM data_science_salaries
GROUP BY work_year
ORDER BY work_year;

-- 6. How did the share of salary records at or above $100,000
--    change from 2021 to 2022, in percentage points?
WITH yearly_shares AS (SELECT work_year,
                              COUNT(*)                                                                           AS total_records,
                              COUNT(CASE WHEN salary_in_usd >= 100000 THEN 1.0 END)                              AS records_at_or_above_100k,
                              ROUND(100.0 * COUNT(CASE WHEN salary_in_usd >= 100000 THEN 1.0 END) / COUNT(*),
                                    1)                                                                           AS percentage
                       FROM data_science_salaries
                       WHERE work_year = 2021
                          OR work_year = 2022
                       GROUP BY work_year)
SELECT ROUND((SELECT percentage
        FROM yearly_shares
        WHERE work_year = 2022) - (SELECT percentage FROM yearly_shares WHERE work_year = 2021), 1) AS change_pp;

-- 7. How do salaries above $300,000 affect the mean and median?
-- Compare the full dataset with salaries up to $300,000.
SELECT 'All records'                   AS dataset,
       COUNT(*)                        AS observations,
       ROUND(AVG(salary_in_usd), 2)    AS avg_salary,
       ROUND(MEDIAN(salary_in_usd), 2) AS median_salary
FROM data_science_salaries
UNION ALL
SELECT 'Salaries up to 300k'           AS dataset,
       COUNT(*)                        AS observations,
       ROUND(AVG(salary_in_usd), 2)    AS avg_salary,
       ROUND(MEDIAN(salary_in_usd), 2) AS median_salary
FROM data_science_salaries
WHERE salary_in_usd <= 300000;

-- 8. Which salaries are potential outliers according to the IQR method?
-- Flag salaries outside 1.5 times the IQR below Q1 or above Q3.
WITH ranked_salaries AS (SELECT salary_in_usd,
                                ROW_NUMBER() OVER (ORDER BY salary_in_usd) AS row_num
                         FROM data_science_salaries),
     quartiles AS (SELECT MAX(CASE WHEN row_num = 152 THEN salary_in_usd END) AS q1,
                          MAX(CASE WHEN row_num = 304 THEN salary_in_usd END) AS q2,
                          MAX(CASE WHEN row_num = 456 THEN salary_in_usd END) AS q3
                   FROM ranked_salaries),
     bounds AS (SELECT (q3 - q1)              AS IQR,
                       (q1 - 1.5 * (q3 - q1)) AS lower_bound,
                       (q3 + 1.5 * (q3 - q1)) AS upper_bound
                FROM quartiles)
SELECT salary_in_usd, lower_bound, upper_bound
FROM bounds
         CROSS JOIN data_science_salaries
WHERE salary_in_usd < lower_bound OR salary_in_usd > upper_bound;

-- 9. Which job titles have the highest median salaries in USD?
-- Include only job titles with at least 10 records.
SELECT job_title,
       COUNT(*)                     AS observations,
       ROUND(AVG(salary_in_usd), 2) AS avg_salary,
       ROUND(MEDIAN(salary_in_usd), 2) median_salary
FROM data_science_salaries
GROUP BY job_title
HAVING observations >= 10
ORDER BY median_salary DESC;

-- 10. What percentage of employees live in a different country
--     from their employer's location?
SELECT COUNT(*) AS total_records,
       COUNT(CASE WHEN employee_residence <> company_location THEN 1 END)
           AS cross_border_records,
       ROUND(100.0 * COUNT(CASE WHEN employee_residence <> company_location THEN 1 END)
           / COUNT(*), 2) AS cross_border_percentage
FROM data_science_salaries;

-- 11. How are remote work arrangements distributed among
--     employees living in a different country from their employer?
SELECT remote_ratio,
       COUNT(*)                                                                    AS observations,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*)
                                 FROM data_science_salaries
                                 WHERE employee_residence <> company_location), 2) AS percentage
FROM data_science_salaries
WHERE employee_residence <> company_location
GROUP BY remote_ratio
ORDER BY observations DESC
