-- 1) Create a DB and use it
CREATE DATABASE IF NOT EXISTS cpcb_pollution;
USE cpcb_pollution;

-- 2) Create the table (column names safe for SQL)
CREATE TABLE IF NOT EXISTS city_day (
  id INT AUTO_INCREMENT PRIMARY KEY,
  City VARCHAR(100),
  Date DATE,
  PM2_5 DECIMAL(10,2),
  PM10  DECIMAL(10,2),
  NO    DECIMAL(10,2),
  NO2   DECIMAL(10,2),
  NOx   DECIMAL(10,2),
  NH3   DECIMAL(10,2),
  CO    DECIMAL(10,3),
  SO2   DECIMAL(10,2),
  O3    DECIMAL(10,2),
  Benzene  DECIMAL(10,3),
  Toluene  DECIMAL(10,3),
  Xylene   DECIMAL(10,3),
  AQI   INT,
  AQI_Bucket VARCHAR(50),
  UNIQUE KEY uk_city_date (City, Date),
  KEY idx_city (City),
  KEY idx_date (Date),
  KEY idx_bucket (AQI_Bucket)
);
-- Data Checks
SELECT COUNT(*) AS rows_loaded FROM city_day;
SELECT * FROM city_day ORDER BY Date LIMIT 5;
SELECT MIN(Date) AS start_date, MAX(Date) AS end_date, COUNT(DISTINCT City) AS cities FROM city_day;
-- Aggregation
-- Average AQI per city (overall)
SELECT City, ROUND(AVG(AQI),2) AS Avg_AQI
FROM city_day
GROUP BY City
ORDER BY Avg_AQI DESC;
-- Monthly AQI per city
SELECT City, YEAR(Date) AS Yr, MONTH(Date) AS Mo, ROUND(AVG(AQI),2) AS Monthly_AQI
FROM city_day
GROUP BY City, Yr, Mo
ORDER BY City, Yr, Mo;
-- Seasonal AQI per city
SELECT City,
       CASE WHEN MONTH(Date) IN (12,1,2) THEN 'Winter'
            WHEN MONTH(Date) IN (3,4,5)  THEN 'Summer'
            WHEN MONTH(Date) IN (6,7,8)  THEN 'Monsoon'
            ELSE 'Autumn' END AS Season,
       ROUND(AVG(AQI),2) AS Avg_AQI
FROM city_day
GROUP BY City, Season
ORDER BY City, Season;
-- Worst AQI day per city
SELECT p.City, p.Date, p.AQI
FROM city_day p
JOIN (
    SELECT City, MAX(AQI) AS Max_AQI
    FROM city_day
    GROUP BY City
) t
ON p.City = t.City AND p.AQI = t.Max_AQI;
-- Cleanest day per city
SELECT p.City, p.Date, p.AQI
FROM city_day p
JOIN (
    SELECT City, MIN(AQI) AS Min_AQI
    FROM city_day
    GROUP BY City
) t
ON p.City = t.City AND p.AQI = t.Min_AQI
ORDER BY p.AQI;
-- Pollutant averages per city
SELECT City,
       ROUND(AVG(`PM2.5`),2) AS Avg_PM25,
       ROUND(AVG(PM10),2)    AS Avg_PM10,
       ROUND(AVG(NO2),2)     AS Avg_NO2,
       ROUND(AVG(SO2),2)     AS Avg_SO2,
       ROUND(AVG(CO),3)      AS Avg_CO,
       ROUND(AVG(O3),2)      AS Avg_O3
FROM city_day
GROUP BY City
ORDER BY Avg_PM25 DESC;
-- Export monthly AQI
SELECT * FROM v_monthly_aqi
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/monthly_aqi.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';