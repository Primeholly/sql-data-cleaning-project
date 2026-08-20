# Data Cleaning: World Layoffs Dataset (PostgreSQL)

## 📌 Project Overview
This project performs an end-to-end data cleaning process on a raw dataset of global company layoffs using **PostgreSQL**. Real-world datasets are rarely analysis-ready — this project demonstrates the full workflow of taking a messy, duplicated, and inconsistently formatted table and transforming it into a clean, reliable dataset suitable for downstream analysis or visualization.

**Tech stack:** PostgreSQL, SQL (Window Functions, CTEs, DDL/DML)

---

## 🎯 Objectives
The cleaning process was guided by four core goals:
1. Remove duplicate records
2. Standardize inconsistent data formatting
3. Handle NULL and blank values
4. Remove unnecessary columns

---

## 🗂️ Dataset
The raw `layoffs` table contains company-level layoff records with the following schema:

| Column | Type | Description |
|---|---|---|
| company | varchar | Company name |
| location | varchar | HQ / office location |
| industry | varchar | Industry sector |
| total_laid_off | int | Number of employees laid off |
| percentage_laid_off | float | % of workforce laid off |
| date | date | Date of layoff event |
| stage | text | Company funding stage |
| country | varchar | Country of operation |
| funds_raised_millions | float | Total funds raised (in millions USD) |

A **staging table** approach was used throughout (`layoffs_staging`, `layoffs_staging3`) to preserve the original raw data untouched — a best practice that ensures the source data remains available for reference or rollback at any point.

---

## 🧹 Cleaning Process

### 1. Removing Duplicates
Since the raw table had no unique identifier, duplicates were identified using the `ROW_NUMBER()` window function, partitioned across all columns. Any row with `row_num > 1` represents a duplicate.

```sql
WITH duplicate_cte AS (
    SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY company, location, industry, total_laid_off,
        percentage_laid_off, date, stage, country, funds_raised_millions
    ) AS row_num
    FROM layoffs_staging
)
SELECT * FROM duplicate_cte WHERE row_num > 1;
```

Because PostgreSQL doesn't allow deleting directly from a CTE result set tied to window functions, a second staging table (`layoffs_staging3`) was created with an added `row_num` column, allowing duplicates to be filtered and deleted directly:

```sql
DELETE FROM layoffs_staging3
WHERE row_num > 1;
```

### 2. Standardizing the Data
Several inconsistencies were identified and corrected:

- **Whitespace issues** — company names contained leading/trailing spaces:
  ```sql
  UPDATE layoffs_staging3
  SET company = TRIM(company);
  ```

- **Inconsistent category naming** — industry values like `Crypto`, `Crypto Currency`, and `CryptoCurrency` were consolidated:
  ```sql
  UPDATE layoffs_staging3
  SET industry = 'Crypto'
  WHERE industry LIKE 'Crypto%';
  ```

- **Trailing punctuation in country names** — e.g., `"United States."` vs `"United States"`:
  ```sql
  UPDATE layoffs_staging3
  SET country = TRIM(TRAILING '.' FROM country)
  WHERE country LIKE 'United States%';
  ```

### 3. Handling Null and Blank Values
- Blank strings in `industry` were converted to proper `NULL` values for consistency:
  ```sql
  UPDATE layoffs_staging3
  SET industry = NULL
  WHERE industry = '';
  ```

- Missing `industry` values were **backfilled** using a self-join, matching records of the same company where the industry was known elsewhere in the dataset:
  ```sql
  UPDATE layoffs_staging3 t1
  SET industry = t2.industry
  FROM layoffs_staging3 t2
  WHERE t1.company = t2.company
  AND t1.industry IS NULL
  AND t2.industry IS NOT NULL;
  ```

- Rows missing **both** `total_laid_off` and `percentage_laid_off` carried no usable information and were removed:
  ```sql
  DELETE FROM layoffs_staging3
  WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;
  ```

### 4. Removing Unnecessary Columns
The helper column `row_num`, used only for de-duplication, was dropped once its purpose was served:
```sql
ALTER TABLE layoffs_staging3
DROP COLUMN row_num;
```

---

## ✅ Outcome
The final `layoffs_staging3` table contains:
- No duplicate records
- Standardized company, industry, and country naming
- Properly typed NULLs (no blank strings)
- Backfilled industry data where inferable
- No rows with entirely missing layoff metrics
- No leftover helper/utility columns

This clean table is now ready for exploratory data analysis (EDA), dashboarding, or further statistical modeling.

---

## 🔑 Key SQL Skills Demonstrated
- Window functions (`ROW_NUMBER() OVER (PARTITION BY ...)`)
- Common Table Expressions (CTEs)
- DDL operations (`CREATE TABLE`, `ALTER TABLE`, `DROP COLUMN`)
- Data type handling and staging-table workflows
- Self-joins for data imputation
- String functions (`TRIM`, `LIKE`) for standardization

---

## 📁 Repository Contents
| File | Description |
|---|---|
| `SQL_FILE.sql` | Full SQL script used for the cleaning process |
| `README.md` | This technical report |

---

## 🚀 Possible Next Steps
- Perform exploratory data analysis (EDA) on the cleaned dataset
- Build a dashboard (Tableau / Power BI) visualizing layoffs by industry, country, and time
- Add data validation checks (e.g., `CHECK` constraints, automated tests) to enforce data quality going forward
