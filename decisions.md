Project: German day-ahead electricity prices and battery storage

1. Data
    I use three SMARD tables: day-ahead prices, electricity consumption and electricity generation. All are hourly, from 1 Jan 2016 to 31 Dec 2025.

    Downloaded tables: 
    1. Main category: Electricity generation --> Data category: Actual generation --> Country: Germany
    2. Main category: Electricity consumption --> Data category: Actual consumption --> Country: Germany
    3. Main category: Market --> Data category: Day-ahead prices --> Country: Germany

    Source: Bundesnetzagentur | SMARD.de. Licence is CC BY 4.0
    https://www.smard.de/en/downloadcenter/download-market-data/

    Files: 01_staging.sql, 02_import.sql

2. Time: 87,672 rows and the clock change
    Decision: I keep one local timestamp for each row (German local time, no time zone). I do not convert to UTC. I join the tables on id, not on the timestamp. Each table has an identity id column. The id keeps the original order of the rows.

    Why: Germany changes the clock two times a year. In spring one day has 23 hours. In autumn one day has 25 hours, and the hour from 02:00 to 03:00 comes two times. So in autumn two rows have the same timestamp. If I join on the timestamp, these rows match 2 × 2 and I get extra rows. The id is different for every row, so the join is safe.

    Evidence: There are 3,653 days in ten years. There are 10 spring days (23 hours) and 10 autumn days (25 hours). They compensate each other, so the total is 3,653 × 24 = 87,672 rows. Normal years have 8,760 rows. Leap years (2016, 2020, 2024) have 8,784 rows.

    Effect: The day with 23 or 25 hours has a different number of hours. This matters when I count hours per day. I use COUNT per day and do not assume 24.

    Files: 01_staging.sql, 03_create_clean_tables.sql, 04_cleaning_loading.sql, 05_checking.sql

3. Missing values
    Decision: In the raw files a missing value is a dash -. I change every dash to NULL. I never change it to 0 and I do not fill the gaps.

    Why: A missing value is not a zero. If I put 0, the averages and correlations use a number that was never measured.

    Evidence: For every column, I counted the dashes in the staging table and the NULLs in the clean table. The numbers are equal.

    Effect: AVG, SUM and CORR skip NULL without a warning. So in the analysis I use only days with complete data and I count how many days I removed.

    Known gaps in the source:
        - Pumped-storage generation, pumped-storage consumption and grid load including pumped storage: no data on 21 Jan 2018, 2 Aug 2018, 3 Aug 2018 and 23 Aug 2018 (96 hours).
        - Other renewables: no data on 8 Nov 2016 (24 hours).
        - Nuclear: NULL from 30 Jan 2024. The last nuclear plants closed in April 2023. The source shows zeros between April 2023 and January 2024.

    Rule for these columns: I do not use them in the results.

    Core columns: price, grid load, solar, wind and residual load. These have no NULL on any day.

    Files: 04_cleaning_loading.sql, 05_checking.sql

4. Price zone change in October 2018
    Decision: I make one price column. If the Germany-Luxembourg (DE-LU) price exists, I use it. If not, I use the Germany-Austria-Luxembourg (DE-AT-LU) price (COALESCE). I add a label column that says which zone the price comes from.

    Why: Until 30 Sep 2018, Germany, Austria and Luxembourg were one price zone. From 1 Oct 2018 Austria left, and the German price is the DE-LU price. I want the German market, so I need both columns to have ten years.

    Evidence: 63,577 hours have a DE-LU price. The other 24,095 hours use the DE-AT-LU price. There is no NULL in the final price. I also compared Austria's own price with the DE-LU price after 2018. In that comparison Austria had a daily spread 7% to 15% lower, and the two prices became more different over time.

    Effect: The price before October 2018 is not exactly the same series as after it. So I read results across 2018 with care. I can also show results only from October 2018 as a second view.

    Files: 06_analysis_view.sql

5. Residual load
    Decision: I use the residual load column from the source.

    Why: The source says that residual load = grid load − wind (offshore and onshore) − solar. I made my own calculation with this formula and compared.

    Evidence: My value and the source value are the same within 0.02 MW on all rows except 70 rows. The biggest difference is −16.50 MW (0.03% of the value) on 6 Jan 2021. The other differences are from −4.00 to 13.88 MW, and all are 0.02% or less.

    Effect: None that I can see. The differences are small.

    Files: 05_checking.sql

6. Analysis table
    Decision: I make one view, analysis_table, with one row for each hour. It has the price (and zone label), the consumption and generation columns, and date fields (year, month, hour, weekday, weekend flag).

    Why: All analysis queries start from one place, so the definitions are the same everywhere.

    Evidence: 87,672 rows, no NULL price, 10 different years.

    Effect: If I change a definition in the view, all results change. I must run the files again in order.

    Files: 06_analysis_view.sql

