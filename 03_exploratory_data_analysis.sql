-- =========================================================
-- GLOBAL TECH LAYOFFS ANALYTICS PIPELINE
-- EXPLORATORY DATA ANALYSIS (EDA)
-- =========================================================

-- =========================================================
-- PREVIEWING CLEANED DATASET
-- =========================================================

-- Viewing the cleaned layoffs dataset
SELECT * 
FROM layoffs_staging2;

-- =========================================================
-- MAXIMUM LAYOFF ANALYSIS
-- =========================================================

-- Identifying the maximum layoffs and highest layoff percentage recorded
SELECT MAX(total_laid_off) AS max_layoff_in_one_day, MAX(percentage_laid_off)
FROM layoffs_staging2;

-- =========================================================
-- COMPANIES WITH 100% WORKFORCE LAYOFFS
-- =========================================================

-- Companies that laid off 100% of employees ordered by total layoffs
SELECT * 
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- Companies with 100% layoffs ordered by funds raised
SELECT * 
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;

-- =========================================================
-- LAYOFFS BY COMPANY
-- =========================================================

-- Total layoffs by company
SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- =========================================================
-- LAYOFFS BY INDUSTRY
-- =========================================================

-- Total layoffs by industry
SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

-- =========================================================
-- LAYOFFS BY COUNTRY
-- =========================================================

-- Total layoffs by country
SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

-- =========================================================
-- DAILY LAYOFF ANALYSIS
-- =========================================================

-- Identifying dates with highest layoffs
SELECT `date`, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY `date`
ORDER BY 2 DESC;

-- Viewing layoffs in chronological order
SELECT `date`, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY `date`
ORDER BY 1 DESC;

-- =========================================================
-- YEARLY LAYOFF ANALYSIS
-- =========================================================

-- Total layoffs by year
SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

-- =========================================================
-- STARTUP STAGE ANALYSIS
-- =========================================================

-- Total layoffs by company funding stage
SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 1;

-- Ranking startup stages by total layoffs
SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;

-- =========================================================
-- DATE RANGE ANALYSIS
-- =========================================================

-- Identifying minimum and maximum dates in the dataset
SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;

-- =========================================================
-- MONTHLY LAYOFF TREND ANALYSIS
-- =========================================================

-- Monthly layoffs using substring extraction
SELECT SUBSTRING(`date`,1,7) AS `year-month`, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `year-month`
ORDER BY 1;

-- Monthly layoffs grouped by year and month number
SELECT 
YEAR(`date`) AS years,
MONTH(`date`) AS months,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY years, months
ORDER BY years, months;

-- Monthly layoffs with month names
SELECT 
YEAR(`date`) AS years,
MONTH(`date`) AS month_number,
MONTHNAME(`date`) AS month_name,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY years, month_number, month_name
ORDER BY years, month_number;

-- Monthly layoffs excluding NULL date values
SELECT 
YEAR(`date`) AS years,
MONTH(`date`) AS month_number,
MONTHNAME(`date`) AS month_name,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY years, month_number, month_name
HAVING years IS NOT NULL AND month_number IS NOT NULL AND month_name IS NOT NULL
ORDER BY years, month_number;

-- Monthly layoffs formatted as Year-Month
SELECT 
DATE_FORMAT(`date`, '%Y-%M') AS `year_month`,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY `year_month`
ORDER BY MIN(`date`);

-- Monthly layoffs with NULL filtering
SELECT 
DATE_FORMAT(`date`, '%Y-%M') AS `year_month`,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
WHERE DATE_FORMAT(`date`, '%Y-%M') IS NOT NULL
GROUP BY `year_month`
ORDER BY MIN(`date`);

-- =========================================================
-- ROLLING LAYOFF TREND ANALYSIS
-- =========================================================

-- Calculating cumulative layoffs over time
WITH Rolling_Total AS 
(
SELECT SUBSTRING(`date`,1,7) AS `year-month`, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2 
GROUP BY `year-month`
ORDER BY 1
)
SELECT `year-month`,sum_total_laid_off, SUM(sum_total_laid_off)
OVER(ORDER BY `year-month`) AS rolling_total
FROM Rolling_Total;

-- Rolling layoffs excluding NULL month values
WITH Rolling_Total AS 
(
SELECT SUBSTRING(`date`,1,7) AS `year-month`, SUM(total_laid_off) AS sum_total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL  
GROUP BY `year-month`
ORDER BY 1 ASC
)
SELECT `year-month`,sum_total_laid_off, SUM(sum_total_laid_off)
OVER(ORDER BY `year-month`) AS rolling_total
FROM Rolling_Total;

-- =========================================================
-- COMPANY-YEAR LAYOFF ANALYSIS
-- =========================================================

-- Total layoffs by company and year
SELECT company,YEAR(`date`) AS year, SUM(total_laid_off) AS sum_total_laidoffs
FROM layoffs_staging2
GROUP BY company, year
ORDER BY 3 DESC;

-- Ranking companies by layoffs for each year
WITH Company_Year (company, years, sum_total_laidoff) AS
(
SELECT company,YEAR(`date`) AS years, SUM(total_laid_off) AS sum_total_laidoff
FROM layoffs_staging2
GROUP BY company, years
)
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY sum_total_laidoff DESC) AS ranking
FROM Company_Year
WHERE years IS NOT NULL
ORDER BY ranking;

-- Top 5 companies with highest layoffs per year
WITH Company_Year (company, years, sum_total_laidoff) AS
(
SELECT company,YEAR(`date`) AS years, SUM(total_laid_off) AS sum_total_laidoff
FROM layoffs_staging2
GROUP BY company, years
), Company_Rank_Year AS
(
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY sum_total_laidoff DESC) AS ranking
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT * 
FROM Company_Rank_Year
WHERE ranking <= 5;

-- =========================================================
-- MONTH-OVER-MONTH LAYOFF TREND ANALYSIS
-- =========================================================

-- Calculating month-over-month growth and decline in layoffs

WITH monthly_layoffs AS
(
SELECT
DATE_FORMAT(`date`, '%Y-%m') AS month_year,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY month_year
)
SELECT *,
LAG(layoffs) OVER(ORDER BY month_year) AS previous_month,
ROUND(
((layoffs - LAG(layoffs) OVER(ORDER BY month_year))
/ LAG(layoffs) OVER(ORDER BY month_year)) * 100,2
) AS mom_growth_percentage
FROM monthly_layoffs;