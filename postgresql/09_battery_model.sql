--- Creating a VIEW that contains sums of daily extreme hours for different durations

DROP VIEW IF EXISTS daily_profits;

CREATE VIEW daily_profits AS

WITH daily_price_rankings AS (
    SELECT
        year_of_date,
        season,
        local_date,
        hour_of_day,
        price_eur_per_mwh,
        ROW_NUMBER() OVER(PARTITION BY local_date ORDER BY price_eur_per_mwh DESC, hour_of_day) AS ranking_highest_price,
        ROW_NUMBER() OVER(PARTITION BY local_date ORDER BY price_eur_per_mwh, hour_of_day) AS ranking_lowest_price
    FROM analysis_table
)
SELECT
    year_of_date,
    season,
    local_date,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_highest_price <= 1) AS sum_1_peak_hour,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_highest_price <= 2) AS sum_2_peak_hours,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_highest_price <= 4) AS sum_4_peak_hours,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_lowest_price <= 1) AS sum_1_cheap_hour,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_lowest_price <= 2) AS sum_2_cheap_hours,
    SUM(price_eur_per_mwh) FILTER (WHERE ranking_lowest_price <= 4) AS sum_4_cheap_hours
FROM daily_price_rankings
GROUP BY year_of_date, season, local_date;



-- Checking what would be the daily margin with different efficiency rates for the given duration per YEAR

SELECT
    e.eta,
    year_of_date,
    COUNT(*) AS days,
    ROUND(AVG(GREATEST(0, e.eta * sum_1_peak_hour - sum_1_cheap_hour)), 2) AS margin_1_hour,
    ROUND(AVG(GREATEST(0, e.eta * sum_2_peak_hours - sum_2_cheap_hours)), 2) AS margin_2_hours,
    ROUND(AVG(GREATEST(0, e.eta * sum_4_peak_hours - sum_4_cheap_hours)), 2) AS margin_4_hours
FROM daily_profits
CROSS JOIN (VALUES (0.75), (0.80), (0.85), (0.90)) AS e(eta)
GROUP BY e.eta, year_of_date
ORDER BY e.eta, year_of_date;


-- Checking what would be the daily margin with different efficiency rates for the given duration per YEAR and SEASON

SELECT
    e.eta,
    year_of_date,
    season,
    COUNT(*) AS days,
    ROUND(AVG(GREATEST(0, e.eta * sum_1_peak_hour - sum_1_cheap_hour)), 2) AS margin_1_hour,
    ROUND(AVG(GREATEST(0, e.eta * sum_2_peak_hours - sum_2_cheap_hours)), 2) AS margin_2_hours,
    ROUND(AVG(GREATEST(0, e.eta * sum_4_peak_hours - sum_4_cheap_hours)), 2) AS margin_4_hours
FROM daily_profits
CROSS JOIN (VALUES (0.75), (0.80), (0.85), (0.90)) AS e(eta)
GROUP BY e.eta, year_of_date, season
ORDER BY e.eta, year_of_date, season;



-- Analyzing the median, 10th and 90th percentiles of the daily margin per YEAR

WITH margins AS (
    SELECT
        e.eta,
        year_of_date,
        local_date,
        ROUND(GREATEST(0, e.eta * sum_1_peak_hour - sum_1_cheap_hour), 2) AS margin_1_hour,
        ROUND(GREATEST(0, e.eta * sum_2_peak_hours - sum_2_cheap_hours), 2) AS margin_2_hours,
        ROUND(GREATEST(0, e.eta * sum_4_peak_hours - sum_4_cheap_hours), 2) AS margin_4_hours
    FROM daily_profits
    CROSS JOIN (VALUES (0.80), (0.85), (0.88), (0.90)) AS e(eta)
)

SELECT
    eta,
    year_of_date,
    COUNT(*) AS total_days,
    SUM(margin_1_hour)  AS annual_total_margin_1h_per_mw,
    SUM(margin_2_hours) AS annual_total_margin_2h_per_mw,
    SUM(margin_4_hours) AS annual_total_margin_4h_per_mw,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS median_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS median_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS median_margin_4h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS p10_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS p10_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS p10_margin_4h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS p90_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS p90_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS p90_margin_4h
FROM margins
GROUP BY eta, year_of_date
ORDER BY eta, year_of_date;



-- Analyzing the median, 10th and 90th percentiles of the daily margin per YEAR and SEASON

WITH margins AS (
    SELECT
        e.eta,
        year_of_date,
        season,
        local_date,
        ROUND(GREATEST(0, e.eta * sum_1_peak_hour - sum_1_cheap_hour), 2) AS margin_1_hour,
        ROUND(GREATEST(0, e.eta * sum_2_peak_hours - sum_2_cheap_hours), 2) AS margin_2_hours,
        ROUND(GREATEST(0, e.eta * sum_4_peak_hours - sum_4_cheap_hours), 2) AS margin_4_hours
    FROM daily_profits
    CROSS JOIN (VALUES (0.80), (0.85), (0.88), (0.90)) AS e(eta)
)

