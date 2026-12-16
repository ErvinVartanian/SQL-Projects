-- Data Cleaning

Select*
From Layoffs;

-- 1. Remove Duplicates
-- 2. Standardize The Data
-- 3. Null Values or Blank Values
-- 4. Remove Any Columns



Create Table layoffs_staging
Like layoffs;

Select*
from layoffs_staging;

Insert layoffs_staging
select*
From layoffs;

select*,
row_number()over(
PARTITION BY company, industry, total_laid_off, `date`) AS row_num
from layoffs_staging;

With duplicate_cte AS
(
select*,
row_number()over(
PARTITION BY company, location,
industry, total_laid_off, `date`, stage,
country, funds_raised_millions) AS row_num
from layoffs_staging
)
SELECT*
FROM duplicate_cte
Where row_num > 1;


SELECT*
FROM layoffs_staging
WHERE company = 'Casper';

With duplicate_cte AS
(
select*,
row_number()over(
PARTITION BY company, location,
industry, total_laid_off, `date`, stage,
country, funds_raised_millions) AS row_num
from layoffs_staging
)
Delete
FROM duplicate_cte
Where row_num > 1;







CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT*
FROM layoffs_staging2
WHERE row_num > 1;

insert into layoffs_staging2
select*,
row_number()over(
PARTITION BY company, location,
industry, total_laid_off, `date`, stage,
country, funds_raised_millions) AS row_num
from layoffs_staging;


Delete
from layoffs_staging2
Where row_num > 1;

select*
from layoffs_staging2;



-- Standardizing Data

select company, trim(company)
From layoffs_staging2;

update layoffs_staging2
set company = trim(company);

select distinct industry
From layoffs_staging2;


update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

select distinct Country, Trim(trailing'.' From country)
From layoffs_staging2
Order by 1;

update layoffs_staging2
set country = Trim(trailing'.' From country)
where Country like 'United States%' ;

Select`date`
from layoffs_staging2;

update layoffs_staging2
Set `date` = str_to_date(`date`, '%m/%d/%Y');


alter table layoffs_staging2
Modify column `date` Date;

select*
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_staging2
where industry is null
or industry = '';

update layoffs_staging2
set industry = null
where industry = '';

select *
from layoffs_staging2
where company = 'airbnb';

select *
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
where (t1.industry is null or T1.industry = '')
and t2.industry is not null;


select t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
where (t1.industry is null or T1.industry = '')
and t2.industry is not null;


update layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null 
and t2.industry is not null;

select *
from layoffs_staging2
where company like 'bally%';

select*
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select*
from layoffs_staging2;

alter table layoffs_staging2
drop column row_num;


-- Data Cleaning Project Completed-- 

-- 1. Remove Duplicates
-- 2. Standardize The Data
-- 3. Null Values or Blank Values
-- 4. Remove Any Columns or Rows












