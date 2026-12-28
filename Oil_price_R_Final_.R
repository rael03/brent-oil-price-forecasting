# Library Packages --------------------
library(haven)
library(dplyr)
library(readr)
library(Hmisc)
library(expss)
library(forecast)
library(fpp3)
library(fpp2)
library(lubridate)
library(stargazer)
library(modelsummary)
library(estimatr)
library(ggplot2)
library(tidyverse)
library(DescTools)
library(zoo)
library(xts)
library(data.table)
library(dplyr)

#Import oil_data data--------------------
data <- rename(oil_data, date = observation_date, price = WCOILBRENTEU)
View(data)

#Plot-----------------------------------------------------
plot(data$date, data$price,type ="l",
     main ="Brent Crude Oil Prices (2015-2025)",
     xlab ="Date",
     ylab = "Oil Price(USD per barrel")

#Time Series Object------------------------------------------
is.ts(data)

#Conversion into a ts object---------------------------------
oil_ts <- ts(data$price,
           start = c(2015,1),
           frequency = 52
)

oil_ts

#Decomposition-----------------------------
oil_decom <- decompose(oil_ts,type = "multiplicative")
plot(oil_decom)

#Regression Analysis for Trend component------------------------------------
# We do this by generating a time index for each observation.--------
data <- data |> 
  dplyr::mutate(t = row_number()
  )
## OLS Regression-----------------------------------
reg_ols <- estimatr::lm_robust(price ~ t,
                               data = data)
summary(reg_ols)

# We predict the actual data points-----------------------------------
data$oil_pred <- predict(reg_ols, newdata = data)

# Generate residuals--------------------------
data <- data |> 
  mutate(u_resid = price - oil_pred)

# Plot the original against the residuals-----------------
linear_trend <- ggplot(data = data, aes(x = t)) +
  geom_line(aes(y = price), color = "black") +
  geom_line(aes(y = u_resid), color = "blue")
# Print plot-----------------------------------------
linear_trend

forecast:: checkresiduals(data$u_resid)

# Function-----------------------------------
cma <- function(x, n=5){
  stats::filter(x, rep(1/n,n), sides=2)
}

# Moving Averages 5 ----------------------------------
data <- data |>
  dplyr::arrange(date) |>
  dplyr::mutate(ma_s=cma(price))

# ggplot-----------------------------------------------------
ggplot(data, aes(x= date))+
  geom_line(aes(y=price, color ="raw"), linewidth=0.7)+
  geom_line(aes(y=ma_s, color ="MA 5"), linewidth=0.7)+
  scale_color_manual(values=c("raw"="black",
                              "MA 5"="red")
  )+
  labs(
    title="Moving Averages",
    x="date",
    y="Oil Price (USD)",
    color="series"
  )+
  theme_minimal()

# Data splitting------------------------------------------------------
df_train <- data[1:456,]
df_test <- data[457:570,]

train_ts <- ts(df_train$price,
                start = c(2015,1),
                frequency = 52
)

test_ts <- ts(df_test$price,
              start = c(2023,41),
              frequency = 52)

# Directly estimate-----------------------------
ses <- ets(train_ts, model = "ANN")
summary(ses)

fore_ses <- forecast(ses, h = 114)
fore_ses

autoplot(fore_ses,)+
  autolayer(fitted(fore_ses))

fore_error <- function(actual, predicted){
  tibble(
    ME = mean(actual - predicted),
    MAE = mean(abs(actual - predicted)),
    MAPE = mean(100*abs(actual - predicted)/actual),
    MSE = mean((actual - predicted)^2),
    RMSE = sqrt(mean((actual - predicted)^2))
  )
}

error <- fore_error(test_ts[1:114], fore_ses$mean)
error

# Exponential Smoothing with Trend------------
oil_holt <- forecast::holt(train_ts, h = 114)
summary(oil_holt)
autoplot(oil_holt)
forecast::checkresiduals(oil_holt)

error_holt <- fore_error(test_ts[1:114], oil_holt$mean)
error_holt

# Training set--------------------------------------
reg_train <- estimatr::lm_robust(price ~ t,
                               data = df_train)
summary(reg_train)

# Prediction on the Test Set------------
df_test$reg_pred <- predict(reg_train, newdata = df_test)

# Forecast error-------------------------------------------------
error_reg <- fore_error(df_test$price, df_test$reg_pred)
error_reg


