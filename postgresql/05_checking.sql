/* I converted dash values to NULL during cleaning stage
   The queries below check whether dash values in the raw tables match NULL values in the clean tables
   They count those values in both tables and use UNION to put them together to compare
*/

-- Day-ahead prices comparison

SELECT
    COUNT(*) FILTER (WHERE pricesGermanyLuxembourg = '-') AS pricesGermanyLuxembourg_dashes,
    COUNT(*) FILTER (WHERE pricesGerLuxNeighbours = '-') AS pricesGerLuxNeighbours_dashes,
    COUNT(*) FILTER (WHERE pricesBelgium = '-') AS pricesBelgium_dashes,
    COUNT(*) FILTER (WHERE pricesDenmark_1 = '-') AS pricesDenmark_1_dashes,
    COUNT(*) FILTER (WHERE pricesDenmark_2 = '-') AS pricesDenmark_2_dashes,
    COUNT(*) FILTER (WHERE pricesFrance = '-') AS pricesFrance_dashes,
    COUNT(*) FILTER (WHERE pricesNetherlands = '-') AS pricesNetherlands_dashes,
    COUNT(*) FILTER (WHERE pricesNorway_2 = '-') AS pricesNorway_2_dashes,
    COUNT(*) FILTER (WHERE pricesAustria = '-') AS pricesAustria_dashes,
    COUNT(*) FILTER (WHERE pricesPoland = '-') AS pricesPoland_dashes,
    COUNT(*) FILTER (WHERE pricesSweden_4 = '-') AS pricesSweden_4_dashes,
    COUNT(*) FILTER (WHERE pricesSwitzerland = '-') AS pricesSwitzerland_dashes,
    COUNT(*) FILTER (WHERE pricesCzech = '-') AS pricesCzech_dashes,
    COUNT(*) FILTER (WHERE pricesGerAustLux = '-') AS pricesGerAustLux_dashes,
    COUNT(*) FILTER (WHERE pricesNorthernItaly = '-') AS pricesNorthernItaly_dashes,
    COUNT(*) FILTER (WHERE pricesSlovenia = '-') AS pricesSlovenia_dashes,
    COUNT(*) FILTER (WHERE pricesHungary = '-') AS pricesHungary_dashes
FROM raw_day_ahead_prices

UNION ALL

SELECT
    COUNT(*) FILTER (WHERE prices_germany_luxembourg IS NULL) AS prices_germany_luxembourg_nulls,
    COUNT(*) FILTER (WHERE prices_ger_lux_neighbours IS NULL) AS prices_ger_lux_neighbours_nulls,
    COUNT(*) FILTER (WHERE prices_belgium IS NULL) AS prices_belgium_nulls,
    COUNT(*) FILTER (WHERE prices_denmark_1 IS NULL) AS prices_denmark_1_nulls,
    COUNT(*) FILTER (WHERE prices_denmark_2 IS NULL) AS prices_denmark_2_nulls,
    COUNT(*) FILTER (WHERE prices_france IS NULL) AS prices_france_nulls,
    COUNT(*) FILTER (WHERE prices_netherlands IS NULL) AS prices_netherlands_nulls,
    COUNT(*) FILTER (WHERE prices_norway_2 IS NULL) AS prices_norway_2_nulls,
    COUNT(*) FILTER (WHERE prices_austria IS NULL) AS prices_austria_nulls,
    COUNT(*) FILTER (WHERE prices_poland IS NULL) AS prices_poland_nulls,
    COUNT(*) FILTER (WHERE prices_sweden_4 IS NULL) AS prices_sweden_4_nulls,
    COUNT(*) FILTER (WHERE prices_switzerland IS NULL) AS prices_switzerland_nulls,
    COUNT(*) FILTER (WHERE prices_czech IS NULL) AS prices_czech_nulls,
    COUNT(*) FILTER (WHERE prices_ger_aust_lux IS NULL) AS prices_ger_aust_lux_nulls,
    COUNT(*) FILTER (WHERE prices_northern_italy IS NULL) AS prices_northern_italy_nulls,
    COUNT(*) FILTER (WHERE prices_slovenia IS NULL) AS prices_slovenia_nulls,
    COUNT(*) FILTER (WHERE prices_hungary IS NULL) AS prices_hungary_nulls
