-- Average, minimum and maximum prices; median, 10th and 90th percentiles of prices per YEAR

SELECT
    year_of_date,
    MIN(price_eur_per_mwh) AS min_price,
    MAX(price_eur_per_mwh) AS max_price,
    ROUND(AVG(price_eur_per_mwh), 2) AS avg_price,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_eur_per_mwh) AS NUMERIC), 2) AS median_price,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY price_eur_per_mwh) AS NUMERIC), 2) AS p10_price,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY price_eur_per_mwh) AS NUMERIC), 2) AS p90_price
FROM analysis_table
GROUP BY year_of_date
ORDER BY year_of_date;


-- Number and share of hours with a price less than or equal to 0 per YEAR

SELECT
    year_of_date,
    COUNT(*) AS total_hours,
    COUNT(*) FILTER (WHERE price_eur_per_mwh <= 0) AS count_negative_0_price_hours,
    ROUND(100.0 * COUNT(*) FILTER (WHERE price_eur_per_mwh <= 0) / COUNT(*), 2) AS share_negative_0_price_hours
FROM analysis_table
GROUP BY year_of_date
ORDER BY year_of_date;


/* Creating daily_price_info VIEW 
   that contains year, season, date, price zone, MAX, MIN, AVG prices, 
   and daily spread, maximum price minus minimum price of the day */

CREATE VIEW daily_price_info AS

SELECT
    year_of_date,
    season,
    local_date,
    price_zone,
    MAX(price_eur_per_mwh) AS daily_max_price,
    MIN(price_eur_per_mwh) AS daily_min_price,
    ROUND(AVG(price_eur_per_mwh), 2) AS daily_avg_price,
    MAX(price_eur_per_mwh) - MIN(price_eur_per_mwh) AS daily_spread
FROM analysis_table
GROUP BY year_of_date, season, price_zone, local_date
ORDER BY year_of_date, local_date;


-- Calculating median, 10th and 90th percentiles of the daily spread per YEAR

SELECT
    year_of_date,
    COUNT(*) AS number_of_days,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS median_daily_spread,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS p10_daily_spread,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS p90_daily_spread
FROM daily_price_info
GROUP BY year_of_date
ORDER BY year_of_date;


-- Thresholds' analysis

SELECT
    year_of_date,
    COUNT(*) AS total_days,
    
    COUNT(*) FILTER (WHERE daily_spread > 50) AS "50_threshold",
    ROUND(CAST((COUNT(*) FILTER (WHERE daily_spread > 50) * 100.0) / COUNT(*) AS NUMERIC), 2) AS "50_threshold_share",
    
    COUNT(*) FILTER (WHERE daily_spread > 100) AS "100_threshold",
    ROUND(CAST((COUNT(*) FILTER (WHERE daily_spread > 100) * 100.0) / COUNT(*) AS NUMERIC), 2) AS "100_threshold_share",
    
    COUNT(*) FILTER (WHERE daily_spread > 150) AS "150_threshold",
    ROUND(CAST((COUNT(*) FILTER (WHERE daily_spread > 150) * 100.0) / COUNT(*) AS NUMERIC), 2) AS "150_threshold_share",
    
    COUNT(*) FILTER (WHERE daily_spread > 200) AS "200_threshold",
    ROUND(CAST((COUNT(*) FILTER (WHERE daily_spread > 200) * 100.0) / COUNT(*) AS NUMERIC), 2) AS "200_threshold_share",
    
    COUNT(*) FILTER (WHERE daily_spread > 250) AS "250_threshold",
    ROUND(CAST((COUNT(*) FILTER (WHERE daily_spread > 250) * 100.0) / COUNT(*) AS NUMERIC), 2) AS "250_threshold_share"
FROM daily_price_info
GROUP BY year_of_date
ORDER BY year_of_date;


-- Comparing the median daily spread with the difference between median max price and median min price

SELECT
    year_of_date,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS median_daily_spread,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_max_price) AS NUMERIC), 2) AS median_daily_max_price,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_min_price) AS NUMERIC), 2) AS median_daily_min_price,
    ROUND(
        CAST(
            PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_max_price) - PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_min_price) 
            AS NUMERIC), 
        2) AS difference_in_medians
FROM daily_price_info
GROUP BY year_of_date
ORDER BY year_of_date;


-- Analyzing the relative spread, daily spread divided by daily average price

