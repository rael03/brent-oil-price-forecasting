# Brent Crude Oil Price Forecasting

Comparing three time series methods in R to forecast weekly Brent crude oil prices over a 114-week test period.

**Main result:** the linear trend model (OLS) had the lowest forecast error (RMSE 17.8), ahead of Simple Exponential Smoothing (20.0) and Holt's linear trend (26.3). All three models predicted prices that were too high on average.

## Data

- 570 weekly Brent prices, 2015 to 2025, in US dollars per barrel
- Source: U.S. Energy Information Administration, via [FRED (WCOILBRENTEU)](https://fred.stlouisfed.org/series/WCOILBRENTEU)
- Training set: first 456 weeks (80%)
- Test set: last 114 weeks (20%)

## Methods

- Multiplicative time series decomposition
- OLS linear trend with robust standard errors
- 5-week centered moving average
- Simple Exponential Smoothing (SES)
- Holt's linear trend method

## Results

| Model | MAE | MAPE | RMSE |
|---|---|---|---|
| **OLS linear trend** | 15.0 | 21.1% | **17.8** |
| Simple Exponential Smoothing | 18.4 | 25.3% | 20.0 |
| Holt's linear trend | 24.0 | 33.2% | 26.3 |

- Seasonality is small (about ±4%). The largest price movements came from shocks in 2020 and 2022.
- The linear trend explains only 35.3% of the price variation.

## Limitations

- An average error of about 21% is still large.
- The OLS residuals are strongly autocorrelated, so the significance of the trend should be read with caution.
- The models were tested on one period only.

## Next steps

- Use a rolling forecast instead of one split
- Try ARIMA models
- Add economic variables such as oil supply and demand

## About this project

Group project by three students for the Forecasting Methods course, Master's in Economics and Data Science, University of Oldenburg.

**My contribution:** I prepared the R code, which is mostly based on the course code provided by our professor and adapted to the Brent oil data. I also wrote the first part of the report (introduction, data, methodology and time series decomposition).
