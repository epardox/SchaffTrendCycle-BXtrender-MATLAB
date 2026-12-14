# Schaff Trend Cycle y B-Xtrender en MATLAB

[Italiano](README.md) | [English](README.en.md) | **Español**

Código MATLAB de mi tesis de máster *Analisi tecnica con Schaff Trend Cycle e B-Xtrender* («Análisis técnico con el Schaff Trend Cycle y el B-Xtrender»), máster (Laurea Magistrale) en Banca, Finanzas Corporativas y Mercados Financieros, Universidad de Pisa, Departamento de Economía y Gestión, curso académico 2021/2022. Director: Prof. Riccardo Cambini. [Ficha de la tesis](https://etd.adm.unipi.it/t/etd-02102023-070528/) en el archivo de tesis de la Universidad de Pisa.

El código implementa dos indicadores técnicos recientes, el **Schaff Trend Cycle** y el **B-Xtrender**, junto con los indicadores clásicos en los que se basan o con los que se comparan, y los representa sobre precios reales de acciones cotizadas. Todo está escrito desde cero en MATLAB básico: sin toolboxes y sin funciones ya hechas para los indicadores.

![Schaff Trend Cycle con señales de compra y de venta en Google, 2022](figures/fig4_05_stc_signals_google.png)

*Schaff Trend Cycle con las señales de compra y de venta, Google 2022.*

![B-Xtrender con señales de apertura y de cierre de posiciones en Google, 2022](figures/fig5_11_bxt_panel_google_2022.png)

*B-Xtrender con las señales de apertura y de cierre de posiciones, Google 2022.*

Cada función calcula los indicadores sobre toda la serie histórica de precios y representa solo el período solicitado, de modo que las medias móviles ya están estabilizadas desde el primer día del gráfico. Las señales se calculan sobre los precios de cierre diarios: sirven para operar a diario al cierre, no durante la sesión. El uso de los precios de cierre es una elección hecha con fines académicos.

## Objetivos de la tesis

- Profundizar en dos indicadores técnicos recientes, el **Schaff Trend Cycle** y el **B-Xtrender**.
- Compararlos con indicadores más antiguos y ya validados: **MACD**, **estocástico** y **RSI**.
- Mostrar en los gráficos las señales operativas que generan, sobre los mismos valores y en los mismos períodos.

## Qué está implementado

| Ámbito | Contenido |
|---|---|
| Medias móviles | Simple (SMA), ponderada (WMA), exponencial (EMA), de Wilder, de Hull (HMA), exponencial doble (DEMA) y triple (TEMA) |
| Indicadores clásicos | MACD, RSI, oscilador estocástico (rápido y lento), Stochastic MACD |
| Schaff Trend Cycle | Indicador con media móvil a elegir, señales de compra y de venta, comparación con el MACD y el estocástico |
| B-Xtrender | Componentes de corto y de largo plazo, fases alcistas y bajistas, señales de apertura y de cierre de posiciones, comparación con el RSI y el estocástico |
| Gráficos de precios | Lineal, de barras open-high-low-close y de velas japonesas |

## Los indicadores

**Schaff Trend Cycle** (Doug Schaff). Un MACD al que se aplica dos veces el cálculo del estocástico, para que oscile entre 0 y 100 y reaccione más rápido que el MACD. Parámetros por defecto 23, 50, 10, 3:

1. MACD = EMA<sub>23</sub>(cierre) − EMA<sub>50</sub>(cierre) (la media móvil se puede sustituir por SMA, WMA, HMA, DEMA o TEMA)
2. %K<sub>1</sub> = 100 · (MACD − MACD mínimo) / (MACD máximo − MACD mínimo), en un ciclo de 10 días
3. %D<sub>1</sub> = EMA<sub>3</sub>(%K<sub>1</sub>)
4. %K<sub>2</sub> = el mismo cálculo estocástico aplicado a %D<sub>1</sub>
5. STC = EMA<sub>3</sub>(%K<sub>2</sub>)

Señal de compra cuando el STC supera 25 hacia arriba, señal de venta cuando baja de 75.

**B-Xtrender** (B. Jhunjhunwala, IFTA Journal, 2019). Dos histogramas centrados en cero, con parámetros por defecto 5, 20, 15:

- Indicador de corto plazo = RSI<sub>15</sub>(EMA<sub>5</sub>(cierre) − EMA<sub>20</sub>(cierre)) − 50
- Indicador de largo plazo = RSI<sub>15</sub>(EMA<sub>20</sub>(cierre)) − 50

Cuando ambos componentes son positivos la tendencia es alcista; cuando ambos son negativos, bajista. Una posición larga se abre cuando ambos pasan a positivos y se cierra en cuanto uno de los dos pasa a negativo; para las posiciones cortas es al revés. El RSI usa la media de Wilder.

**Stochastic MACD** (Vitali Apirine, 2019). Las dos medias móviles del MACD se normalizan primero con el máximo de los máximos y el mínimo de los mínimos de los últimos 45 días:

- STMACD = 100 · [(EMA<sub>12</sub> − LL<sub>45</sub>) − (EMA<sub>26</sub> − LL<sub>45</sub>)] / (HH<sub>45</sub> − LL<sub>45</sub>), con línea de señal de 9 días y niveles de sobrecompra y sobreventa en +10 y −10.

## Las funciones

Las 13 funciones principales de la tesis, divididas entre indicadores y comparaciones:

| Indicador | Funciones |
|---|---|
| Schaff Trend Cycle | [`SchaffTrendCycle(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle.m)<br>[`SchaffTrendCycle_signal2(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle_signal2.m) |
| B-Xtrender | [`BXTRENDER_breveperiodo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_breveperiodo.m)<br>[`BXTRENDER_lungoperiodo(nomeT,day1,day2,pl,p,T)`](src/bxt/BXTRENDER_lungoperiodo.m)<br>[`BXTRENDER_completo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo.m)<br>[`BXTRENDER_completo_variante(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo_variante.m) |

| Comparación | Funciones |
|---|---|
| Schaff Trend Cycle vs MACD | [`STC_MACD_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_MACD_signal.m) |
| Schaff Trend Cycle vs estocástico | [`STC_Stocastico_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_Stocastico_signal.m) |
| B-Xtrender vs RSI | [`BXT_RSI_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2.m)<br>[`BXT_RSI_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2v.m) |
| B-Xtrender vs estocástico | [`BXT_Stocastico_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2.m)<br>[`BXT_Stocastico_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2v.m) |
| Schaff Trend Cycle vs B-Xtrender | [`STC_BXT_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc_bxt/STC_BXT_signal.m) |

Parámetros: `nomeT` tabla de precios, `day1` y `day2` inicio y fin del período, `ps` y `pl` períodos de las medias móviles corta y larga, `c` longitud del ciclo, `d_1_2` período de suavizado, `p` período del RSI del B-Xtrender, `MAtype` tipo de media móvil, `T` nombre del valor.

Para los capítulos introductorios están también los gráficos de precios ([`trend`](src/charts/trend.m), [`trend2`](src/charts/trend2.m), [`trend3`](src/charts/trend3.m), [`trend_confronto`](src/charts/trend_confronto.m)), el MACD y el Stochastic MACD ([`MACD`](src/macd/MACD.m), [`SMACD`](src/macd/SMACD.m), [`confrontoMACDeSTMACD`](src/macd/confrontoMACDeSTMACD.m)) y la función de apoyo para los ejes [`MyAxisPadded`](src/utils/MyAxisPadded.m). El script `run_thesis.m` sustituye al Live Script de la tesis: llama a todas las funciones sobre los mismos valores y períodos y guarda los gráficos.

## Ejemplos

MACD y Stochastic MACD en el mismo gráfico, Amazon 2022:

![MACD y Stochastic MACD, Amazon 2022](figures/fig2_16_macd_vs_stmacd_amazon.png)

Schaff Trend Cycle comparado con el MACD, Google, de enero a abril de 2022:

![Schaff Trend Cycle y MACD, Google](figures/fig4_06_stc_macd_google_jan_apr.png)

B-Xtrender en Walmart en 2022: las bandas verdes y rojas indican los días en que los dos componentes coinciden:

![B-Xtrender, Walmart 2022](figures/fig5_07_bxt_walmart_2022.png)

B-Xtrender y RSI con sus señales, Google 2022:

![B-Xtrender y RSI, Google 2022](figures/fig5_11_bxt_rsi_signals_google_2022.png)

Schaff Trend Cycle y B-Xtrender en el mismo gráfico, con las señales de ambos en el gráfico de precios, UniCredit 2022:

![Schaff Trend Cycle y B-Xtrender, UniCredit 2022](figures/fig6_09_stc_bxt_unicredit.png)

## Más gráficos

Haz clic en un gráfico para abrirlo a tamaño completo.

<table>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig1_01_line_microsoft.png"><img src="figures/fig1_01_line_microsoft.png" alt="Precios de cierre, Microsoft, 2020-2023"></a><br><sub>Precios de cierre, Microsoft, 2020-2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_03_ohlc_apple.png"><img src="figures/fig2_03_ohlc_apple.png" alt="Barras open-high-low-close, Apple, octubre de 2022-enero de 2023"></a><br><sub>Barras open-high-low-close, Apple, octubre de 2022-enero de 2023</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_05_candlestick_google.png"><img src="figures/fig2_05_candlestick_google.png" alt="Velas japonesas, Google, julio-diciembre de 2022"></a><br><sub>Velas japonesas, Google, julio-diciembre de 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_06_chart_types_intesa.png"><img src="figures/fig2_06_chart_types_intesa.png" alt="Gráfico lineal, de barras de colores y de velas sobre los mismos precios, Intesa Sanpaolo, octubre-noviembre de 2022"></a><br><sub>Gráfico lineal, de barras de colores y de velas sobre los mismos precios, Intesa Sanpaolo, octubre-noviembre de 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_14_macd_amazon.png"><img src="figures/fig2_14_macd_amazon.png" alt="MACD (12, 26, 9), Amazon 2022"></a><br><sub>MACD (12, 26, 9), Amazon 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_15_stmacd_amazon.png"><img src="figures/fig2_15_stmacd_amazon.png" alt="Stochastic MACD con línea de señal e histograma, Amazon 2022"></a><br><sub>Stochastic MACD con línea de señal e histograma, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig4_09_stc_macd_unicredit_jan_apr.png"><img src="figures/fig4_09_stc_macd_unicredit_jan_apr.png" alt="Schaff Trend Cycle y MACD con sus señales, UniCredit, enero-abril de 2022"></a><br><sub>Schaff Trend Cycle y MACD con sus señales, UniCredit, enero-abril de 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig4_12_stc_stochastic_google_h1.png"><img src="figures/fig4_12_stc_stochastic_google_h1.png" alt="Schaff Trend Cycle y estocástico rápido con sus señales, Google, primer semestre de 2022"></a><br><sub>Schaff Trend Cycle y estocástico rápido con sus señales, Google, primer semestre de 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_02_bxt_walmart_2016.png"><img src="figures/fig5_02_bxt_walmart_2016.png" alt="B-Xtrender en Walmart, mayo-diciembre de 2016, el ejemplo del artículo original"></a><br><sub>B-Xtrender en Walmart, mayo-diciembre de 2016, el ejemplo del artículo original</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_06_bxt_tradingview_amazon.png"><img src="figures/fig5_06_bxt_tradingview_amazon.png" alt="B-Xtrender al estilo de TradingView, Amazon 2022"></a><br><sub>B-Xtrender al estilo de TradingView, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png"><img src="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png" alt="B-Xtrender y RSI con sus señales, Google, octubre de 2020-diciembre de 2021"></a><br><sub>B-Xtrender y RSI con sus señales, Google, octubre de 2020-diciembre de 2021</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_13_bxt_stochastic_signals_meta_2021.png"><img src="figures/fig5_13_bxt_stochastic_signals_meta_2021.png" alt="B-Xtrender y estocástico lento con sus señales, Meta 2021"></a><br><sub>B-Xtrender y estocástico lento con sus señales, Meta 2021</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_16_bxt_stochastic_signals_banca_generali.png"><img src="figures/fig5_16_bxt_stochastic_signals_banca_generali.png" alt="B-Xtrender y estocástico lento con sus señales, Banca Generali, enero de 2022-enero de 2023"></a><br><sub>B-Xtrender y estocástico lento con sus señales, Banca Generali, enero de 2022-enero de 2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig6_15_stc_bxt_telecom.png"><img src="figures/fig6_15_stc_bxt_telecom.png" alt="Schaff Trend Cycle y B-Xtrender en el mismo gráfico, Telecom Italia 2022"></a><br><sub>Schaff Trend Cycle y B-Xtrender en el mismo gráfico, Telecom Italia 2022</sub></td>
  </tr>
</table>

Todos los gráficos están en la carpeta [figures](figures). Los títulos y las etiquetas de los gráficos están en italiano, el idioma de la tesis.

## Estructura del repositorio

```
run_thesis.m          regenera en la carpeta figures/ los gráficos de la tesis publicados aquí
src/
  charts/             gráficos de precios: lineal, OHLC y de velas
  macd/               MACD y Stochastic MACD
  stc/                Schaff Trend Cycle y comparaciones con el MACD y el estocástico
  bxt/                B-Xtrender y comparaciones con el RSI y el estocástico
  stc_bxt/            Schaff Trend Cycle y B-Xtrender en el mismo gráfico
  utils/              función de apoyo para los ejes
data/                 archivos de precios (no incluidos, ver data/README.es.md)
figures/              gráficos producidos por run_thesis.m
```

Aparte de la función para los ejes, cada archivo de `src` dibuja un gráfico. El encabezado explica los parámetros y los cálculos están en las funciones locales al final del archivo, así que cada archivo se puede leer por sí solo.

## Cómo ejecutarlo

Requisitos: MATLAB R2021a o posterior. No hacen falta toolboxes y también funciona [MATLAB Online](https://matlab.mathworks.com).

1. Coloca los archivos de precios diarios en la carpeta `data/`, como se describe en [data/README.es.md](data/README.es.md).
2. Ejecuta `run_thesis.m`. Los gráficos se guardan en la carpeta `figures/`.

También se puede llamar a una sola función, por ejemplo:

```matlab
addpath(genpath("src"));
GOOG = readtable("data/GOOG.csv", ImportErrorRule="omitrow", VariableNamingRule="preserve");
SchaffTrendCycle_signal2(GOOG, datetime(2022,1,1), datetime(2022,12,31), 23, 50, 10, 3, "EMA", "Google");
BXT_RSI_signal2v(GOOG, datetime(2022,1,1), datetime(2022,12,31), 5, 20, 15, "Google");
```

## Notas

- Los nombres de las funciones, los comentarios del código y los encabezados están en italiano, como la tesis.
- Es un trabajo académico sobre indicadores técnicos, no un asesoramiento financiero.

## Licencia

[MIT](LICENSE) © 2023 Emanuele Pardossi
