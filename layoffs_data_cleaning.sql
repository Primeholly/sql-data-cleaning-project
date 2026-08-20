-- Importing Table

CREATE TABLE layoffs (
			 company varchar, 
			 location varchar, 
			 industry varchar, 
			 total_laid_off int, 
			 percentage_laid_off float, 
			 date date, 
			 stage text, 
			 country varchar, 
			 funds_raised_millions int
)
DROP TABLE layoffs;

CREATE TABLE layoffs (
    company varchar,
    location varchar,
    industry varchar,
    total_laid_off int,
    percentage_laid_off float,
    date date,
    stage text,
    country varchar,
    funds_raised_millions float
);

SELECT * FROM layoffs

-- 1. Remove Duplicates
-- 2. Standardize the Data
-- 3. Null Values or Blank values
-- 4. Remove any Columns


CREATE TABLE layoffs_staging AS
SELECT * FROM layoffs
WHERE 1 = 0;

INSERT INTO layoffs_staging
SELECT * FROM layoffs;

SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, 'date') AS row_num
FROM layoffs_staging

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date',
stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1

CREATE TABLE public.layoffs_staging3
(
    company character varying COLLATE pg_catalog."default",
    location character varying COLLATE pg_catalog."default",
    industry character varying COLLATE pg_catalog."default",
    total_laid_off integer,
    percentage_laid_off double precision,
    date date,
    stage text COLLATE pg_catalog."default",
    country character varying COLLATE pg_catalog."default",
    funds_raised_millions double precision,
	row_num int
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.layoffs_staging3
    OWNER to postgres;

SELECT * FROM layoffs_staging3

INSERT INTO layoffs_staging3
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date',
stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging

SELECT * FROM layoffs_staging3
WHERE  row_num > 1

DELETE
FROM layoffs_staging3
WHERE  row_num > 1

SELECT * FROM layoffs_staging3

SELECT * FROM layoffs_staging3
WHERE company = 'Better.com'

-- 2. Standardize the Data

SELECT company, TRIM(company)
FrOM layoffs_staging3

UPDATE layoffs_staging3
SET company = TRIM(company)

SELECT *
FROM layoffs_staging3
WHERE industry LIKE 'Crypto%'


UPDATE layoffs_staging3
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%'

SELECT DISTINCT industry
FROM layoffs_staging3

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging3
ORDER BY 1

UPDATE layoffs_staging3
SET country = TRIM(TRAILING '.' FROM country)
WHERE country like 'United States%'

-- 3. Null Values or Blank values

SELECT * FROM layoffs_staging3
WHERE industry is NULL
OR industry = ''

UPDATE layoffs_staging3
SET industry = NULL
where industry = ''

SELECT *FROM layoffs_staging3
WHERE company = 'Airbnb'

SELECT * FROM layoffs_staging3 t1
JOIN layoffs_staging3 t2
	ON t1.company = t2.company
	AND t1.location = t2.location
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL

UPDATE layoffs_staging3 t1
SET industry = t2.industry
FROM layoffs_staging3 t2
WHERE t1.company = t2.company
AND t1.industry IS NULL
AND t2.industry IS NOT NULL;

SELECT * FROM layoffs_staging3
WHERE total_laid_off is NULL
AND percentage_laid_off is NULL

DELETE
FROM layoffs_staging3
WHERE total_laid_off is NULL
AND percentage_laid_off is NULL

SELECT * FROM layoffs_staging3

ALTER TABLE layoffs_staging3
DROP COLUMN row_num

-- -- 4. Remove any Columns

SELECT * FROM layoffs_staging3