SELECT
    eta,
    year_of_date,
    season,
    COUNT(*) AS total_days,
    SUM(margin_1_hour)  AS annual_total_margin_1h_per_mw,
    SUM(margin_2_hours) AS annual_total_margin_2h_per_mw,
    SUM(margin_4_hours) AS annual_total_margin_4h_per_mw,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS median_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS median_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS median_margin_4h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS p10_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS p10_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.1) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS p10_margin_4h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_1_hour)AS NUMERIC), 2) AS p90_margin_1h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_2_hours)AS NUMERIC), 2) AS p90_margin_2h,
    ROUND(CAST(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY margin_4_hours)AS NUMERIC), 2) AS p90_margin_4h
FROM margins
GROUP BY eta, year_of_date, season
ORDER BY eta, year_of_date, season;



-- Comparing the durations

SELECT
    year_of_date,
    COUNT(*) AS total_days,
    ROUND(SUM(GREATEST(0, 0.88 * sum_1_peak_hour - sum_1_cheap_hour)), 2) AS margin_1h_per_mw,
    ROUND(SUM(GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours)), 2) AS margin_2h_per_mw,
    ROUND(SUM(GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours)), 2) AS margin_4h_per_mw,
    ROUND(SUM(GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours)) / SUM(GREATEST(0, 0.88 * sum_1_peak_hour - sum_1_cheap_hour)), 2) AS ratio_4h_1h,
    ROUND(SUM(GREATEST(0, 0.88 * sum_1_peak_hour - sum_1_cheap_hour)) / 1, 2) AS margin_per_1_mwh,
    ROUND(SUM(GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours)) / 2, 2) AS margin_per_2_mwh,
    ROUND(SUM(GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours)) /4, 2) AS margin_per_4_mwh,
    ROUND((SUM(GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours)) - SUM(GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours))) / 2, 2) AS marginal_value_4h_minus_2h,
    ROUND((SUM(GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours)) - SUM(GREATEST(0, 0.88 * sum_1_peak_hour - sum_1_cheap_hour))) / 1, 2) AS marginal_value_2h_minus_1h
FROM daily_profits
GROUP BY year_of_date
ORDER BY year_of_date;


-- Analyzing the trend of annual margin per MW over the years

WITH daily_margins AS (
    SELECT
        year_of_date,
        season,
        GREATEST(0, 0.88 * sum_1_peak_hour  - sum_1_cheap_hour)  AS margin_1h,
        GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours) AS margin_2h,
        GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours) AS margin_4h
    FROM daily_profits
)

SELECT
    year_of_date,
    COUNT(*) AS days,
    ROUND(SUM(margin_1h), 2) AS margin_1h_per_mw,
    ROUND(SUM(margin_2h), 2) AS margin_2h_per_mw,
    ROUND(SUM(margin_4h), 2) AS margin_4h_per_mw,
    COUNT(*) FILTER (WHERE margin_1h = 0) AS floored_days_1h,
    COUNT(*) FILTER (WHERE margin_2h = 0) AS floored_days_2h,
    COUNT(*) FILTER (WHERE margin_4h = 0) AS floored_days_4h
FROM daily_margins
GROUP BY year_of_date
ORDER BY year_of_date;



-- Season included

WITH daily_margins AS (
    SELECT
        year_of_date,
        season,
        GREATEST(0, 0.88 * sum_1_peak_hour  - sum_1_cheap_hour)  AS margin_1h,
        GREATEST(0, 0.88 * sum_2_peak_hours - sum_2_cheap_hours) AS margin_2h,
        GREATEST(0, 0.88 * sum_4_peak_hours - sum_4_cheap_hours) AS margin_4h
    FROM daily_profits
),

season_totals AS (
    SELECT
        year_of_date,
        season,
        COUNT(*)       AS days,
        SUM(margin_1h) AS total_1h,
        SUM(margin_2h) AS total_2h,
        SUM(margin_4h) AS total_4h
    FROM daily_margins
    GROUP BY year_of_date, season
)

SELECT
    year_of_date,
    season,
    days,
    ROUND(total_1h, 2) AS margin_1h_per_mw,
    ROUND(100.0 * total_1h / SUM(total_1h) OVER (PARTITION BY year_of_date), 2) AS season_share_1h_pct,
    ROUND(total_2h, 2) AS margin_2h_per_mw,
    ROUND(100.0 * total_2h / SUM(total_2h) OVER (PARTITION BY year_of_date), 2) AS season_share_2h_pct,
    ROUND(total_4h, 2) AS margin_4h_per_mw,
    ROUND(100.0 * total_4h / SUM(total_4h) OVER (PARTITION BY year_of_date), 2) AS season_share_4h_pct
FROM season_totals
ORDER BY year_of_date, season;