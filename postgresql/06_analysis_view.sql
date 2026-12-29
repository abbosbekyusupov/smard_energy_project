DROP VIEW IF EXISTS analysis_table;

CREATE VIEW analysis_table AS
    SELECT
        prices_id,
        prices_start_date,
        prices_end_date,
        prices_start_date::DATE AS local_date,
        EXTRACT(YEAR FROM prices_start_date)::INT AS year_of_date,
        CASE
            WHEN EXTRACT(MONTH FROM prices_start_date)::INT IN (1, 2) THEN 'Jan-Feb'
            WHEN EXTRACT(MONTH FROM prices_start_date)::INT IN (3, 4, 5) THEN 'Mar-May'
            WHEN EXTRACT(MONTH FROM prices_start_date)::INT IN (6, 7, 8) THEN 'Jun-Aug'
            WHEN EXTRACT(MONTH FROM prices_start_date)::INT IN (9, 10) THEN 'Sep-Oct'
            WHEN EXTRACT(MONTH FROM prices_start_date)::INT IN (11, 12) THEN 'Nov-Dec'
        END AS season,
        EXTRACT(MONTH FROM prices_start_date)::INT AS month_of_year,
        EXTRACT(HOUR FROM prices_start_date)::INT AS hour_of_day,
        EXTRACT(ISODOW FROM prices_start_date)::INT AS day_number_in_week,
        TO_CHAR(prices_start_date, 'FMDay') AS week_day,
        EXTRACT(ISODOW FROM prices_start_date) IN (6, 7) AS is_weekend,
        COALESCE(prices_germany_luxembourg, prices_ger_aust_lux) AS price_eur_per_mwh,
        CASE
            WHEN prices_germany_luxembourg IS NOT NULL THEN 'DE-LU'
            WHEN prices_ger_aust_lux IS NOT NULL THEN 'DE-AT-LU'
        END AS price_zone,
        clean_consumption.consumption_grid_load AS consumption_grid_load_mwh,
        clean_consumption.consumption_grid_incl_hydro_pumped AS consumption_grid_incl_hydro_pumped_mwh,
        clean_consumption.consumption_hydro_pumped_storage AS consumption_hydro_pumped_storage_mwh,
        clean_consumption.consumption_residual_load AS consumption_residual_load_mwh,
        clean_generation.generation_biomass AS generation_biomass_mwh,
        clean_generation.generation_hydropower AS generation_hydropower_mwh,
        clean_generation.generation_wind_offshore AS generation_wind_offshore_mwh,
        clean_generation.generation_wind_onshore AS generation_wind_onshore_mwh,
        clean_generation.generation_photovoltaics AS generation_photovoltaics_mwh,
        clean_generation.generation_other_renewables AS generation_other_renewables_mwh,
        clean_generation.generation_nuclear AS generation_nuclear_mwh,
        clean_generation.generation_lignite AS generation_lignite_mwh,
        clean_generation.generation_hard_coal AS generation_hard_coal_mwh,
        clean_generation.generation_fossil_gas AS generation_fossil_gas_mwh,
        clean_generation.generation_hydro_pumped_storage AS generation_hydro_pumped_storage_mwh,
        clean_generation.generation_other_conventional AS generation_other_conventional_mwh
    FROM clean_day_ahead_prices
    JOIN clean_consumption
        ON prices_id = consumption_id
    JOIN clean_generation
        ON prices_id = generation_id;