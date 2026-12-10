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
