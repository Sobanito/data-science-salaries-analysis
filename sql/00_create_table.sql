-- Run only when setting up a new database for CSV import.
CREATE TABLE IF NOT EXISTS data_science_salaries (
    id INTEGER PRIMARY KEY,
    work_year INTEGER,
    experience_level TEXT,
    employment_type TEXT,
    job_title TEXT,
    salary INTEGER,
    salary_currency TEXT,
    salary_in_usd INTEGER,
    employee_residence TEXT,
    remote_ratio INTEGER,
    company_location TEXT,
    company_size TEXT
);
