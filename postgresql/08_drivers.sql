-- Creating a view for daily price drivers

DROP VIEW IF EXISTS daily_driver_analysis;

CREATE VIEW daily_driver_analysis AS
WITH daily_price_driver AS (
    SELECT
        year_of_date,
        season,
        month_of_year,
        local_date,
        ROUND(AVG(generation_photovoltaics_mwh), 2) AS daily_avg_solar,
        ROUND(AVG(generation_wind_offshore_mwh), 2) AS daily_avg_wind_offshore,
        ROUND(AVG(generation_wind_onshore_mwh), 2) AS daily_avg_wind_onshore,
        ROUND(AVG(consumption_grid_load_mwh), 2) AS daily_avg_grid_load,
        ROUND(AVG(consumption_residual_load_mwh), 2) AS daily_avg_residual_load,
        ROUND(
            AVG(consumption_residual_load_mwh) FILTER (WHERE hour_of_day BETWEEN 10 AND 16),
            2) AS midday_avg_residual_load,
        ROUND(
            AVG(consumption_residual_load_mwh) FILTER (WHERE hour_of_day BETWEEN 17 AND 21),
            2) AS evening_avg_residual_load,
        ROUND(
            AVG(consumption_residual_load_mwh) FILTER (WHERE hour_of_day BETWEEN 17 AND 21) - 
            AVG(consumption_residual_load_mwh) FILTER (WHERE hour_of_day BETWEEN 10 AND 16),
            2) AS evening_minus_midday
    FROM analysis_table
    GROUP BY year_of_date, season, month_of_year, local_date
)

SELECT
    d.year_of_date,
    d.season,
    d.month_of_year,
    d.local_date,
    d.daily_avg_solar,
    d.daily_avg_wind_offshore,
    d.daily_avg_wind_onshore,
    d.daily_avg_grid_load,
    d.daily_avg_residual_load,
    d.midday_avg_residual_load,
    d.evening_avg_residual_load,
    d.evening_minus_midday,
    daily_price_info.daily_spread,
    ROUND(daily_price_info.daily_spread / daily_price_info.daily_avg_price, 2) AS daily_relative_spread,
    daily_price_info.daily_max_price,
    daily_price_info.daily_min_price,
    daily_price_info.daily_avg_price,
    NTILE(10) OVER(PARTITION BY d.year_of_date ORDER BY daily_price_info.daily_spread DESC NULLS LAST) AS daily_spread_buckets
FROM daily_price_driver AS d
JOIN daily_price_info
    ON d.local_date = daily_price_info.local_date;



-- Comparing the top 10% of the days with the rest per YEAR and SEASON

SELECT
    year_of_date,
    season,
    COUNT(*) AS days_count,
    CASE
        WHEN daily_spread_buckets = 1 THEN 'top 10%'
        ELSE 'rest'
    END AS daily_spread_label,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread) AS NUMERIC), 2) AS median_daily_spread,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_solar) AS NUMERIC), 2) AS median_solar,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_offshore) AS NUMERIC), 2) AS median_wind_offshore,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_onshore) AS NUMERIC), 2) AS median_wind_onshore,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_grid_load) AS NUMERIC), 2) AS median_grid_load,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_residual_load) AS NUMERIC), 2) AS median_residual_load
FROM daily_driver_analysis
GROUP BY year_of_date, season, daily_spread_label
ORDER BY year_of_date, daily_spread_label DESC, days_count DESC;



-- Checking in which months of the year top days mostly happen

SELECT
    month_of_year,
    COUNT(*) AS total_days,
    COUNT(*) FILTER (WHERE daily_spread_buckets = 1) AS count_top_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE daily_spread_buckets = 1) / COUNT(*), 2) AS share_of_top_days,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_spread) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_daily_spread,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_solar) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_solar,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_offshore) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_wind_offshore,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_onshore) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_wind_onshore,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_grid_load) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_grid_load,
    ROUND(CAST(
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_residual_load) FILTER (WHERE daily_spread_buckets = 1) 
        AS NUMERIC), 2) AS median_residual_load
FROM daily_driver_analysis
GROUP BY month_of_year
ORDER BY share_of_top_days DESC;



-- Anaylzing the correlation between the daily spread and price drivers per YEAR and SEASON

SELECT
    season,
    ROUND(CAST(CORR(daily_spread, daily_avg_solar) AS NUMERIC), 2) AS corr_spread_solar,
    ROUND(CAST(CORR(daily_spread, daily_avg_wind_offshore) AS NUMERIC), 2) AS corr_spread_wind_offshore,
    ROUND(CAST(CORR(daily_spread, daily_avg_wind_onshore) AS NUMERIC), 2) AS corr_spread_wind_onshore,
    ROUND(CAST(CORR(daily_spread, daily_avg_residual_load) AS NUMERIC), 2) AS corr_spread_residual_load,
    ROUND(CAST(CORR(daily_spread, midday_avg_residual_load) AS NUMERIC), 2) AS corr_spread_midday_residual,
    ROUND(CAST(CORR(daily_spread, evening_avg_residual_load) AS NUMERIC), 2) AS corr_spread_evening_residual,
    ROUND(CAST(CORR(daily_spread, evening_minus_midday) AS NUMERIC), 2) AS corr_spread_evening_minus_midday_residual
FROM daily_driver_analysis
GROUP BY season
ORDER BY corr_spread_solar DESC;

