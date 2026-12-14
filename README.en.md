# Schaff Trend Cycle and B-Xtrender in MATLAB

[Italiano](README.md) | **English** | [Español](README.es.md)

MATLAB code from my master's thesis *Analisi tecnica con Schaff Trend Cycle e B-Xtrender* ("Technical analysis with the Schaff Trend Cycle and the B-Xtrender"), MSc in Banking, Corporate Finance and Financial Markets, University of Pisa, Department of Economics and Management, academic year 2021/2022. Supervisor: Prof. Riccardo Cambini. [Thesis record](https://etd.adm.unipi.it/t/etd-02102023-070528/) in the University of Pisa thesis archive.

The code implements two recent technical indicators, the **Schaff Trend Cycle** and the **B-Xtrender**, together with the classic indicators they are built on or compared with, and draws them on real stock prices. Everything is written from scratch in base MATLAB: no toolboxes and no ready-made indicator functions.

![Schaff Trend Cycle with buy and sell signals on Google, 2022](figures/fig4_05_stc_signals_google.png)

*Schaff Trend Cycle with buy and sell signals, Google 2022.*

![B-Xtrender with entry and exit signals on Google, 2022](figures/fig5_11_bxt_panel_google_2022.png)

*B-Xtrender with entry and exit signals, Google 2022.*

Every function computes the indicators on the whole price history and plots only the requested period, so the moving averages are already warmed up on the first plotted day. Signals are computed on daily closing prices: they are meant for daily trading at the close, not within the trading session. The use of closing prices is a choice made for academic purposes.

## Thesis objectives

- Study two recent technical indicators in depth, the **Schaff Trend Cycle** and the **B-Xtrender**.
- Compare them with older, well-established indicators: **MACD**, **Stochastic** and **RSI**.
- Show on the charts the trading signals they give, on the same stocks and over the same periods.

## What is implemented

| Area | Contents |
|---|---|
| Moving averages | Simple (SMA), weighted (WMA), exponential (EMA), Wilder, Hull (HMA), double (DEMA) and triple (TEMA) exponential |
| Classic indicators | MACD, RSI, Stochastic oscillator (fast and slow), Stochastic MACD |
| Schaff Trend Cycle | Indicator with a selectable moving average, buy and sell signals, comparison with MACD and Stochastic |
| B-Xtrender | Short-term and long-term components, bullish and bearish zones, entry and exit signals, comparison with RSI and Stochastic |
| Price charts | Line, open-high-low-close bars and Japanese candlesticks |

## The indicators

**Schaff Trend Cycle** (Doug Schaff). A MACD passed twice through a stochastic calculation, so that it moves between 0 and 100 and reacts faster than the MACD. Default parameters 23, 50, 10, 3:

1. MACD = EMA<sub>23</sub>(close) − EMA<sub>50</sub>(close) (the moving average can be switched to SMA, WMA, HMA, DEMA or TEMA)
2. %K<sub>1</sub> = 100 · (MACD − lowest MACD) / (highest MACD − lowest MACD), over a cycle of 10 days
3. %D<sub>1</sub> = EMA<sub>3</sub>(%K<sub>1</sub>)
4. %K<sub>2</sub> = the same stochastic calculation applied to %D<sub>1</sub>
5. STC = EMA<sub>3</sub>(%K<sub>2</sub>)

Buy signal when the STC crosses 25 upwards, sell signal when it crosses 75 downwards.

**B-Xtrender** (B. Jhunjhunwala, IFTA Journal, 2019). Two histograms centred on zero, with default parameters 5, 20, 15:

- Short-term indicator = RSI<sub>15</sub>(EMA<sub>5</sub>(close) − EMA<sub>20</sub>(close)) − 50
- Long-term indicator = RSI<sub>15</sub>(EMA<sub>20</sub>(close)) − 50

When both components are positive the trend is bullish, when both are negative it is bearish. A long position opens when both turn positive and closes as soon as one of them turns negative; short positions work the other way round. The RSI uses Wilder's smoothing.

**Stochastic MACD** (Vitali Apirine, 2019). The two moving averages of the MACD are first normalised by the highest high and the lowest low of the last 45 days:

- STMACD = 100 · [(EMA<sub>12</sub> − LL<sub>45</sub>) − (EMA<sub>26</sub> − LL<sub>45</sub>)] / (HH<sub>45</sub> − LL<sub>45</sub>), with a 9-day signal line and overbought and oversold levels at +10 and −10.

## The functions

