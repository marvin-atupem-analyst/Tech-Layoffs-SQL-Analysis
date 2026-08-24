# My Tech Layoffs SQL Project (2020 - 2025)

# What is this project about?
I found a raw dataset on Kaggle that tracks tech layoffs around the world. It was very messy and had a lot of mistakes, so I loaded it into MySQL Workbench to clean it up and find out what actually happened to the tech job market over the last few years.

# Part 1: How I Cleaned the Data

A. Fixing Typos: The industry column had a lot of sloppy spelling mistakes. For example, some rows said 'transportation' and others said 'transportion'. I used UPDATE queries to fix them so they match.
B. Cleaning up USState: For countries outside the US, the state column had 'non' written inside the cells. I changed all of those 'non' text words to actual NULL values so the database reads them as blank.
C. Fixing the Date Column: The date column was imported as text, which meant I couldn't filter by year or month. I used the STR_TO_DATE function to fix the text pattern and then changed the column type to a real DATE.

# Part 2: What I Found (My EDA Notes)

A. The Big Numbers
- Total Layoffs: Across the whole dataset, 494,92 people lost their jobs. The average layoff size was about 301 people.
- The Big Outliers: The highest number of layoffs in a single day was 22,000 people on April 23, 2025. The smallest was just 3 people. 
- Going Out of Business: A company called ‘Katerra’ had a 100% layoff, meaning they completely shut down and let go of all 2,434 workers.

B. Rankings
- Worst Industries: The Consumer industry was hit the hardest with 58,627 layoffs. Retail was second with 52,984.
- Worst Companies: Intel had the highest total layoffs with 37,022 cuts. Amazon was second with 27,150 and Meta was third with 24,600.
- Locations: North America and the United States had the most layoffs. Inside the US, California was the worst spot with 228,004 layoffs.

C. Timeline and Funding Trends
- The Trend: Layoffs started going up fast after 2021 and hit the absolute peak in 2023 with 160,983 layoffs. Since then, the numbers have been slowing down every year.
- Company Stages: Companies that are Post-IPO (publicly traded on the stock market) had way more layoffs than early-stage startups.
- My Tech Lesson: I ran into a big mistake where my window functions kept repeating the same rolling totals over and over. I learned how to use a CTE (Common Table Expression) to group the data by time first, and that fixed the duplicate bug.
