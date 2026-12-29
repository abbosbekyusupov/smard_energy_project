# German electricity prices and battery storage analysis

#### Question: 
Is there enough daily price swing in the German day-ahead electricity market to make a battery pay, will it last, and which duration (1, 2 or 4 hours) captures it?

#### Short answer: 
In my model, yes. The daily price swing is large and it grew a lot over the ten years. A 4-hour battery earns about three times what a 1-hour battery earns, but each extra hour of storage adds less than the one before. The margin was much higher in 2021–2022 (an energy crisis), but it stayed well above the old level in 2023–2025. These are gross, upper-bound figures, so a real battery might earn less.

## Key findings

- **The cheapest hour moved from night to midday.** The cheapest hour of the median day was 03:00–04:00 from 2016 to 2021, and 13:00–14:00 from 2022. The most expensive hour stayed at about 19:00.
- **The gap between the cheapest and the most expensive hour grew.** For the median day, the difference was about 15 EUR/MWh in 2016 and about 76 EUR/MWh in 2025.
- **Very cheap hours became common in the sunny months.** I call an hour "very cheap" when its price is below 70% of that day's average price. In 2016 such hours were most common in January–February (78% of days), and in the other seasons 31–56% of days. In 2025 this changed: 92% of summer days, 88% of spring days and 80% of September–October days had at least one very cheap hour. In January–February (41%) and November–December (34%) they were the least common.
- **A longer battery earns more, but with a lower return for each extra hour.** The margin of a 4-hour battery is about 3.1–3.3 times the margin of a 1-hour battery in every year. Each extra MWh of storage earns less than the one before it.
- **The margin rose a lot after 2020.** For a 1-hour battery (88% efficiency), the margin was about 7,000–10,000 EUR per MW per year in 2016–2020. It reached its peak of about 53,500 in 2022. It fell in 2023, and then rose again to about 38,000 in 2025, which is several times the old level.

**These are gross, upper-bound figures: perfect foresight, one cycle a day, no costs.**

## Data and licence

Source: Bundesnetzagentur | SMARD.de. Licence: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). I cleaned and aggregated the data.

Download page: https://www.smard.de/en/downloadcenter/download-market-data/

I use three SMARD tables. All are hourly, from 1 Jan 2016 to 31 Dec 2025.

1. Main category: Electricity generation → Data category: Actual generation → Country: Germany
2. Main category: Electricity consumption → Data category: Actual consumption → Country: Germany
3. Main category: Market → Data category: Day-ahead prices → Country: Germany

## What I did

- I loaded the three raw datasets into staging tables. All columns are TEXT, so the raw format stays untouched.
- I made a second set of tables for the clean data. I cleaned the values and loaded them from the staging tables in one step.
- I joined the three clean tables (prices, consumption and generation) on their id column into one analysis view.
- I analyzed the price patterns: the highest and lowest prices, the daily average, the median, and the 10th and 90th percentiles of the hourly prices. I checked how large the daily spreads are, and at which hours and in which seasons the cheapest and most expensive hours happen.
- I looked at how the daily spread relates to the main drivers (solar, wind and electricity demand), using group comparisons and correlations.
- At the end, I calculated the margin of a battery for 1, 2 and 4 hours of storage, at 88% round-trip efficiency (other values are used for testing).

## Key choices

The full list with reasons and checks is in [`decisions.md`](decisions.md). These are the most important ones:

- **Clock-change days.** Germany changes the clock two times a year. In spring one day has 23 hours. In autumn one day has 25 hours, and the hour from 02:00 to 03:00 comes two times, so two rows have the same timestamp. I join the tables on the `id` column, not on the timestamp. Each table has an identity `id`, which keeps the original order of the rows.
- **Price zone.** Until 30 Sep 2018, Germany, Austria and Luxembourg were one price zone. From 1 Oct 2018 Austria left, and the German price is the Germany-Luxembourg price. I want the German market for all ten years, so I make one price column: I use the Germany-Luxembourg price when it exists, and the older zone price when it does not. A label column says which one it is.
- **Missing values.** In the raw files a missing value is a dash. I change every dash to NULL. I never change it to 0 and I do not fill the gaps. A missing value is not a zero, and a zero would be counted as a real measurement. Check: for every column, the number of dashes in the staging table equals the number of NULLs in the clean table.
- **Spreads and statistics.** The price level was very different between years, especially in 2021–2022. So I also use the relative spread (the daily spread divided by the daily average price), only on days with an average price above 0. I use medians and percentiles, not means, because a few crisis days can double a mean.
- **Battery model.**
  - Power is 1 MW. Storage is 1, 2 or 4 hours, so 1, 2 or 4 MWh.
  - One cycle per day. The battery buys in the N cheapest hours and sells in the N most expensive hours of the same day.
  - It knows all 24 prices of the day in advance (perfect foresight).
  - Round-trip efficiency: 88% is the base case. 80%, 85% and 90% are for testing. All of them are my assumptions.
  - If a day gives a loss, the battery does not trade and the margin is 0.
  - Formula: for each day, margin = max(0, 0.88 × (sum of the N highest prices) − (sum of the N lowest prices)). The unit is EUR per MW.

