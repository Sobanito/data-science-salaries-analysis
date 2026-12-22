# Data Science Salaries Analysis
An exploratory SQL project using SQLite and DataGrip to compare reported salaries by work year, experience level, and job title.

## Data

The [Data Science Job Salaries dataset](https://www.kaggle.com/datasets/ruchi798/data-science-job-salaries) provides `ds_salaries.csv`, with 607 salary records from 2020–2022. Each row represents a salary record. All comparisons use the USD amounts supplied by the dataset.

## Project structure

| File | Purpose |
| --- | --- |
| [`sql/00_create_table.sql`](sql/00_create_table.sql) | Create the target table for a fresh import. |
| [`sql/01_data_profile.sql`](sql/01_data_profile.sql) | Inspect columns, count records, check key fields, and flag identical records. |
| [`sql/02_salary_analysis.sql`](sql/02_salary_analysis.sql) | Compare salaries by year, experience level, and job title. |

## Run in DataGrip

1. Connect to an SQLite database. If you already have the course database with a populated `data_science_salaries` table, skip to step 3.
2. For a fresh database, run `00_create_table.sql`. [Import the CSV](https://www.jetbrains.com/help/datagrip/use-files-tool-window.html#import-data-from-files-to-database-tables) into the existing `data_science_salaries` table using the first row as headers. Map the 11 named fields by header, leave the unnamed CSV index unmapped, and let SQLite generate `id`.
3. Open `01_data_profile.sql`, select your SQLite connection in the editor, and run each statement. Expect 607 rows for the original file.
4. Run each statement in `02_salary_analysis.sql` against the same connection.

## Data Quality

The dataset was checked for missing and invalid salary values across all three years (2020–2022).

- Total records analyzed: **607**
- Missing salaries: **0**
- Zero salaries: **0**
- Negative salaries: **0**

All salary records contained positive values in USD.

### Potential duplicates

The analysis identified **29 groups of identical records** across all 11 salary and employment attributes.

- Additional records beyond the first occurrence: **42**
- Percentage of all records: **6.9%**

All records were retained because different individuals may share identical salary and employment characteristics. The dataset lacks a unique identifier that would allow duplicate records to be confirmed.

## Initial findings

| Year | Salary records | Average salary (USD) |
| --- | ---: | ---: |
| 2020 | 72 | 95,813.00 |
| 2021 | 217 | 99,853.79 |
| 2022 | 318 | 124,522.01 |

- In this sample, the average was **$61,643.32** for Junior (88 records) and **$199,392.04** for Lead (26 records).
- Among the seven job titles with at least 10 records, **Data Architect** had both the highest mean salary (**$177,873.91**) and the highest median salary (**$180,000**), based on **11 records**.
- In this sample, 52.7% of salary records (320 of 607) reported a salary of at least $100,000.
- In this sample, 2022 had the highest share of salary records at or above $100,000, at 65.1% (207 of 318 records).
- In this sample, the share of salary records at or above $100,000 rose from 39.2% in 2021 to 65.1% in 2022, an increase of 25.9 percentage points.
- Excluding 10 salaries above $300,000 reduced the mean salary by 4.57% and the median by 1.55%, demonstrating that the mean was more sensitive to extreme values in this sample.
- The IQR method identified 10 potential outliers (1.65% of all records), with salaries ranging from $324,000 to $600,000. All exceeded the upper bound of $280,911.
- In 8.4% of records (51 out of 607), employees lived in a different country from their employer’s location. Among these records, 74.51% were classified as fully remote. The dataset does not provide information about commuting patterns.

The number and mix of records can differ by year, so the annual averages describe this sample. Comparisons are unadjusted for geography, job mix, and inflation. The analysis retains identical records because the dataset has no source identifier that confirms whether they represent the same observation.