7. Seasons and parts of the day
    Decision, seasons: I use five groups: Jan–Feb, Mar–May, Jun–Aug, Sep–Oct and Nov–Dec.

    Why: Normal winter has December from one year and January–February from the next year. When I group by year and season, this mixes two years. My five groups are always inside one calendar year.

    Effect: My groups are not the same as the usual four seasons, so my results are not directly comparable with other work. Sep–Oct and Nov–Dec also mix different months. When month detail is important, I use the month.

    Decision, parts of the day: I put each hour in a group:

    Group	        Hours for the cheapest hour	    Hours for the most expensive hour
    night	                0–5	                                0–5
    morning	                6–9	                                6–9
    midday	                10–17	                           10–16
    evening	                18–21	                           17–21
    late night	            22–23	                           22–23

    Why the two sets are different: The cheapest hour is often in the sunny midday, so I make midday longer (until 17). The most expensive hour is often in the evening, and in winter it starts at around 17, so evening starts at 17 for it.

    Evidence: Every hour from 0 to 23 is in a group, and there is no hour in two groups. I use an ELSE 'unassigned' branch as a check, and it did not appear.

    Files: 07_price_patterns.sql

8. How I measure the price swing
    Decision, daily spread: For each day, the daily spread is the highest hourly price minus the lowest hourly price (EUR/MWh).

    Decision, relative spread: The relative spread is the daily spread divided by the daily average price. I used it for the days with the daily average price > 0 as a rule and daily average price > 10 as a robustness check.

    Why: The price level was very different between years, especially 2021 to 2022. On days with an average near zero or below zero, the ratio is not useful.

    Evidence: The rule (average > 0) removes 30 days from 3,653. Another check with average > 10 removes 87 rows. When I ranked the days by the relative spread, the share of top days in December went from 18.7% to 10.9%, and in November from 15.3% to 5.0%. This shows that the first ranking in euros was mostly a price level effect. With and without the floor of 10 the result is almost the same (March is the only month that changes much).

    Decision, medians: I use the median and the 10th and 90th percentiles, not the mean. A few crisis days can double a mean. I always show the number of days.

    Decision, top days: "Top days" are the highest 10% of days, counted inside each year. I do not mix the years, because the price level changes a lot between years.

    Decision, ties: When two hours have the same price, I use the hour of the day as a second sort column. I use ROW_NUMBER, not RANK, because RANK gives the same number to tied prices and the sums are wrong.

    Files: 07_price_patterns.sql, 08_drivers.sql

9. Drivers of the spread
    Decision: I look at solar, onshore wind, offshore wind, grid load and residual load (daily average, and also the midday and evening values). I do not use nuclear, fossil generation or pumped storage as drivers.

    Why: Solar, wind and load are set by the weather and the clock. Nuclear changes in steps from year to year, not from day to day. Fossil generation and pumped storage mostly react to the price, so they are a result and not a reason.

    Files: 08_drivers.sql

10. Battery model
    Decision: I model a battery with these assumptions:

    Power is 1 MW. Storage is 1, 2 or 4 hours, so 1, 2 or 4 MWh.
    One cycle per day. The battery buys in the N cheapest hours and sells in the N most expensive hours of the same day.
    The battery knows the prices of the day before it trades.
    Round-trip efficiency: 88% is the base case. 80%, 85%, and 90% are for testing. All of them are my assumptions.
    If a day gives a loss, the battery does not trade, and the margin is 0.

    Formula: For each day, margin = max(0, 0.88 × (sum of the N highest prices) − (sum of the N lowest prices)). The unit is EUR per MW.

    Why: It is the simplest model that answers the question: is there enough daily price swing for a battery, and what duration gets most of it?

    How I calculate: I calculate the margin for each day first, with the zero floor. Then I add the days to get the year. I never calculate from yearly averages, because the best hours and the zero floor only work on one day. For ratios, I divide yearly totals. I do not average daily ratios.

    Evidence: In my checks, the sum of the N highest prices is never lower than the sum of the N lowest prices. Each sum has exactly N hours. In the first version, I used RANK and found 47 days with tied prices that made the sums wrong, so I changed to ROW_NUMBER.

    Units: The main unit is EUR per MW per year. To get EUR per MWh of storage, I divide by N.

    Effect: The numbers are an upper bound. A real battery earns less. It cannot sell before it has charged, it does not know the future prices, and it has costs. I have not yet measured how large the difference is.

    Files: 09_battery_model.sql