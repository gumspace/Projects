# Projects

Data analysis projects from my BS in Economics at UT Arlington and from work. Most of it is in R, plus some SQL, Python and Tableau. Each folder has the data and the code, so you can rerun anything here.

## COVID Stringency and Employment Recovery

My capstone. Did states with stricter COVID-19 restrictions get their jobs back more slowly?

I used monthly nonfarm employment for the lower 48 states from January 2015 to December 2025 and split the states at the median of their average Oxford Stringency Index score (March 2020 to December 2022), 24 stricter and 24 less strict. Then I ran a difference-in-differences model with state and month fixed effects. The month fixed effects soak up the April 2020 crash that hit every state at once, so what's left is the gap between the two groups. Standard errors are clustered by state.

Result: after March 2020, jobs in the stricter states grew about 2.4% less (p = 0.04). Once I control for population, the gap after 2022 mostly goes away, because the stricter states also grew more slowly in population.

- `final_capstone.R`: all the models, tests and figures
- `capstone_48_states.xlsx`: the state-month panel

## Liquor Sales Forecasting

Forecast of monthly U.S. beer, wine and liquor store sales (Census Bureau, millions of dollars) for September 2026 to August 2027, using data from January 1992 to August 2026.

I took a Box-Cox transform, one regular and one seasonal difference, and tried 17 seasonal ARIMA models. SARIMA(2,1,0)(2,1,3)[12] had the lowest AIC, AICc and BIC. I held out March to August 2026 and compared it against three ETS models:

| Model | RMSE | MAE | MAPE |
|---|---|---|---|
| SARIMA(2,1,0)(2,1,3) | 114.0 | 100.8 | 1.81% |
| ETS(A,A,A) | 118.9 | 98.1 | 1.72% |
| ETS(M,A,M) | 119.1 | 108.2 | 1.89% |
| ETS(M,Ad,M) | 120.8 | 110.1 | 1.92% |

ETS(A,A,A) was closest overall and got the six-month total almost exactly right. SARIMA had the lowest RMSE. Refit on all the data, SARIMA forecasts about $68.9 billion for the next 12 months, 1.3% more than the 12 months before.

- `Liquorsales.R`: transformation, model selection, Ljung-Box test, ETS comparison and the forecast
- `liquor_sales.csv`: the monthly sales data

## Medical Expenses Regression

What drives total medical spending? I used IPUMS Health Survey microdata for 2,016 people and ran simple and multiple OLS regressions, with RESET and Breusch-Pagan tests. Doctor visits and age matter most. Income barely matters.

- `MedReg.R`: the regressions and tests
- `MedExpenses_Final.csv`, `MedExpenses_residuals.csv`: the data and the residuals
- `medical-expenses-paper.pdf`: the write-up
- `article_images/`: the figures

## Workplace Shift Behavior Dashboard

Tracks shift swaps, releases and pickups for a delivery team. The data gets updated weekly in Supabase, and I analyze it with SQL. [Live Tableau dashboard](https://public.tableau.com/app/profile/gum4001/viz/WorkplaceShiftBehaviorDashboard/WorkplaceShiftBehavior)

- `shift_swap_project.sql`: the queries
- `data/shift_requests_project.csv`: the shift request data

## US vs China GDP Growth Efficiency

Compares the U.S. and China from 1990 to 2019 using World Bank GDP, CO2 emissions and population data, to see how much growth each country gets for the carbon it puts out. Done in Python with Jupyter.

- `data/USvsCHINAgrowthefficiency.ipynb`: the notebook
- `data/USvChina.csv`: raw data
- `data/US_vs_China_Growth_Efficiency_with_Calculations.csv`: data with the calculated measures
