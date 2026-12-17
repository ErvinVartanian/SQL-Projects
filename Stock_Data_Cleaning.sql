-- =====================================================================
-- S&P 500 STOCK DATA CLEANING  (MySQL 8+)
-- Dataset: "S&P 500 stock data" (Kaggle, Cam Nugent) -> all_stocks_5yr.csv
-- Columns: date, open, high, low, close, volume, Name
-- ~619K rows, 505 tickers, Feb 2013 - Feb 2018
-- =====================================================================

CREATE DATABASE IF NOT EXISTS stock_project;
USE stock_project;

-- ---------------------------------------------------------------------
-- 1. Raw table (import all_stocks_5yr.csv here with the
--    Table Data Import Wizard, or with LOAD DATA below)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stocks_raw;
CREATE TABLE stocks_raw (
    `date`   TEXT,
    `open`   TEXT,
    `high`   TEXT,
    `low`    TEXT,
    `close`  TEXT,
    `volume` TEXT,
    `Name`   TEXT
);

-- LOAD DATA LOCAL INFILE '/path/to/all_stocks_5yr.csv'
-- INTO TABLE stocks_raw
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES;

SELECT COUNT(*) AS raw_rows FROM stocks_raw;

-- ---------------------------------------------------------------------
-- 2. Staging table: never clean the raw data directly
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stocks_staging;
CREATE TABLE stocks_staging (
    row_id  INT AUTO_INCREMENT PRIMARY KEY,
    `date`   TEXT,
    `open`   TEXT,
    `high`   TEXT,
    `low`    TEXT,
    `close`  TEXT,
    `volume` TEXT,
    ticker   TEXT
);

INSERT INTO stocks_staging (`date`, `open`, `high`, `low`, `close`, `volume`, ticker)
SELECT `date`, `open`, `high`, `low`, `close`, `volume`, `Name`
FROM stocks_raw;

-- ---------------------------------------------------------------------
-- 3. Standardize text: trim spaces, upper-case tickers, blanks -> NULL
-- ---------------------------------------------------------------------
UPDATE stocks_staging
SET ticker   = UPPER(TRIM(ticker)),
    `date`   = TRIM(`date`),
    `open`   = NULLIF(TRIM(`open`),  ''),
    `high`   = NULLIF(TRIM(`high`),  ''),
    `low`    = NULLIF(TRIM(`low`),   ''),
    `close`  = NULLIF(TRIM(`close`), ''),
    `volume` = NULLIF(TRIM(`volume`), '');

-- ---------------------------------------------------------------------
-- 4. Find and remove duplicates (same ticker + same date)
-- ---------------------------------------------------------------------
WITH dup_cte AS (
    SELECT row_id,
           ROW_NUMBER() OVER (PARTITION BY ticker, `date` ORDER BY row_id) AS rn
    FROM stocks_staging
)
SELECT COUNT(*) AS duplicate_rows FROM dup_cte WHERE rn > 1;

DELETE s
FROM stocks_staging s
JOIN (
    SELECT row_id,
           ROW_NUMBER() OVER (PARTITION BY ticker, `date` ORDER BY row_id) AS rn
    FROM stocks_staging
) d ON s.row_id = d.row_id
WHERE d.rn > 1;

-- ---------------------------------------------------------------------
-- 5. Missing values
-- ---------------------------------------------------------------------
SELECT
    SUM(`open`  IS NULL) AS null_open,
    SUM(`high`  IS NULL) AS null_high,
    SUM(`low`   IS NULL) AS null_low,
    SUM(`close` IS NULL) AS null_close,
    SUM(`volume` IS NULL) AS null_volume
FROM stocks_staging;

-- A few rows are missing open/high/low but still have a close.
-- Fill them with that day's close so the row stays usable.
UPDATE stocks_staging
SET `open` = COALESCE(`open`, `close`),
    `high` = COALESCE(`high`, `close`),
    `low`  = COALESCE(`low`,  `close`)
WHERE `close` IS NOT NULL;

-- Rows with no closing price are useless for return analysis -> remove
DELETE FROM stocks_staging WHERE `close` IS NULL;

-- ---------------------------------------------------------------------
-- 6. Final clean table with proper data types
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stocks;
CREATE TABLE stocks (
    ticker      VARCHAR(10)   NOT NULL,
    trade_date  DATE          NOT NULL,
    open_price  DECIMAL(12,4),
    high_price  DECIMAL(12,4),
    low_price   DECIMAL(12,4),
    close_price DECIMAL(12,4) NOT NULL,
    volume      BIGINT,
    PRIMARY KEY (ticker, trade_date)
);

INSERT INTO stocks
SELECT ticker,
       STR_TO_DATE(`date`, '%Y-%m-%d'),
       CAST(`open`  AS DECIMAL(12,4)),
       CAST(`high`  AS DECIMAL(12,4)),
       CAST(`low`   AS DECIMAL(12,4)),
       CAST(`close` AS DECIMAL(12,4)),
       CAST(`volume` AS UNSIGNED)
FROM stocks_staging;

-- ---------------------------------------------------------------------
-- 7. Sanity checks: prices must be positive and low <= open/close <= high
-- ---------------------------------------------------------------------
SELECT *
FROM stocks
WHERE close_price <= 0
   OR low_price > high_price
   OR open_price  NOT BETWEEN low_price AND high_price
   OR close_price NOT BETWEEN low_price AND high_price;

-- Final overview
SELECT COUNT(*)                AS total_rows,
       COUNT(DISTINCT ticker)  AS tickers,
       MIN(trade_date)         AS first_date,
       MAX(trade_date)         AS last_date
FROM stocks;

-- Staging table no longer needed
DROP TABLE IF EXISTS stocks_staging;

SET GLOBAL local_infile = 1;
SET GLOBAL local_infile = 1;

USE stock_project;

LOAD DATA LOCAL INFILE 'C:/Users/18187/Downloads/all_stocks_5yr.csv/all_stocks_5yr.csv'
INTO TABLE stocks_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) FROM stocks_raw;

SET SQL_SAFE_UPDATES = 0;

SELECT COUNT(*) FROM stocks;

SELECT COUNT(DISTINCT ticker), MIN(trade_date), MAX(trade_date) FROM stocks;