## How to reproduce

You need PostgreSQL ([add your version]) and a tool to run SQL files, for example psql or VS Code with a SQL extension.

1. **Download the data.** Go to the [SMARD download center](https://www.smard.de/en/downloadcenter/download-market-data/). Download the three tables listed above, with hourly resolution, from 1 Jan 2016 to 31 Dec 2025, as CSV. Save them in the `data/` folder. The data is not in this repository.
2. **Create an empty database** in PostgreSQL.
3. **Run the SQL files in the `postgresql/` folder in this order.** In `02_import.sql`, change the file paths to the place where you saved the CSV files.

| File | What it does |
| --- | --- |
| `01_staging.sql` | Creates the staging tables (all columns as text) |
| `02_import.sql` | Loads the CSV files into the staging tables |
| `03_create_clean_tables.sql` | Creates the clean tables with the right data types |
| `04_cleaning_loading.sql` | Cleans the text values and loads the clean tables |
| `05_checking.sql` | Checks the data (row counts, missing values, time steps, residual load) |
| `06_analysis_view.sql` | Joins the three tables into one view, `analysis_table` |
| `07_price_patterns.sql` | Daily spreads, price by hour, when the cheapest and most expensive hours happen |
| `08_drivers.sql` | How the daily spread relates to solar, wind and load |
| `09_battery_model.sql` | Daily battery margin for 1, 2 and 4 hours, and yearly totals |

4. **Check that it worked.** After step 05 you should see:
   - 87,672 rows in each of the three clean tables (10 years, 3,653 days).
   - 10 days with 23 hours (spring) and 10 days with 25 hours (autumn).
   - No missing value in the price column of `analysis_table`.

If your numbers are different, something went wrong in the import. Check the file paths and the number format of the CSV files (see `raw_dataset_features.md`).

## Limitations

Please read the results with these limits in mind.

- **The margin is an upper bound, not a forecast and not a profit.** The model knows all 24 prices of the day in advance, uses the best hours of the day with no rule about order, makes one cycle a day, and ignores all costs: investment, running costs, fees, taxes and the ageing of the battery. A real battery earns less than the model. I did not measure how much less.
- **Only the day-ahead market is used.** Real batteries can also trade in other markets (intraday, balancing and others). So real revenue can be different from my numbers, higher or lower.
- **The model has no effect on the market.** It assumes the battery does not change prices. If many batteries are built, they buy at the cheap hours and sell at the expensive hours, and the daily price differences get smaller. Past margins do not show what the margin will be in the future.
- **The past is not the future.** The years 2021 and 2022 were an energy crisis, and they have a large share of the ten-year total. Solar and wind capacity, gas prices and the rules of the market keep changing.
- **The price series has a break in 2018.** Until 30 Sep 2018 the price is for a zone with Germany, Austria and Luxembourg. After that it is Germany and Luxembourg.
- **Hourly data hides what happens inside the hour.** Prices can move inside one hour, so the real price swings are probably a bit larger than I show. The market changed to 15-minute products in October 2025, but I use hourly values for all years to keep one series.
- **Correlations are not causes.** Solar, wind and demand move together with the season, so a link between the spread and one of them does not prove that it is the reason. Groups of 60 to 90 days are small, so weak correlations can be noise. I describe the data and do not run formal statistical tests.
- **Efficiency is an assumption.** I use 88% as a base case and test other values. These are not measured values for a specific battery.
- **Small gaps in the source data.** A few columns have missing values on a few days (not used in the results). They are listed in `decisions.md`.
- **One country and one period.** The results are for Germany, 2016 to 2025. They do not say anything about other markets.

## Next steps

- Measure how much the upper bound overstates the margin. A real battery must charge before it sells, so I will add this rule and compare the results.
- Test how sensitive the results are: other efficiency values, a "more batteries" scenario where the daily price differences get smaller by 10, 20 and 30%, results without the crisis years, and results only for the period after the zone change.
- Add simple costs (investment and ageing) from a cited source, to get closer to a payback estimate.
- Repeat the main calculations in Python to cross-check the SQL results, and make the charts for this page.
- Build interactive Tableau dashboards for prices, price drivers and battery margins.
- Use the 15-minute prices for the last months of 2025, and test whether they change the picture.
- Add gas and carbon prices to explain the price level in 2021 and 2022.