FROM clean_day_ahead_prices;


-- Consumtion comparison

SELECT
    COUNT(*) FILTER (WHERE consumptionGridLoad = '-') AS consumptionGridLoad_dashes,
    COUNT(*) FILTER (WHERE consumptionGridInclHydroPumped = '-') AS consumptionGridInclHydroPumped_dashes,
    COUNT(*) FILTER (WHERE consumptionHydroPumpedStorage = '-') AS consumptionHydroPumpedStorage_dashes,
    COUNT(*) FILTER (WHERE consumptionResidualLoad = '-') AS consumptionResidualLoad_dashes
FROM raw_consumption

UNION ALL

SELECT
    COUNT(*) FILTER (WHERE consumption_grid_load IS NULL) AS consumption_grid_load_nulls,
    COUNT(*) FILTER (WHERE consumption_grid_incl_hydro_pumped IS NULL) AS consumption_grid_incl_hydro_pumped_nulls,
    COUNT(*) FILTER (WHERE consumption_hydro_pumped_storage IS NULL) AS consumption_hydro_pumped_storage_nulls,
    COUNT(*) FILTER (WHERE consumption_residual_load IS NULL) AS consumption_residual_load_nulls
FROM clean_consumption;


-- Generation comparison

SELECT
    COUNT(*) FILTER (WHERE generationBiomass = '-') AS generationBiomass_dashes,
    COUNT(*) FILTER (WHERE generationHydropower = '-') AS generationHydropower_dashes,
    COUNT(*) FILTER (WHERE generationWindOffshore = '-') AS generationWindOffshore_dashes,
    COUNT(*) FILTER (WHERE generationWindOnshore = '-') AS generationWindOnshore_dashes,
    COUNT(*) FILTER (WHERE generationPhotovoltaics = '-') AS generationPhotovoltaics_dashes,
    COUNT(*) FILTER (WHERE generationOtherRenewable = '-') AS generationOtherRenewable_dashes,
    COUNT(*) FILTER (WHERE generationNuclear = '-') AS generationNuclear_dashes,
    COUNT(*) FILTER (WHERE generationLignite = '-') AS generationLignite_dashes,
    COUNT(*) FILTER (WHERE generationHardCoal = '-') AS generationHardCoal_dashes,
    COUNT(*) FILTER (WHERE generationFossilGas = '-') AS generationFossilGas_dashes,
    COUNT(*) FILTER (WHERE generationHydroPumpedStorage = '-') AS generationHydroPumpedStorage_dashes,
    COUNT(*) FILTER (WHERE generationOtherConventional = '-') AS generationOtherConventional_dashes
FROM raw_generation

UNION ALL

SELECT
    COUNT(*) FILTER (WHERE generation_biomass IS NULL) AS generation_biomass_nulls,
    COUNT(*) FILTER (WHERE generation_hydropower IS NULL) AS generation_hydropower_nulls,
    COUNT(*) FILTER (WHERE generation_wind_offshore IS NULL) AS generation_wind_offshore_nulls,
    COUNT(*) FILTER (WHERE generation_wind_onshore IS NULL) AS generation_wind_onshore_nulls,
    COUNT(*) FILTER (WHERE generation_photovoltaics IS NULL) AS generation_photovoltaics_nulls,
    COUNT(*) FILTER (WHERE generation_other_renewables IS NULL) AS generation_other_renewables_nulls,
    COUNT(*) FILTER (WHERE generation_nuclear IS NULL) AS generation_nuclear_nulls,
    COUNT(*) FILTER (WHERE generation_lignite IS NULL) AS generation_lignite_nulls,
    COUNT(*) FILTER (WHERE generation_hard_coal IS NULL) AS generation_hard_coal_nulls,
    COUNT(*) FILTER (WHERE generation_fossil_gas IS NULL) AS generation_fossil_gas_nulls,
    COUNT(*) FILTER (WHERE generation_hydro_pumped_storage IS NULL) AS generation_hydro_pumped_storage_nulls,
    COUNT(*) FILTER (WHERE generation_other_conventional IS NULL) AS generation_other_conventional_nulls
FROM clean_generation;


--- The queries below check if loading datasets into tables and cleaning were done correctly or not

-- Cross-table check. Joining three tables on ID and check if their timestamps equal to each other

