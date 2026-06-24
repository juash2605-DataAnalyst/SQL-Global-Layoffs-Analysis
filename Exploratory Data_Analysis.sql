
-- Exploratory Data Analysis Project.--

-- Here we are just going to explore the data and find trends or patterns or anything interesting like outliers.

SELECT * 
FROM  layoffs_staging2;



SELECT MAX(total_laid_off),MAX(percentage_laid_off) 
FROM layoffs_staging2;

SELECT * 
FROM layoffs_staging2
WHERE percentage_laid_off=1
ORDER BY funds_raised_millions DESC		;				#ORDER BY total_laid_off DESC;

SELECT company,SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;


SELECT MIN(`date`),MAX(`date`)
FROM layoffs_staging2; #understands that laid off was happened during pandamic


SELECT industry,SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

SELECT country,SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

SELECT YEAR(`Date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`Date`)
ORDER BY 2 DESC;

SELECT stage,SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;

SELECT company,AVG(percentage_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;


-- NOW  we 're checeking the rolling total according to the month

# 1. finding the total laid off for each month and then sum up for each month
SELECT SUBSTRING(`date`,1,7) AS `month`,SUM(total_laid_off) AS TOTAL_OFF # here finding the total laid off for each month
FROM layoffs_staging2 
WHERE SUBSTRING(`date`,1,7)IS NOT NULL
GROUP BY `month` 
ORDER BY 1;
# 2. then finding the rolling total

WITH Rolling_total AS
(SELECT SUBSTRING(`date`,1,7) AS `month`,SUM(total_laid_off) AS TOTAL_OFF
FROM layoffs_staging2 
WHERE SUBSTRING(`date`,1,7)IS NOT NULL
GROUP BY `month` 
ORDER BY 1)

SELECT `month`,TOTAL_OFF, SUM(TOTAL_OFF)OVER(ORDER BY `month`) AS ROLLING_TOTAL_LAID_OFF
FROM  Rolling_total ; # HERE WHY PARTITION IS NOT USED? if we use partition system will reset the total for each partition
					  # here we need to find the overall cumulative layoffs month by month


SELECT company,YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company,YEAR(`date`)
ORDER BY 3 DESC;

-- NOW IAM RANKING BASED OF THE LAID OFF , 
WITH COMPANY_YEAR ( COMPANY,YEARS,TOTAL_LAID_OFF) AS
(SELECT company,YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company,YEAR(`date`)
), 
COMPANY_YEAR_RANK AS
(SELECT * ,
DENSE_RANK() OVER(PARTITION BY YEARS ORDER BY TOTAL_LAID_OFF DESC)AS Ranking
FROM COMPANY_YEAR
WHERE YEARS IS NOT NULL
)
SELECT * 
FROM COMPANY_YEAR_RANK 
WHERE Ranking <=5 ; # FROM 1 CTE we got company, years, and total laid off 
					# from 2 CTE we got ranking 
-- Nsssext I need to find the top 5 rankings in each year, so iam making the above code to a CTE