SELECT
    year_of_date,
    season,
    ROUND(CAST(CORR(daily_spread, daily_avg_solar) AS NUMERIC), 2) AS corr_spread_solar,
    ROUND(CAST(CORR(daily_spread, daily_avg_wind_offshore) AS NUMERIC), 2) AS corr_spread_wind_offshore,
    ROUND(CAST(CORR(daily_spread, daily_avg_wind_onshore) AS NUMERIC), 2) AS corr_spread_wind_onshore,
    ROUND(CAST(CORR(daily_spread, daily_avg_residual_load) AS NUMERIC), 2) AS corr_spread_residual_load,
    ROUND(CAST(CORR(daily_spread, midday_avg_residual_load) AS NUMERIC), 2) AS corr_spread_midday_residual,
    ROUND(CAST(CORR(daily_spread, evening_avg_residual_load) AS NUMERIC), 2) AS corr_spread_evening_residual,
    ROUND(CAST(CORR(daily_spread, evening_minus_midday) AS NUMERIC), 2) AS corr_spread_evening_minus_midday_residual
FROM daily_driver_analysis
GROUP BY year_of_date, season
ORDER BY year_of_date, corr_spread_solar DESC;



-- Comparing the top 10% of the days with the rest per YEAR and SEASON by RELATIVE SPREAD

WITH buckets_relative_spread AS (
    SELECT
        year_of_date,
        season,
        daily_relative_spread,
        daily_avg_solar,
        daily_avg_wind_offshore,
        daily_avg_wind_onshore,
        daily_avg_grid_load,
        daily_avg_residual_load,
        NTILE(10) OVER (
            PARTITION BY year_of_date ORDER BY daily_spread / daily_avg_price DESC
            ) AS relative_spread_buckets
    FROM daily_driver_analysis
    WHERE daily_avg_price > 0
)

SELECT
    year_of_date,
    season,
    COUNT(*) AS days_count,
    CASE
        WHEN relative_spread_buckets = 1 THEN 'top 10%'
        ELSE 'rest'
    END AS relative_spread_label,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_relative_spread) AS NUMERIC), 2) AS median_relative_spread,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_solar) AS NUMERIC), 2) AS median_solar,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_offshore) AS NUMERIC), 2) AS median_wind_offshore,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_wind_onshore) AS NUMERIC), 2) AS median_wind_onshore,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_grid_load) AS NUMERIC), 2) AS median_grid_load,
    ROUND(CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_avg_residual_load) AS NUMERIC), 2) AS median_residual_load
FROM buckets_relative_spread
GROUP BY year_of_date, season, relative_spread_label
ORDER BY year_of_date, relative_spread_label DESC, days_count DESC;



-- Checking in which months of the year top days mostly happen by RELATIVE SPREAD

WITH buckets_relative_spread AS(
    SELECT
        month_of_year,
        daily_relative_spread,
        NTILE(10) OVER (
            PARTITION BY year_of_date ORDER BY daily_spread / daily_avg_price DESC NULLS LAST
            ) AS relative_spread_buckets
    FROM daily_driver_analysis
    WHERE daily_avg_price > 10
)

SELECT
    month_of_year,
    COUNT(*) AS total_days,
    COUNT(*) FILTER (WHERE relative_spread_buckets = 1) AS count_top_days,
    ROUND(100.0 * COUNT(*) FILTER (WHERE relative_spread_buckets = 1) / COUNT(*), 2) AS top_days_share,
    ROUND(
        CAST(
            PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY daily_relative_spread) FILTER (WHERE relative_spread_buckets = 1)
            AS NUMERIC), 
        2) AS median_relative_spread
FROM buckets_relative_spread
GROUP BY month_of_year
ORDER BY top_days_share DESC;



-- Anaylzing the correlation between the daily RELATIVE SPREAD and price drivers per YEAR and SEASON

SELECT
    season,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_solar) AS NUMERIC), 2) AS corr_rel_spread_solar,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_wind_offshore) AS NUMERIC), 2) AS corr_rel_spread_wind_offshore,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_wind_onshore) AS NUMERIC), 2) AS corr_rel_spread_wind_onshore,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_residual_load,
    ROUND(CAST(CORR(daily_relative_spread, midday_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_midday_residual,
    ROUND(CAST(CORR(daily_relative_spread, evening_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_evening_residual,
    ROUND(CAST(CORR(daily_relative_spread, evening_minus_midday) AS NUMERIC), 2) AS corr_rel_spread_evening_minus_midday_residual
FROM daily_driver_analysis
GROUP BY season
ORDER BY corr_rel_spread_solar DESC;

SELECT
    year_of_date,
    season,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_solar) AS NUMERIC), 2) AS corr_rel_spread_solar,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_wind_offshore) AS NUMERIC), 2) AS corr_rel_spread_wind_offshore,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_wind_onshore) AS NUMERIC), 2) AS corr_rel_spread_wind_onshore,
    ROUND(CAST(CORR(daily_relative_spread, daily_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_residual_load,
    ROUND(CAST(CORR(daily_relative_spread, midday_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_midday_residual,
    ROUND(CAST(CORR(daily_relative_spread, evening_avg_residual_load) AS NUMERIC), 2) AS corr_rel_spread_evening_residual,
    ROUND(CAST(CORR(daily_relative_spread, evening_minus_midday) AS NUMERIC), 2) AS corr_rel_spread_evening_minus_midday_residual
FROM daily_driver_analysis
GROUP BY year_of_date, season
ORDER BY year_of_date, corr_rel_spread_solar DESC;