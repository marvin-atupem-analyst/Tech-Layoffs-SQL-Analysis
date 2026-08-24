CREATE DATABASE tech_layoffs_project;

SELECT *
FROM tech_layoffs_til_2025;

CREATE table tech_layoffs2
SELECT *
FROM tech_layoffs_til_2025
;

SELECT *
FROM tech_layoffs2;

SELECT *, row_number() over(partition by company,Location_HQ,Region,USState,Country,Continent,Laid_Off,Date_layoffs,Company_Size_before_Layoffs,Percentage)
FROM tech_layoffs2
;

SELECT Company, trim(Company)
FROM tech_layoffs2;

UPDATE tech_layoffs2
SET Company = trim(Company);

SELECT DISTINCT Location_HQ
FROM tech_layoffs2
order by 1;

SELECT USState, Country
from tech_layoffs2
where USState = 'non';

UPDATE tech_layoffs2
SET USState = null
WHERE USState = 'non';

SELECT DISTINCT Stage
FROM tech_layoffs2
order by 1;

SELECT Company,Industry
FROM tech_layoffs2
where (Industry = 'Transportation'
or Industry = 'Transportion')
and Company = 'moovit';

UPDATE tech_layoffs2
SET industry = 'Transportation'
WHERE industry = 'Transportion';

SELECT *
FROM tech_layoffs2;

select Date_layoffs,str_to_date(Date_layoffs,'%Y-%m-%d')
FROM tech_layoffs2;

UPDATE tech_layoffs2
SET Date_layoffs = str_to_date(Date_layoffs,'%Y-%m-%d');

ALTER TABLE tech_layoffs2
MODIFY COLUMN Date_layoffs DATE;

SELECT *
FROM tech_layoffs2;


-- EDA QUESTIONS
-- 1. What are the absolute maximum and minimum layoffs recorded in a single day?

SELECT max(Laid_Off) as highest_laid_off, min(Laid_Off) as lowest_laid_off
FROM tech_layoffs2;

-- 2. What are the top 5 industries hit hardest by job losses?

SELECT Industry,SUM(Laid_Off) AS job_losses
FROM tech_layoffs2 
group by Industry
order by job_losses DESC
limit 5
;

-- 3. What does the timeline look like year by year?

SELECT *
FROM tech_layoffs2
;

SELECT `Year`,sum(laid_off), count(company),avg(percentage)
from tech_layoffs2
where `year` is not null
group by `year`
order by `year` asc;

-- 4. What continents had the most layout in each year?

SELECT continent, sum(laid_off)
from tech_layoffs2
group by continent
order by sum(laid_off) desc;

SELECT continent,`year`, sum(laid_off)
from tech_layoffs2
group by continent,`year`
order by `year` asc,sum(laid_off) desc ; 

WITH Ranked_Continents AS 
( SELECT `year`,continent, sum(laid_off) as total_laid_off, dense_rank() over (partition by `year` order by sum(laid_off) desc) as ranking
from tech_layoffs2
where `year` is not null and continent is not null
group by `year`,Continent)
SELECT `year`, continent,total_laid_off
from Ranked_Continents
where ranking = 1
order by `year`asc;

-- 5. what state of USA had the most laid_off and also had the most money raised?

SELECT *
FROM tech_layoffs2;

SELECT USState, sum(Laid_Off) AS total_laid_off
FROM tech_layoffs2
where country = 'USA'
group by USState
order by total_laid_off desc;

SELECT USState, sum(Money_Raised_in__mil) AS total_money_raised
FROM tech_layoffs2
where country = 'USA'
group by USState
order by total_money_raised desc;

-- 6. What is the total number of people laid off across the entire dataset and what was the average size?

SELECT sum(laid_off), avg(Laid_Off)
From tech_layoffs2;

-- 7. what individual company laid_off event let go of the highest percentage of thier workforce?

SELECT company,Company_Size_after_layoffs, laid_off, max(percentage) as highest_percentage
FROM tech_layoffs2
group by company,Company_Size_after_layoffs, laid_off
order by highest_percentage desc, laid_off desc
;

-- 8. what are the top 5 largest single day layoff events recorded in the laid_off colomn?

select Date_layoffs, laid_off
FROM tech_layoffs2
order by Laid_Off DESC
limit 5;

-- 9. WHICH top 10 companies have laid_off the absolute most employees in total?

SELECT Company, sum(laid_off) as total_laid_off
FROM tech_layoffs2
group by company
order by total_laid_off desc
limit 10;

-- 10.which industries took the heaviest economic hits?
SELECT *
FROM tech_layoffs2;

SELECT industry, sum(Laid_Off)
from tech_layoffs2
group by Industry
order by sum(Laid_Off) desc
limit 5
;

-- 11. which continents and countries experienced the highest volumns of layoffs?

SELECT continent, sum(laid_off)
from tech_layoffs2
group by Continent
order by sum(laid_off) desc
;

SELECT Country, sum(laid_off)
from tech_layoffs2
group by Country
order by sum(laid_off) desc
;

-- 12. how do the total layoffs compare year by year? is the trend accelerating or slowing down?

WITH YearlyTotals as
(select `year`,sum(laid_off) as total_laid_off
from tech_layoffs2
where `year` is not null
group by `year`)
select `year`, total_laid_off, sum(total_laid_off) over(order by `year`asc) as rolling_total_by_year
from YearlyTotals
order by `year` asc
;

-- 13. what is the rolling monthly total of layoffs across the entrire timeline?
WITH MonthlyTotals as
(select `year`,substring(date_layoffs,6,2) as `month`,sum(laid_off) as total_laid_off
from tech_layoffs2
where date_layoffs is not null and Laid_Off is not null
group by `year`,substring(date_layoffs,6,2)
)
select `year`,`month`, total_laid_off , sum(total_laid_off) over(order by `year`,`month` asc) as rolling_total_by_month
from MonthlyTotals
order by `year`,`month` asc
;

-- 14. which funding stage is the most vulnerably to massive downsizing?
select *
from tech_layoffs2;

select Stage, sum(Laid_Off)
from tech_layoffs2
where Laid_Off is not null
group by Stage
order by sum(Laid_Off) desc;

-- 15. Is there a correlation between the amount of money a company raised and the total number of employees they laid off?

select Company,sum(Laid_Off), sum(Money_Raised_in__mil)
from tech_layoffs2
where Laid_Off is not null
group by Company
order by sum(Laid_Off), sum(Money_Raised_in__mil) desc;

select
	CASE
		when Money_Raised_in__mil < 100 then '1. Under $100M Funding'
        when Money_Raised_in__mil between 100 and 999 then '2. $100M - $999M Funding'
        when Money_Raised_in__mil between 1000 and 9999 then '3. $1B - $9.9B Funding'
        else '4. $10B+ MEGA GIANTS'
	END as funding_bracket,
    count(distinct company) as company_count,
    sum(laid_off) as total_laid_off,
    round(avg(laid_off),0) as average_layoff_per_event
from tech_layoffs2
where Money_Raised_in__mil is not null and laid_off is not null
group by funding_bracket
order by funding_bracket asc;
