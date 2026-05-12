-- =========================================================
-- GLOBAL TECH LAYOFFS ANALYTICS PIPELINE
-- RAW DATA INGESTION
-- =========================================================

-- Enabling local file import functionality in MySQL
SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

-- =========================================================
-- CREATING RAW LAYOFFS TABLE
-- =========================================================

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

-- =========================================================
-- IMPORTING CSV DATA INTO RAW TABLE
-- =========================================================

LOAD DATA LOCAL INFILE '/Users/amanraj/Downloads/layoffs.csv'
INTO TABLE layoffs
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions);

-- Previewing raw imported dataset
SELECT * FROM layoffs;