SELECT
    year_of_date,
    COUNT(*) FILTER (WHERE daily_avg_price <= 0) AS count_above_0_price_days,
    ROUND(
        CAST(
            PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread / daily_avg_price) FILTER (WHERE daily_avg_price > 0) 
            AS NUMERIC), 
        2) AS median_relative_spread,
    ROUND(
        CAST(
            PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY daily_spread / daily_avg_price) FILTER (WHERE daily_avg_price > 0) 
            AS NUMERIC), 
        2) AS p10_relative_spread,
    ROUND(
        CAST(
            PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY daily_spread / daily_avg_price) FILTER (WHERE daily_avg_price > 0) 
            AS NUMERIC), 
        2) AS p90_relative_spread
FROM daily_price_info
GROUP BY year_of_date
ORDER BY year_of_date;


-- Table for yearly changes in price levels

WITH median_price_levels AS (
    SELECT
        year_of_date,
        COUNT(*) AS total_days,
        ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_price) AS NUMERIC), 2) AS median_daily_avg_price,
        ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS median_daily_spread,
        ROUND(
            CAST(
                PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread / daily_avg_price) FILTER (WHERE daily_avg_price > 0) 
                AS NUMERIC), 
            2) AS median_relative_spread
    FROM daily_price_info
    GROUP BY year_of_date
),

previous_price_levels AS (
    SELECT
        year_of_date,
        total_days,
        median_daily_avg_price,
        LAG(median_daily_avg_price) OVER (ORDER BY year_of_date) AS prev_avg_price,
        median_daily_spread,
        LAG(median_daily_spread) OVER (ORDER BY year_of_date) AS prev_daily_spread,
        median_relative_spread,
        LAG(median_relative_spread) OVER (ORDER BY year_of_date) AS prev_relative_spread
    FROM median_price_levels
)

SELECT
    year_of_date,
    total_days,
    median_daily_avg_price,
    ROUND(100.0 * (median_daily_avg_price - prev_avg_price) / prev_avg_price, 2) AS avg_price_change,
    median_daily_spread,
    ROUND(100.0 * (median_daily_spread - prev_daily_spread) / prev_daily_spread, 2) AS daily_spread_change,
    median_relative_spread,
    ROUND(100.0 * (median_relative_spread - prev_relative_spread) / prev_relative_spread, 2) AS relative_spread_change
FROM previous_price_levels
ORDER BY year_of_date;


-- Anaylzing hours of the day: How do days look like throughout years?

WITH median_prices_of_hours AS (
    SELECT
        year_of_date,
        hour_of_day,
        ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_eur_per_mwh) AS NUMERIC), 2) AS median_price_of_hour
    FROM analysis_table
    GROUP BY year_of_date, hour_of_day
),

hour_prices_ranking AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY year_of_date ORDER BY median_price_of_hour, hour_of_day) AS rank_cheapest_prices,
        RANK() OVER (PARTITION BY year_of_date ORDER BY median_price_of_hour DESC, hour_of_day) AS rank_highest_prices
    FROM median_prices_of_hours
)

SELECT
    year_of_date,
    MAX(median_price_of_hour) FILTER (WHERE rank_highest_prices = 1) AS max_price,
    MAX(median_price_of_hour) FILTER (WHERE rank_cheapest_prices = 1) AS min_price,
    MAX(median_price_of_hour) FILTER (WHERE rank_highest_prices = 1)
    - MAX(median_price_of_hour) FILTER (WHERE rank_cheapest_prices = 1) AS difference_max_min,
    MAX(hour_of_day) FILTER (WHERE rank_highest_prices = 1) AS max_price_hour,
    MAX(hour_of_day) FILTER (WHERE rank_cheapest_prices = 1) AS min_price_hour
FROM hour_prices_ranking
GROUP BY year_of_date
ORDER BY year_of_date;


-- Analyzing the hours with price less than that day's average price

WITH table_with_daily_avg AS (
    SELECT
        year_of_date,
        season,
        local_date,
        hour_of_day,
        price_eur_per_mwh,
        AVG(price_eur_per_mwh) OVER (PARTITION BY local_date) AS daily_avg_price
    FROM analysis_table
),

price_comparison AS (
    SELECT
        year_of_date,
        season,
        local_date,
        COUNT(*) FILTER (WHERE price_eur_per_mwh < daily_avg_price) AS below_daily_avg_count,
        COUNT(*) FILTER (WHERE price_eur_per_mwh < (0.7 * daily_avg_price)) AS below_70_pct_of_avg_count,
        COUNT(*) FILTER (WHERE price_eur_per_mwh < (0.8 * daily_avg_price)) AS below_80_pct_of_avg_count,
        COUNT(*) FILTER (WHERE price_eur_per_mwh < (0.9 * daily_avg_price)) AS below_90_pct_of_avg_count
    FROM table_with_daily_avg
    GROUP BY year_of_date, season, local_date
)

