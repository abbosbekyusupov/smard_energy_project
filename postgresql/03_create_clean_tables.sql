DROP TABLE IF EXISTS clean_day_ahead_prices;

CREATE TABLE clean_day_ahead_prices (
    prices_id INT PRIMARY KEY,
    prices_start_date TIMESTAMP NOT NULL,
    prices_end_date TIMESTAMP NOT NULL,
    prices_germany_luxembourg NUMERIC,
    prices_ger_lux_neighbours NUMERIC,
    prices_belgium NUMERIC,
    prices_denmark_1 NUMERIC,
    prices_denmark_2 NUMERIC,
    prices_france NUMERIC,
    prices_netherlands NUMERIC,
    prices_norway_2 NUMERIC,
    prices_austria NUMERIC,
    prices_poland NUMERIC,
    prices_sweden_4 NUMERIC,
    prices_switzerland NUMERIC,
    prices_czech NUMERIC,
    prices_ger_aust_lux NUMERIC,
    prices_northern_italy NUMERIC,
    prices_slovenia NUMERIC,
    prices_hungary NUMERIC
);


DROP TABLE IF EXISTS clean_consumption;

CREATE TABLE clean_consumption (
    consumption_id INT PRIMARY KEY,
    consumption_start_date TIMESTAMP NOT NULL,
    consumption_end_date TIMESTAMP NOT NULL,
    consumption_grid_load NUMERIC,
    consumption_grid_incl_hydro_pumped NUMERIC,
    consumption_hydro_pumped_storage NUMERIC,
    consumption_residual_load NUMERIC
);


DROP TABLE IF EXISTS clean_generation; 

CREATE TABLE clean_generation (
    generation_id INT PRIMARY KEY,
    generation_start_date TIMESTAMP NOT NULL,
    generation_end_date TIMESTAMP NOT NULL,
    generation_biomass NUMERIC,
    generation_hydropower NUMERIC,
    generation_wind_offshore NUMERIC,
    generation_wind_onshore NUMERIC,
    generation_photovoltaics NUMERIC,
    generation_other_renewables NUMERIC,
    generation_nuclear NUMERIC,
    generation_lignite NUMERIC,
    generation_hard_coal NUMERIC,
    generation_fossil_gas NUMERIC,
    generation_hydro_pumped_storage NUMERIC,
    generation_other_conventional NUMERIC
);