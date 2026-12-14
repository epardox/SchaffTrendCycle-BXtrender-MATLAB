# Price data

[Italiano](README.md) | **English** | [Español](README.es.md)

The price files are not included in the repository. `run_thesis.m` expects these daily CSV files in this folder:

| File | Yahoo Finance ticker | Security | Thesis figures |
|---|---|---|---|
| `MSFT.csv` | MSFT | Microsoft | 1.1 |
| `AMZN.csv` | AMZN | Amazon | 2.1, 2.14–2.16, 5.6 |
| `AAPL.csv` | AAPL | Apple | 2.3 |
| `GOOG.csv` | GOOG | Alphabet (Google) | 2.5, 4.2–4.8, 4.12–4.13, 5.8–5.11 |
| `ISP.MI.csv` | ISP.MI | Intesa Sanpaolo | 2.6 |
| `UCG.MI.csv` | UCG.MI | UniCredit | 4.9–4.11, 4.14–4.15, 6.9 |
| `WMT.csv` | WMT | Walmart | 5.2–5.4, 5.7 |
| `META.csv` | META | Meta Platforms | 5.12–5.13 |
| `BGN.MI.csv` | BGN.MI | Banca Generali | 5.15–5.16 |
| `TIT.MI.csv` | TIT.MI | Telecom Italia (TIM) | 6.15 |

## Format

The files use the Yahoo Finance format: one row per trading day, with the columns `Date, Open, High, Low, Close, Adj Close, Volume` and dates written as `yyyy-MM-dd`. The code uses `Date`, `Open`, `High`, `Low` and `Close`, so the column order does not matter. Rows with missing values (`null`) are skipped and rows are sorted by date when the files are read.

Download the full history of each security up to at least 31 January 2023: the indicators are computed on the whole history, so the earlier data is what warms up the moving averages.

## How to download the files

One way is the [yfinance](https://github.com/ranaroussi/yfinance) Python package (`pip install yfinance`). Run this script in this folder:

```python
import pandas as pd
import yfinance as yf

tickers = ["MSFT", "AMZN", "AAPL", "GOOG", "ISP.MI", "UCG.MI", "WMT", "META", "BGN.MI", "TIT.MI"]
for ticker in tickers:
    df = yf.download(ticker, start="1990-01-01", end="2023-02-01",
                     auto_adjust=False, actions=False, progress=False)
    if isinstance(df.columns, pd.MultiIndex):
        df.columns = df.columns.get_level_values(0)
    df.to_csv(f"{ticker}.csv")
```

`auto_adjust=False` keeps the closing prices as Yahoo Finance publishes them (not adjusted for dividends), as in the thesis.

Yahoo Finance adjusts past prices for later stock splits. Walmart's 3-for-1 split of February 2024 therefore makes the Walmart prices downloaded today one third of those used in the thesis: the price charts change scale, while the B-Xtrender, which is based on the RSI, does not change. The same applies, the other way round, to TIM's 1-for-10 reverse split of June 2026: Telecom Italia prices downloaded today are ten times those in the thesis, while the Schaff Trend Cycle and the B-Xtrender do not change.