WITH joint_table AS (
    SELECT
        prices_id,
        prices_start_date,
        clean_consumption.consumption_id,
        clean_consumption.consumption_start_date,
        clean_generation.generation_id,
        clean_generation.generation_start_date
    FROM clean_day_ahead_prices
    FULL OUTER JOIN clean_consumption
        ON prices_id = consumption_id
    FULL OUTER JOIN clean_generation
        ON prices_id = generation_id
    ),

joint_table_2 AS (
    SELECT *,
    CASE
        WHEN (prices_start_date = consumption_start_date 
            AND consumption_start_date = generation_start_date
            ) THEN 'yes'
        ELSE 'no'
    END AS dates_match
FROM joint_table
)

SELECT dates_match, count(*)
FROM joint_table_2
GROUP BY dates_match;


/* Timestamp order check. 
   Our CSV files' resolution is hourly. So interval between timestamps should have 4 distinct values:
   1 hour: on almost every row 
   2 hours: on spring clock-change days where clock changes from 1:00 AM to 3:00 AM
   0 hour: on autumn clock-change days where clock shows 2:00 AM twice
   NULL: only on the first row
*/

-- Day-ahead prices table check
WITH prices AS (
    SELECT
        prices_id,
        prices_start_date,
        LAG(prices_start_date) OVER (ORDER BY prices_id) AS previous_time
    FROM clean_day_ahead_prices
),

prices_with_time_interval AS (
    SELECT 
        *, 
        prices_start_date - previous_time AS prices_time_interval
    FROM prices
)

SELECT prices_time_interval, COUNT(*) AS count
FROM prices_with_time_interval
GROUP BY prices_time_interval;


-- Consumption table check
WITH consumption AS (
    SELECT
        consumption_id,
        consumption_start_date,
        LAG(consumption_start_date) OVER (ORDER BY consumption_id) AS previous_time
    FROM clean_consumption
),

consumption_with_time_interval AS (
    SELECT
        *,
        consumption_start_date - previous_time AS consumption_interval
    FROM consumption
)

SELECT consumption_interval, COUNT(*) AS count
FROM consumption_with_time_interval
GROUP BY consumption_interval;


-- Generation table check
WITH generation AS (
    SELECT
        generation_id,
        generation_start_date,
        LAG(generation_start_date) OVER (ORDER BY generation_id) AS previous_time
    FROM clean_generation
),

generation_with_time_interval AS (
    SELECT
        *,
        generation_start_date - previous_time AS generation_interval
    FROM generation
)

SELECT generation_interval, COUNT(*) AS count
FROM generation_with_time_interval
GROUP BY generation_interval;


-- SMARD's residual load is grid load minus wind (offshore and onshore) minues photovoltaics
-- I will recalculate it and compare it with actual residual load

WITH difference_of_residuals AS (
    SELECT
        consumption_id,
        consumption_start_date,
        consumption_residual_load,
        consumption_grid_load,
        generation_wind_offshore,
        generation_wind_onshore,
        generation_photovoltaics,
        consumption_grid_load - (generation_wind_offshore + generation_wind_onshore) 
        - generation_photovoltaics AS computed_residual_load
    FROM clean_consumption
    FULL OUTER JOIN clean_generation
        ON consumption_id = generation_id
)

SELECT
    consumption_id,
    consumption_start_date,
    consumption_residual_load,
    computed_residual_load,
    consumption_residual_load - computed_residual_load AS residual_difference
FROM difference_of_residuals
ORDER BY ABS(consumption_residual_load - computed_residual_load) DESC;


/* Until Oct 1, 2018, Germany, Luxembourg, and Austria were in the same price zone.
   Then, Austria left. There are two price columns that are relevant to Germany:
   1: Germany-Luxembourg-Austria, until Oct 1, 2018
   2: Germany-Luxembourg, after Oct 1, 2018

   These two columns should not have overlaps in the dataset. I will check this with query below */

SELECT 
    COUNT(*) AS price_column_overlaps
FROM clean_day_ahead_prices
WHERE (prices_germany_luxembourg IS NULL AND prices_ger_aust_lux IS NULL)
    OR (prices_germany_luxembourg IS NOT NULL AND prices_ger_aust_lux IS NOT NULL);