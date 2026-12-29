-- Importing raw datasets into staging tables.


-- Importing day-ahead prices datasets into the day-ahead staging table
COPY raw_day_ahead_prices(
    pricesStartDate, 
    pricesEndDate, 
    pricesGermanyLuxembourg, 
    pricesGerLuxNeighbours, 
    pricesBelgium, 
    pricesDenmark_1, 
    pricesDenmark_2, 
    pricesFrance, 
    pricesNetherlands, 
    pricesNorway_2, 
    pricesAustria, 
    pricesPoland, 
    pricesSweden_4, 
    pricesSwitzerland, 
    pricesCzech, 
    pricesGerAustLux, 
    pricesNorthernItaly, 
    pricesSlovenia, 
    pricesHungary)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/day_ahead_prices_raw/Day-ahead_prices_201601010000_201801010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_day_ahead_prices(
    pricesStartDate, 
    pricesEndDate, 
    pricesGermanyLuxembourg, 
    pricesGerLuxNeighbours, 
    pricesBelgium, 
    pricesDenmark_1, 
    pricesDenmark_2, 
    pricesFrance, 
    pricesNetherlands, 
    pricesNorway_2, 
    pricesAustria, 
    pricesPoland, 
    pricesSweden_4, 
    pricesSwitzerland, 
    pricesCzech, 
    pricesGerAustLux, 
    pricesNorthernItaly, 
    pricesSlovenia, 
    pricesHungary)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/day_ahead_prices_raw/Day-ahead_prices_201801010000_202001010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_day_ahead_prices(
    pricesStartDate, 
    pricesEndDate, 
    pricesGermanyLuxembourg, 
    pricesGerLuxNeighbours, 
    pricesBelgium, 
    pricesDenmark_1, 
    pricesDenmark_2, 
    pricesFrance, 
    pricesNetherlands, 
    pricesNorway_2, 
    pricesAustria, 
    pricesPoland, 
    pricesSweden_4, 
    pricesSwitzerland, 
    pricesCzech, 
    pricesGerAustLux, 
    pricesNorthernItaly, 
    pricesSlovenia, 
    pricesHungary)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/day_ahead_prices_raw/Day-ahead_prices_202001010000_202201010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_day_ahead_prices(
    pricesStartDate, 
    pricesEndDate, 
    pricesGermanyLuxembourg, 
    pricesGerLuxNeighbours, 
    pricesBelgium, 
    pricesDenmark_1, 
    pricesDenmark_2, 
    pricesFrance, 
    pricesNetherlands, 
    pricesNorway_2, 
    pricesAustria, 
    pricesPoland, 
    pricesSweden_4, 
    pricesSwitzerland, 
    pricesCzech, 
    pricesGerAustLux, 
    pricesNorthernItaly, 
    pricesSlovenia, 
    pricesHungary)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/day_ahead_prices_raw/Day-ahead_prices_202201010000_202401010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_day_ahead_prices(
    pricesStartDate, 
    pricesEndDate, 
    pricesGermanyLuxembourg, 
    pricesGerLuxNeighbours, 
    pricesBelgium, 
    pricesDenmark_1, 
    pricesDenmark_2, 
    pricesFrance, 
    pricesNetherlands, 
    pricesNorway_2, 
    pricesAustria, 
    pricesPoland, 
    pricesSweden_4, 
    pricesSwitzerland, 
    pricesCzech, 
    pricesGerAustLux, 
    pricesNorthernItaly, 
    pricesSlovenia, 
    pricesHungary)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/day_ahead_prices_raw/Day-ahead_prices_202401010000_202601010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');


-- Importing actual consumption datasets into the consumption staging table
COPY raw_consumption (
    consumptionStartDate,
    consumptionEndDate,
    consumptionGridLoad,
    consumptionGridInclHydroPumped,
    consumptionHydroPumpedStorage,
    consumptionResidualLoad
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/consumption_raw/Actual_consumption_201601010000_201801010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_consumption (
    consumptionStartDate,
    consumptionEndDate,
    consumptionGridLoad,
    consumptionGridInclHydroPumped,
    consumptionHydroPumpedStorage,
    consumptionResidualLoad
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/consumption_raw/Actual_consumption_201801010000_202001010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_consumption (
    consumptionStartDate,
    consumptionEndDate,
    consumptionGridLoad,
    consumptionGridInclHydroPumped,
    consumptionHydroPumpedStorage,
    consumptionResidualLoad
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/consumption_raw/Actual_consumption_202001010000_202201010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_consumption (
    consumptionStartDate,
    consumptionEndDate,
    consumptionGridLoad,
    consumptionGridInclHydroPumped,
    consumptionHydroPumpedStorage,
    consumptionResidualLoad
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/consumption_raw/Actual_consumption_202201010000_202401010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_consumption (
    consumptionStartDate,
    consumptionEndDate,
    consumptionGridLoad,
    consumptionGridInclHydroPumped,
    consumptionHydroPumpedStorage,
    consumptionResidualLoad
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/consumption_raw/Actual_consumption_202401010000_202601010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');


-- Importing actual generation datasets into the generation staging table
COPY raw_generation (
    generationStartDate,
    generationEndDate,
    generationBiomass,
    generationHydropower,
    generationWindOffshore,
    generationWindOnshore,
    generationPhotovoltaics,
    generationOtherRenewable,
    generationNuclear,
    generationLignite,
    generationHardCoal,
    generationFossilGas,
    generationHydroPumpedStorage,
    generationOtherConventional
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/generation_raw/Actual_generation_201601010000_201801010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_generation (
    generationStartDate,
    generationEndDate,
    generationBiomass,
    generationHydropower,
    generationWindOffshore,
    generationWindOnshore,
    generationPhotovoltaics,
    generationOtherRenewable,
    generationNuclear,
    generationLignite,
    generationHardCoal,
    generationFossilGas,
    generationHydroPumpedStorage,
    generationOtherConventional
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/generation_raw/Actual_generation_201801010000_202001010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_generation (
    generationStartDate,
    generationEndDate,
    generationBiomass,
    generationHydropower,
    generationWindOffshore,
    generationWindOnshore,
    generationPhotovoltaics,
    generationOtherRenewable,
    generationNuclear,
    generationLignite,
    generationHardCoal,
    generationFossilGas,
    generationHydroPumpedStorage,
    generationOtherConventional
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/generation_raw/Actual_generation_202001010000_202201010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_generation (
    generationStartDate,
    generationEndDate,
    generationBiomass,
    generationHydropower,
    generationWindOffshore,
    generationWindOnshore,
    generationPhotovoltaics,
    generationOtherRenewable,
    generationNuclear,
    generationLignite,
    generationHardCoal,
    generationFossilGas,
    generationHydroPumpedStorage,
    generationOtherConventional
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/generation_raw/Actual_generation_202201010000_202401010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');

COPY raw_generation (
    generationStartDate,
    generationEndDate,
    generationBiomass,
    generationHydropower,
    generationWindOffshore,
    generationWindOnshore,
    generationPhotovoltaics,
    generationOtherRenewable,
    generationNuclear,
    generationLignite,
    generationHardCoal,
    generationFossilGas,
    generationHydroPumpedStorage,
    generationOtherConventional
)
FROM '/Users/macbookuz/Desktop/smard_battery_project/data/generation_raw/Actual_generation_202401010000_202601010000_Hour.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ';');