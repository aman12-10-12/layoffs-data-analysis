-- Data cleaning

-- 1. Remove Duplicates
-- 2. Standardize the data
-- 3. Null values or blank values
-- 4. Remove columns that are not necessary

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

-- Importing csv file
CREATE TABLE layoffs (
  company VARCHAR(255),
  location VARCHAR(255),
  industry VARCHAR(255),
  total_laid_off INT,
  percentage_laid_off DECIMAL(10,2),
  date TEXT,
  stage VARCHAR(255),
  country VARCHAR(255),
  funds_raised_millions INT
);

LOAD DATA LOCAL INFILE '/Users/amanraj/Downloads/layoffs.csv'
INTO TABLE layoffs
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions);

SELECT * FROM layoffs;

-- creating the duplicate table from our raw data table
CREATE TABLE layoffs_staging
LIKE layoffs;

SELECT * FROM layoffs_staging;

-- Inserting values into it
INSERT layoffs_staging
SELECT * FROM layoffs;

SELECT count(company) FROM layoffs;


-- to check duplicates
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) as row_num
FROM layoffs_staging;

-- creating cte to check duplicates
WITH duplicates_cte AS 
(
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) as row_num
FROM layoffs_staging
)
SELECT * 
FROM duplicates_cte
WHERE row_num > 1;

-- creating a new table with row_num col to delete the duplicate entries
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

SELECT * 
FROM layoffs_staging2;

-- inserting values into layoffs_staging2 with row_num
INSERT INTO layoffs_staging2
SELECT *, 
ROW_NUMBER() OVER(
	PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) as row_num
FROM layoffs_staging;

SELECT * 
FROM layoffs_staging2
WHERE row_num > 1;

-- deleting duplicate values
DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- standardizing data

-- pointless/irrelevant whitespaces from company name
SELECT company, TRIM(company)
FROM layoffs_staging2;

-- updating company by renoving pointless/irrelevant whitespaces from company
UPDATE layoffs_staging2
SET company = TRIM(company);


SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY industry;

SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

-- in the dataset crypto or crypto currency or cryptcurrency are the same thing so we write crypto in all
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- scanning the location to see if there is something wrong
SELECT DISTINCT location
FROM layoffs_staging2
ORDER BY 1;

-- scanning the country to see if there is something wrong
SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

SELECT *
FROM layoffs_staging2
WHERE country LIKE 'United States%';

-- here united states and united states. is caught as a different country but it is same
UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States%';

-- Or
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';







