# Dati dei prezzi

**Italiano** | [English](README.en.md) | [Español](README.es.md)

I file dei prezzi non sono inclusi nel repository. `run_thesis.m` si aspetta in questa cartella questi file CSV giornalieri:

| File | Ticker Yahoo Finance | Titolo | Figure della tesi |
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

## Formato

I file sono nel formato di Yahoo Finance: una riga per ogni giorno di borsa, con le colonne `Date, Open, High, Low, Close, Adj Close, Volume` e le date scritte come `yyyy-MM-dd`. Il codice usa `Date`, `Open`, `High`, `Low` e `Close`, quindi l'ordine delle colonne non conta. Le righe con valori mancanti (`null`) vengono scartate e le righe vengono ordinate per data quando i file sono letti.

Scarica tutta la serie storica di ogni titolo almeno fino al 31 gennaio 2023: gli indicatori sono calcolati su tutta la serie, e sono i dati precedenti a mettere a regime le medie mobili.

## Come scaricare i file

Un modo è il pacchetto Python [yfinance](https://github.com/ranaroussi/yfinance) (`pip install yfinance`). Esegui questo script in questa cartella:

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

`auto_adjust=False` lascia i prezzi di chiusura come li pubblica Yahoo Finance (non rettificati per i dividendi), come nella tesi.

Yahoo Finance rettifica i prezzi passati per i frazionamenti azionari successivi. Per il frazionamento 3 a 1 di Walmart del febbraio 2024, i prezzi di Walmart scaricati oggi sono un terzo di quelli usati nella tesi: i grafici dei prezzi cambiano scala, mentre il B-Xtrender, basato sull'RSI, non cambia. Lo stesso vale, al contrario, per il raggruppamento 1 a 10 delle azioni TIM del giugno 2026: i prezzi di Telecom Italia scaricati oggi sono dieci volte quelli della tesi, mentre lo Schaff Trend Cycle e il B-Xtrender non cambiano.
