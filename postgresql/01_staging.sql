CREATE SCHEMA IF NOT EXISTS smard_battery_project;

ALTER ROLE CURRENT_USER SET search_path TO smard_battery_project, public;


DROP TABLE IF EXISTS raw_day_ahead_prices;

CREATE TABLE raw_day_ahead_prices (
    pricesID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pricesStartDate TEXT,
    pricesEndDate TEXT,
    pricesGermanyLuxembourg TEXT,
    pricesGerLuxNeighbours TEXT,
    pricesBelgium TEXT,
    pricesDenmark_1 TEXT,
    pricesDenmark_2 TEXT,
    pricesFrance TEXT,
    pricesNetherlands TEXT,
    pricesNorway_2 TEXT,
    pricesAustria TEXT,
    pricesPoland TEXT,
    pricesSweden_4 TEXT,
    pricesSwitzerland TEXT,
    pricesCzech TEXT,
    pricesGerAustLux TEXT,
    pricesNorthernItaly TEXT,
    pricesSlovenia TEXT,
    pricesHungary TEXT
);


DROP TABLE IF EXISTS raw_consumption;

CREATE TABLE raw_consumption (
    consumptionID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    consumptionStartDate TEXT,
    consumptionEndDate TEXT,
    consumptionGridLoad TEXT,
    consumptionGridInclHydroPumped TEXT,
    consumptionHydroPumpedStorage TEXT,
    consumptionResidualLoad TEXT
);


DROP TABLE IF EXISTS raw_generation;

CREATE TABLE raw_generation (
    generationID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    generationStartDate TEXT,
    generationEndDate TEXT,
    generationBiomass TEXT,
    generationHydropower TEXT,
    generationWindOffshore TEXT,
    generationWindOnshore TEXT,
    generationPhotovoltaics TEXT,
    generationOtherRenewable TEXT,
    generationNuclear TEXT,
    generationLignite TEXT,
    generationHardCoal TEXT,
    generationFossilGas TEXT,
    generationHydroPumpedStorage TEXT,
    generationOtherConventional TEXT
);