SELECT
    year_of_date,
    season,
    COUNT(*) AS days_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE below_70_pct_of_avg_count >= 1) / COUNT(*), 2) AS share_days_with_below_70_pct,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY below_daily_avg_count) AS below_avg_median_count,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY below_70_pct_of_avg_count) AS below_70_pct_median_count,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY below_80_pct_of_avg_count) AS below_80_pct_median_count,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY below_90_pct_of_avg_count) AS below_90_pct_median_count
FROM price_comparison
GROUP BY year_of_date, season
ORDER BY year_of_date;


-- Table of median prices per year, month and hour

SELECT
    year_of_date,
    month_of_year,
    hour_of_day,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_eur_per_mwh) AS NUMERIC), 2) AS median_price,
    COUNT(*) hour_counts
FROM analysis_table
GROUP BY year_of_date, month_of_year, hour_of_day
ORDER BY year_of_date, month_of_year, hour_of_day;


-- Analyzing the extreme hours in a day

WITH extreme_hours_table AS (
    SELECT
        local_date,
        hour_of_day,
        price_eur_per_mwh,
        ROW_NUMBER() OVER (PARTITION BY local_date ORDER BY price_eur_per_mwh, hour_of_day) AS lowest_price_ranking,
        ROW_NUMBER() OVER (PARTITION BY local_date ORDER BY price_eur_per_mwh DESC, hour_of_day) AS highest_price_ranking
    FROM analysis_table
)

SELECT
    local_date,
    MAX(hour_of_day) FILTER (WHERE highest_price_ranking = 1) AS max_price_hour,
    MAX(hour_of_day) FILTER (WHERE lowest_price_ranking = 1) AS min_price_hour,
    MAX(price_eur_per_mwh) FILTER (WHERE highest_price_ranking = 1) AS max_price_of_day,
    MAX(price_eur_per_mwh) FILTER (WHERE lowest_price_ranking = 1) AS min_price_of_day
FROM extreme_hours_table
GROUP BY local_date
ORDER BY local_date;


-- Analyzing when in a day extreme hours occur

WITH extreme_hours_analysis AS (
    SELECT
        year_of_date,
        season,
        local_date,
        FIRST_VALUE(hour_of_day) OVER (
            PARTITION BY local_date ORDER BY price_eur_per_mwh, hour_of_day) AS min_price_hour,
        FIRST_VALUE(hour_of_day) OVER (
            PARTITION BY local_date ORDER BY price_eur_per_mwh DESC, hour_of_day) AS max_price_hour
    FROM analysis_table
),

time_buckets_in_day AS (
    SELECT DISTINCT
        year_of_date,
        season,
        local_date,
        CASE
            WHEN min_price_hour BETWEEN 0 AND 5 THEN 'night'
            WHEN min_price_hour BETWEEN 6 AND 9 THEN 'morning'
            WHEN min_price_hour BETWEEN 10 AND 17 THEN 'midday' -- midday is set to between 10 and 17 for minimum price hours because in sunny days minimum price hours tend to fall in this window
            WHEN min_price_hour BETWEEN 18 AND 21 THEN 'evening'
            WHEN min_price_hour BETWEEN 22 AND 23 THEN 'late night'
            ELSE 'unassigned'
        END AS min_hour_bucket,
        CASE
            WHEN max_price_hour BETWEEN 0 AND 5 THEN 'night'
            WHEN max_price_hour BETWEEN 6 AND 9 THEN 'morning'
            WHEN max_price_hour BETWEEN 10 AND 16 THEN 'midday' -- midday is set for this time period for maximum price hours because max price hours are common in winter season where hour 17 is almost evening
            WHEN max_price_hour BETWEEN 17 AND 21 THEN 'evening'
            WHEN max_price_hour BETWEEN 22 AND 23 THEN 'late night'
            ELSE 'unassigned'
        END AS max_hour_bucket
    FROM extreme_hours_analysis
)

SELECT
    year_of_date,
    season,
    COUNT(*) AS total_days,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY year_of_date, season), 2) AS share_of_season,
    min_hour_bucket AS bucket_type,
    'MIN' AS metric_type
FROM time_buckets_in_day
GROUP BY year_of_date, season, min_hour_bucket

UNION ALL

SELECT
    year_of_date,
    season,
    COUNT(*) AS total_days,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY year_of_date, season), 2) AS share_of_season,
    max_hour_bucket AS bucket_type,
    'MAX' AS metric_type
FROM time_buckets_in_day
GROUP BY year_of_date, season, max_hour_bucket

ORDER BY year_of_date, season, metric_type, total_days DESC;