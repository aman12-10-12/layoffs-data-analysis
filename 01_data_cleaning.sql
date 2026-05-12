-- =========================================================
-- GLOBAL TECH LAYOFFS ANALYTICS PIPELINE
-- DATA CLEANING & TRANSFORMATION
-- =========================================================

-- =========================================================
-- DATA CLEANING OBJECTIVES
-- =========================================================
-- 1. Remove duplicate records
-- 2. Standardize inconsistent data
-- 3. Handle NULL and blank values
-- 4. Remove unnecessary rows and columns

-- =========================================================
-- CREATING STAGING TABLE
-- =========================================================

-- Creating staging table from raw layoffs table
CREATE TABLE layoffs_staging
LIKE layoffs;

-- Viewing staging table structure and records
SELECT * FROM layoffs_staging;

-- Inserting raw data into staging table
INSERT layoffs_staging
SELECT * FROM layoffs;

-- Counting total company records
SELECT count(company) FROM layoffs;

-- =========================================================
-- DUPLICATE DETECTION
-- =========================================================

-- Detecting duplicate rows using ROW_NUMBER()
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY
		TRIM(LOWER(company)),
		TRIM(LOWER(location)),
		TRIM(LOWER(industry)),
		total_laid_off,
		percentage_laid_off,
		`date`,
		TRIM(LOWER(stage)),
		TRIM(LOWER(country)),
		funds_raised_millions
) AS row_num
FROM layoffs_staging;

-- Creating CTE to identify duplicate records
WITH duplicates_cte AS 
(
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY
		TRIM(LOWER(company)),
		TRIM(LOWER(location)),
		TRIM(LOWER(industry)),
		total_laid_off,
		percentage_laid_off,
		`date`,
		TRIM(LOWER(stage)),
		TRIM(LOWER(country)),
		funds_raised_millions
) AS row_num
FROM layoffs_staging
)
SELECT * 
FROM duplicates_cte
WHERE row_num > 1;

-- =========================================================
-- CREATING SECOND STAGING TABLE
-- =========================================================

-- Creating second staging table with helper row number column
CREATE TABLE `layoffs_staging2` (
  `company` varchar(255) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `industry` varchar(255) DEFAULT NULL,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` decimal(10,2) DEFAULT NULL,
  `date` text,
  `stage` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Viewing second staging table
SELECT * 
FROM layoffs_staging2;

-- =========================================================
-- INSERTING CLEANED DATA
-- =========================================================

-- Inserting records along with duplicate identification
INSERT INTO layoffs_staging2
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) as row_num
FROM layoffs_staging;

-- Viewing duplicate records
SELECT * 
FROM layoffs_staging2
WHERE row_num > 1;

-- Removing duplicate rows
DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- =========================================================
-- STANDARDIZING COMPANY NAMES
-- =========================================================

-- Checking unnecessary spaces in company names
SELECT company, TRIM(company)
FROM layoffs_staging2;

-- Removing leading and trailing spaces from company names
UPDATE layoffs_staging2
SET company = TRIM(company);

-- =========================================================
-- STANDARDIZING INDUSTRY VALUES
-- =========================================================

-- Viewing distinct industries
SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

-- Identifying crypto-related naming inconsistencies
SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

-- Standardizing crypto-related industry values
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- =========================================================
-- STANDARDIZING LOCATION & COUNTRY VALUES
-- =========================================================

-- Reviewing distinct locations
SELECT DISTINCT location
FROM layoffs_staging2
ORDER BY 1;

-- Reviewing distinct countries
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

-- Identifying inconsistent United States naming
SELECT *
FROM layoffs_staging2
WHERE country LIKE 'United States%';

-- Standardizing United States naming
UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States%';

-- Removing trailing periods from country names
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- =========================================================
-- DATE STANDARDIZATION
-- =========================================================

-- Viewing original date column
SELECT `date`
FROM layoffs_staging2;

-- Converting text date into DATE format
SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

-- Updating date column values
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Modifying date datatype from TEXT to DATE
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- =========================================================
-- HANDLING NULL AND BLANK VALUES
-- =========================================================

-- Identifying records with NULL layoffs
SELECT * 
FROM layoffs_staging2
WHERE total_laid_off IS NULL;

-- Identifying records with NULL layoffs and percentages
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

-- Identifying blank or NULL records
SELECT *
FROM layoffs_staging2
WHERE (total_laid_off IS NULL OR total_laid_off = '') 
AND (percentage_laid_off IS NULL OR total_laid_off = '');

-- Removing irrelevant records
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

-- =========================================================
-- HANDLING MISSING INDUSTRY VALUES
-- =========================================================

-- Identifying NULL or blank industry values
SELECT *
FROM layoffs_staging2
WHERE industry = '' OR industry IS NULL
ORDER BY industry;

-- Replacing blank industries with NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Reviewing Airbnb records
SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb';

-- Matching NULL industries using company and location
SELECT t1.industry, t2.industry
FROM layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
	ON t1.company = t2.company AND t1.location = t2.location
WHERE t1.industry IS NULL AND t2.industry IS NOT NULL;

-- Populating missing industry values
UPDATE layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
	ON t1.company = t2.company AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL AND t2.industry IS NOT NULL;

-- =========================================================
-- FINAL TABLE CLEANUP
-- =========================================================

-- Removing temporary helper column
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- Adding primary key column
ALTER TABLE layoffs_staging2
ADD COLUMN id INT AUTO_INCREMENT PRIMARY KEY;

-- Replacing blank company names with NULL
UPDATE layoffs_staging2
SET company = NULL
WHERE company = '';

-- =========================================================
-- APPLYING DATA CONSTRAINTS
-- =========================================================

-- Preventing negative layoff values
ALTER TABLE layoffs_staging2
MODIFY total_laid_off INT CHECK (total_laid_off >= 0);

-- Restricting layoff percentages between 0 and 1
ALTER TABLE layoffs_staging2
MODIFY percentage_laid_off DECIMAL(10,2)
CHECK (percentage_laid_off BETWEEN 0 AND 1);

-- Preventing negative funding values
ALTER TABLE layoffs_staging2
MODIFY funds_raised_millions INT
CHECK (funds_raised_millions >= 0);

-- =========================================================
-- FINAL DUPLICATE VALIDATION
-- =========================================================

-- Rechecking duplicates after cleaning process
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY
		TRIM(LOWER(company)),
		TRIM(LOWER(location)),
		TRIM(LOWER(industry)),
		total_laid_off,
		percentage_laid_off,
		`date`,
		TRIM(LOWER(stage)),
		TRIM(LOWER(country)),
		funds_raised_millions
) AS row_num
FROM layoffs_staging2;

-- Final duplicate verification using CTE
WITH duplicates_cte AS 
(
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY
		TRIM(LOWER(company)),
		TRIM(LOWER(location)),
		TRIM(LOWER(industry)),
		total_laid_off,
		percentage_laid_off,
		`date`,
		TRIM(LOWER(stage)),
		TRIM(LOWER(country)),
		funds_raised_millions
) AS row_num
FROM layoffs_staging2
)
SELECT * 
FROM duplicates_cte
WHERE row_num > 1;