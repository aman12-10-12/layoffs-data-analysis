-- =========================================================
-- GLOBAL TECH LAYOFFS ANALYTICS PIPELINE
-- BUSINESS INSIGHTS & STRATEGIC ANALYSIS
-- =========================================================

-- Analyzing whether late-stage startups experienced more layoffs
SELECT
stage,
AVG(total_laid_off) AS avg_layoffs,
SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY stage
ORDER BY total_layoffs DESC;

-- =========================================================
-- FUNDING VS LAYOFF ANALYSIS
-- =========================================================

-- Categorizing companies by funding amount
SELECT *,
CASE
WHEN funds_raised_millions < 100 THEN 'Low Funding'
WHEN funds_raised_millions BETWEEN 100 AND 500 THEN 'Medium Funding'
ELSE 'High Funding'
END AS funding_category
FROM layoffs_staging2
ORDER BY funds_raised_millions DESC;

-- Comparing average layoffs across funding categories
SELECT
CASE
WHEN funds_raised_millions < 400 THEN 'Low Funding'
WHEN funds_raised_millions BETWEEN 400 AND 700 THEN 'Medium Funding'
ELSE 'High Funding'
END AS funding_category,
AVG(total_laid_off) AS avg_layoffs
FROM layoffs_staging2
GROUP BY funding_category;

-- =========================================================
-- PRE VS POST 2022 ANALYSIS
-- =========================================================

-- Comparing layoffs before and after 2022
SELECT
CASE
WHEN YEAR(`date`) < 2022 THEN 'Before 2022'
ELSE '2022 and After'
END AS period,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY period
ORDER BY layoffs;

-- =========================================================
-- COUNTRY-WISE COMPANY RANKING
-- =========================================================

-- Ranking companies within each country based on layoffs
WITH company_country AS
(
SELECT
country,
company,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY country, company
)
SELECT *,
DENSE_RANK() OVER(PARTITION BY country ORDER BY layoffs DESC) AS ranking
FROM company_country
WHERE layoffs IS NOT NULL;

-- =========================================================
-- INDUSTRY CONTRIBUTION ANALYSIS
-- =========================================================

-- Identifying industries contributing most to global layoffs
SELECT
industry,
SUM(total_laid_off) AS layoffs,
ROUND(
SUM(total_laid_off) * 100.0 /
(SELECT SUM(total_laid_off) FROM layoffs_staging2),
2
) AS percentage_contribution
FROM layoffs_staging2
GROUP BY industry
ORDER BY layoffs DESC;

-- =========================================================
-- YEAR-OVER-YEAR LAYOFF GROWTH ANALYSIS
-- =========================================================

-- Calculating yearly layoffs and growth percentages
WITH yearly_layoffs AS
(
SELECT YEAR(`date`) AS years,
SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY years
)
SELECT *,
LAG(total_layoffs) OVER(ORDER BY years) AS previous_year,
ROUND(
((total_layoffs - LAG(total_layoffs) OVER(ORDER BY years))
/ LAG(total_layoffs) OVER(ORDER BY years)) * 100,2
) AS yoy_growth_percentage
FROM yearly_layoffs;

-- =========================================================
-- AVERAGE LAYOFFS BY COUNTRY
-- =========================================================

-- Identifying countries with highest average layoffs per company

SELECT
country,
ROUND(AVG(total_laid_off),2) AS avg_layoffs
FROM layoffs_staging2
GROUP BY country
ORDER BY avg_layoffs DESC;

-- =========================================================
-- MOST AFFECTED INDUSTRIES BY YEAR
-- =========================================================

-- Ranking industries with highest layoffs each year

WITH industry_year AS
(
SELECT
YEAR(`date`) AS years,
industry,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY years, industry
)
SELECT *,
DENSE_RANK() OVER(PARTITION BY years ORDER BY layoffs DESC) AS ranking
FROM industry_year;

-- =========================================================
-- MOST AFFECTED INDUSTRIES BY YEAR
-- =========================================================

-- Ranking industries with highest layoffs each year

WITH industry_year AS
(
SELECT
YEAR(`date`) AS years,
industry,
SUM(total_laid_off) AS layoffs
FROM layoffs_staging2
GROUP BY years, industry
)
SELECT *,
DENSE_RANK() OVER(PARTITION BY years ORDER BY layoffs DESC) AS ranking
FROM industry_year;

-- =========================================================
-- REPEATED LAYOFF EVENTS ANALYSIS
-- =========================================================

-- Identifying companies with multiple layoff events

SELECT
company,
COUNT(*) AS layoff_events,
SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
GROUP BY company
HAVING COUNT(*) > 1
ORDER BY layoff_events DESC;

-- =========================================================
-- AVERAGE LAYOFF PERCENTAGE BY INDUSTRY
-- =========================================================

-- Identifying industries with highest average layoff percentages

SELECT
industry,
ROUND(AVG(percentage_laid_off) * 100,2) AS avg_percentage_laid_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY avg_percentage_laid_off DESC;