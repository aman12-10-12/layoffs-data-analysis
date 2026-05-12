-- =========================================================
-- GLOBAL TECH LAYOFFS ANALYTICS PIPELINE
-- DATA VALIDATION & QUALITY CHECKS
-- =========================================================

-- =========================================================
-- DATA QUALITY CHECKS
-- =========================================================

-- Counting overall dataset completeness
SELECT
COUNT(*) AS total_rows,
COUNT(company) AS company_count,
COUNT(industry) AS industry_count
FROM layoffs_staging2;

-- Counting records per country
SELECT
country,
COUNT(*) AS records
FROM layoffs_staging2
GROUP BY country
ORDER BY records DESC;

-- =========================================================
-- VALIDATING NUMERIC VALUES
-- =========================================================

-- Checking for negative layoffs
SELECT *
FROM layoffs_staging2
WHERE total_laid_off < 0;

-- Checking for invalid percentage values greater than 100%
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off > 1;

-- Checking for future dates
SELECT *
FROM layoffs_staging2
WHERE date > CURDATE();

-- =========================================================
-- APPLYING DATA CONSTRAINTS
-- =========================================================

-- Preventing negative layoff values
ALTER TABLE layoffs_staging2
MODIFY total_laid_off INT CHECK (total_laid_off >= 0);

-- Restricting percentage values between 0 and 1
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