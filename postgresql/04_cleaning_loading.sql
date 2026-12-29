INSERT INTO clean_day_ahead_prices
SELECT
    pricesID,
    TO_TIMESTAMP(pricesStartDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    TO_TIMESTAMP(pricesEndDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    NULLIF(REPLACE(pricesGermanyLuxembourg, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesGerLuxNeighbours, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesBelgium, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesDenmark_1, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesDenmark_2, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesFrance, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesNetherlands, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesNorway_2, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesAustria, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesPoland, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesSweden_4, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesSwitzerland, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesCzech, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesGerAustLux, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesNorthernItaly, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesSlovenia, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(pricesHungary, ',', ''), '-')::NUMERIC
FROM raw_day_ahead_prices;


INSERT INTO clean_consumption
SELECT 
    consumptionID,
    TO_TIMESTAMP(consumptionStartDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    TO_TIMESTAMP(consumptionEndDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    NULLIF(REPLACE(consumptionGridLoad, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(consumptionGridInclHydroPumped, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(consumptionHydroPumpedStorage, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(consumptionResidualLoad, ',', ''), '-')::NUMERIC
FROM raw_consumption;


INSERT INTO clean_generation
SELECT
    generationID,
    TO_TIMESTAMP(generationStartDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    TO_TIMESTAMP(generationEndDate, 'Mon DD, YYYY HH12:MI AM')::TIMESTAMP,
    NULLIF(REPLACE(generationBiomass, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationHydropower, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationWindOffshore, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationWindOnshore, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationPhotovoltaics, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationOtherRenewable, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationNuclear, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationLignite, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationHardCoal, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationFossilGas, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationHydroPumpedStorage, ',', ''), '-')::NUMERIC,
    NULLIF(REPLACE(generationOtherConventional, ',', ''), '-')::NUMERIC
FROM raw_generation;