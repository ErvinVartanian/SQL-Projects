-- Stock exploratory Project--

USE stock_project;

SELECT *
FROM stocks
LIMIT 10;

SELECT COUNT(*)               AS total_rows,
       COUNT(DISTINCT ticker) AS num_stocks,
       MIN(trade_date)        AS first_day,
       MAX(trade_date)        AS last_day
FROM stocks;

SELECT ticker,
       COUNT(*) AS trading_days
FROM stocks
GROUP BY ticker
ORDER BY trading_days desc
LIMIT 100;

SELECT ticker,
       COUNT(*) AS trading_days
FROM stocks
GROUP BY ticker
ORDER BY trading_days asc
LIMIT 505;

SELECT DISTINCT ticker
FROM stocks
WHERE ticker LIKE 'A%'
ORDER BY ticker;

SELECT ticker,
       COUNT(*) AS trading_days
FROM stocks
GROUP BY ticker
HAVING COUNT(*) > 500
ORDER BY trading_days ASC;

SELECT * 
FROM stocks 
WHERE ticker = 'AAPL';

SELECT trade_date, close_price
FROM stocks
WHERE ticker = 'AAPL' AND YEAR(trade_date) = 2017;

SELECT trade_date, close_price
FROM stocks
WHERE ticker = 'AAPL' AND close_price > 170
ORDER BY trade_date;

SELECT ticker, trade_date, volume
FROM stocks
ORDER BY volume DESC
LIMIT 100;

SELECT MAX(close_price) AS highest, MIN(close_price) AS lowest
FROM stocks
WHERE ticker = 'AAPL';

SELECT ROUND(AVG(close_price), 2) AS avg_close
FROM stocks
WHERE ticker = 'AAPL';

SELECT COUNT(*) AS days_above_1000
FROM stocks
WHERE ticker = 'AMZN' AND close_price > 1000;

SELECT ticker, ROUND(AVG(close_price), 2) AS avg_close
FROM stocks
GROUP BY ticker
ORDER BY avg_close DESC;
SELECT ticker, ROUND(AVG(volume)) AS avg_volume
FROM stocks
GROUP BY ticker
HAVING AVG(volume) > 20000000
ORDER BY avg_volume DESC;

SELECT trade_date, high_price, low_price,
       high_price - low_price AS daily_range
FROM stocks
ORDER BY trade_date;

SELECT ticker, trade_date,
       ROUND((high_price - low_price) / low_price * 100, 2) AS range_pct
FROM stocks
ORDER BY range_pct DESC
LIMIT 1;

SELECT trade_date, close_price
FROM stocks
WHERE ticker = 'MSFT'
  AND trade_date BETWEEN '2016-01-01' AND '2016-01-31'
ORDER BY trade_date;