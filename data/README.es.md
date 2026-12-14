# Datos de precios

[Italiano](README.md) | [English](README.en.md) | **Español**

Los archivos de precios no están incluidos en el repositorio. `run_thesis.m` espera en esta carpeta estos archivos CSV diarios:

| Archivo | Ticker de Yahoo Finance | Valor | Figuras de la tesis |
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

Los archivos tienen el formato de Yahoo Finance: una fila por cada día de bolsa, con las columnas `Date, Open, High, Low, Close, Adj Close, Volume` y las fechas escritas como `yyyy-MM-dd`. El código usa `Date`, `Open`, `High`, `Low` y `Close`, así que el orden de las columnas no importa. Las filas con valores ausentes (`null`) se descartan y las filas se ordenan por fecha al leer los archivos.

Descarga toda la serie histórica de cada valor al menos hasta el 31 de enero de 2023: los indicadores se calculan sobre toda la serie, y son los datos anteriores los que estabilizan las medias móviles.

## Cómo descargar los archivos

Una forma es el paquete de Python [yfinance](https://github.com/ranaroussi/yfinance) (`pip install yfinance`). Ejecuta este script en esta carpeta:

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

`auto_adjust=False` deja los precios de cierre tal como los publica Yahoo Finance (sin ajustar por dividendos), como en la tesis.

Yahoo Finance ajusta los precios pasados por los desdoblamientos posteriores. Por el desdoblamiento 3 por 1 de Walmart de febrero de 2024, los precios de Walmart descargados hoy son un tercio de los usados en la tesis: los gráficos de precios cambian de escala, mientras que el B-Xtrender, basado en el RSI, no cambia. Lo mismo ocurre, al revés, con la agrupación 1 por 10 de las acciones de TIM de junio de 2026: los precios de Telecom Italia descargados hoy son diez veces los de la tesis, mientras que el Schaff Trend Cycle y el B-Xtrender no cambian.