The 13 main functions of the thesis, split into indicators and comparisons:

| Indicator | Functions |
|---|---|
| Schaff Trend Cycle | [`SchaffTrendCycle(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle.m)<br>[`SchaffTrendCycle_signal2(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle_signal2.m) |
| B-Xtrender | [`BXTRENDER_breveperiodo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_breveperiodo.m)<br>[`BXTRENDER_lungoperiodo(nomeT,day1,day2,pl,p,T)`](src/bxt/BXTRENDER_lungoperiodo.m)<br>[`BXTRENDER_completo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo.m)<br>[`BXTRENDER_completo_variante(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo_variante.m) |

| Comparison | Functions |
|---|---|
| Schaff Trend Cycle vs MACD | [`STC_MACD_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_MACD_signal.m) |
| Schaff Trend Cycle vs Stochastic | [`STC_Stocastico_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_Stocastico_signal.m) |
| B-Xtrender vs RSI | [`BXT_RSI_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2.m)<br>[`BXT_RSI_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2v.m) |
| B-Xtrender vs Stochastic | [`BXT_Stocastico_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2.m)<br>[`BXT_Stocastico_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2v.m) |
| Schaff Trend Cycle vs B-Xtrender | [`STC_BXT_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc_bxt/STC_BXT_signal.m) |

Parameters: `nomeT` price table, `day1` and `day2` start and end of the period, `ps` and `pl` periods of the short and long moving averages, `c` cycle length, `d_1_2` smoothing period, `p` RSI period of the B-Xtrender, `MAtype` moving average type, `T` stock name.

For the introductory chapters there are also the price charts ([`trend`](src/charts/trend.m), [`trend2`](src/charts/trend2.m), [`trend3`](src/charts/trend3.m), [`trend_confronto`](src/charts/trend_confronto.m)), the MACD and the Stochastic MACD ([`MACD`](src/macd/MACD.m), [`SMACD`](src/macd/SMACD.m), [`confrontoMACDeSTMACD`](src/macd/confrontoMACDeSTMACD.m)) and the axis helper [`MyAxisPadded`](src/utils/MyAxisPadded.m). The `run_thesis.m` script takes the place of the thesis Live Script: it calls every function on the same stocks and periods and saves the charts.

## Examples

MACD and Stochastic MACD on the same chart, Amazon 2022:

![MACD and Stochastic MACD, Amazon 2022](figures/fig2_16_macd_vs_stmacd_amazon.png)

Schaff Trend Cycle compared with the MACD, Google, January to April 2022:

![Schaff Trend Cycle and MACD, Google](figures/fig4_06_stc_macd_google_jan_apr.png)

B-Xtrender on Walmart in 2022: green and red bands mark the days when the two components agree:

![B-Xtrender, Walmart 2022](figures/fig5_07_bxt_walmart_2022.png)

B-Xtrender and RSI with their signals, Google 2022:

![B-Xtrender and RSI, Google 2022](figures/fig5_11_bxt_rsi_signals_google_2022.png)

Schaff Trend Cycle and B-Xtrender on the same chart, with the signals of both on the price chart, UniCredit 2022:

![Schaff Trend Cycle and B-Xtrender, UniCredit 2022](figures/fig6_09_stc_bxt_unicredit.png)

## More charts

Click a chart to open it at full size.

<table>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig1_01_line_microsoft.png"><img src="figures/fig1_01_line_microsoft.png" alt="Closing prices, Microsoft, 2020 to 2023"></a><br><sub>Closing prices, Microsoft, 2020 to 2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_03_ohlc_apple.png"><img src="figures/fig2_03_ohlc_apple.png" alt="Open-high-low-close bars, Apple, October 2022 to January 2023"></a><br><sub>Open-high-low-close bars, Apple, October 2022 to January 2023</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_05_candlestick_google.png"><img src="figures/fig2_05_candlestick_google.png" alt="Japanese candlesticks, Google, July to December 2022"></a><br><sub>Japanese candlesticks, Google, July to December 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_06_chart_types_intesa.png"><img src="figures/fig2_06_chart_types_intesa.png" alt="Line, coloured bar and candlestick charts of the same prices, Intesa Sanpaolo, October to November 2022"></a><br><sub>Line, coloured bar and candlestick charts of the same prices, Intesa Sanpaolo, October to November 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_14_macd_amazon.png"><img src="figures/fig2_14_macd_amazon.png" alt="MACD (12, 26, 9), Amazon 2022"></a><br><sub>MACD (12, 26, 9), Amazon 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_15_stmacd_amazon.png"><img src="figures/fig2_15_stmacd_amazon.png" alt="Stochastic MACD with signal line and histogram, Amazon 2022"></a><br><sub>Stochastic MACD with signal line and histogram, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig4_09_stc_macd_unicredit_jan_apr.png"><img src="figures/fig4_09_stc_macd_unicredit_jan_apr.png" alt="Schaff Trend Cycle and MACD with their signals, UniCredit, January to April 2022"></a><br><sub>Schaff Trend Cycle and MACD with their signals, UniCredit, January to April 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig4_12_stc_stochastic_google_h1.png"><img src="figures/fig4_12_stc_stochastic_google_h1.png" alt="Schaff Trend Cycle and fast Stochastic with their signals, Google, first half of 2022"></a><br><sub>Schaff Trend Cycle and fast Stochastic with their signals, Google, first half of 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_02_bxt_walmart_2016.png"><img src="figures/fig5_02_bxt_walmart_2016.png" alt="B-Xtrender on Walmart, May to December 2016, the example of the original article"></a><br><sub>B-Xtrender on Walmart, May to December 2016, the example of the original article</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_06_bxt_tradingview_amazon.png"><img src="figures/fig5_06_bxt_tradingview_amazon.png" alt="B-Xtrender in the TradingView style, Amazon 2022"></a><br><sub>B-Xtrender in the TradingView style, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png"><img src="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png" alt="B-Xtrender and RSI with their signals, Google, October 2020 to December 2021"></a><br><sub>B-Xtrender and RSI with their signals, Google, October 2020 to December 2021</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_13_bxt_stochastic_signals_meta_2021.png"><img src="figures/fig5_13_bxt_stochastic_signals_meta_2021.png" alt="B-Xtrender and slow Stochastic with their signals, Meta 2021"></a><br><sub>B-Xtrender and slow Stochastic with their signals, Meta 2021</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_16_bxt_stochastic_signals_banca_generali.png"><img src="figures/fig5_16_bxt_stochastic_signals_banca_generali.png" alt="B-Xtrender and slow Stochastic with their signals, Banca Generali, January 2022 to January 2023"></a><br><sub>B-Xtrender and slow Stochastic with their signals, Banca Generali, January 2022 to January 2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig6_15_stc_bxt_telecom.png"><img src="figures/fig6_15_stc_bxt_telecom.png" alt="Schaff Trend Cycle and B-Xtrender on the same chart, Telecom Italia 2022"></a><br><sub>Schaff Trend Cycle and B-Xtrender on the same chart, Telecom Italia 2022</sub></td>
  </tr>
</table>

All the charts are in [figures](figures). Chart titles and labels are in Italian, the language of the thesis.

## Repository structure

```
run_thesis.m          regenerates into figures/ the thesis charts published here
src/
  charts/             line, OHLC and candlestick price charts
  macd/               MACD and Stochastic MACD
  stc/                Schaff Trend Cycle and its comparisons with MACD and Stochastic
  bxt/                B-Xtrender and its comparisons with RSI and Stochastic
  stc_bxt/            Schaff Trend Cycle and B-Xtrender on the same chart
  utils/              axis helper
data/                 price files (not included, see data/README.en.md)
figures/              charts produced by run_thesis.m
```

Apart from the axis helper, each file in `src` draws one chart. Its header explains the parameters, and the calculations are in local functions at the end of the file, so every file can be read on its own.

## How to run

Requirements: MATLAB R2021a or later. No toolboxes are needed, and [MATLAB Online](https://matlab.mathworks.com) works too.

1. Put the daily price files in `data/` as described in [data/README.en.md](data/README.en.md).
2. Run `run_thesis.m`. The charts are saved in `figures/`.

A single function can also be called directly, for example:

```matlab
addpath(genpath("src"));
GOOG = readtable("data/GOOG.csv", ImportErrorRule="omitrow", VariableNamingRule="preserve");
SchaffTrendCycle_signal2(GOOG, datetime(2022,1,1), datetime(2022,12,31), 23, 50, 10, 3, "EMA", "Google");
BXT_RSI_signal2v(GOOG, datetime(2022,1,1), datetime(2022,12,31), 5, 20, 15, "Google");
```

## Notes

- Function names, code comments and function headers are in Italian, the language of the thesis.
- This is academic work on technical indicators, not investment advice.

## License

[MIT](LICENSE) © 2023 Emanuele Pardossi
