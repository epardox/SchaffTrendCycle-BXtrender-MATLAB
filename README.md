# Schaff Trend Cycle e B-Xtrender in MATLAB

**Italiano** | [English](README.en.md) | [Español](README.es.md)

Codice MATLAB della mia tesi di laurea magistrale *Analisi tecnica con Schaff Trend Cycle e B-Xtrender*, Corso di Laurea Magistrale in Banca, Finanza Aziendale e Mercati Finanziari, Università di Pisa, Dipartimento di Economia e Management, anno accademico 2021/2022. Relatore: Prof. Riccardo Cambini. [Scheda della tesi](https://etd.adm.unipi.it/t/etd-02102023-070528/) nell'archivio tesi dell'Università di Pisa.

Il codice implementa due indicatori tecnici recenti, lo **Schaff Trend Cycle** e il **B-Xtrender**, insieme agli indicatori classici su cui si basano o con cui vengono confrontati, e li disegna sui prezzi reali di azioni quotate. Tutto è scritto da zero in MATLAB di base: nessun toolbox e nessuna funzione già pronta per gli indicatori.

![Schaff Trend Cycle con segnali di acquisto e vendita su Google, 2022](figures/fig4_05_stc_signals_google.png)

*Schaff Trend Cycle con i segnali di acquisto e di vendita, Google 2022.*

![B-Xtrender con i segnali di apertura e chiusura delle posizioni su Google, 2022](figures/fig5_11_bxt_panel_google_2022.png)

*B-Xtrender con i segnali di apertura e chiusura delle posizioni, Google 2022.*

Ogni funzione calcola gli indicatori su tutta la serie storica dei prezzi e disegna solo il periodo richiesto, così le medie mobili sono già a regime dal primo giorno del grafico. I segnali si calcolano sui prezzi di chiusura giornalieri: valgono per il trading giornaliero alla chiusura, non durante la seduta. L'uso dei prezzi di chiusura è una scelta fatta a scopo accademico.

## Obiettivi della tesi

- Approfondire due indicatori tecnici recenti, lo **Schaff Trend Cycle** e il **B-Xtrender**.
- Confrontarli con indicatori più datati e già validati: **MACD**, **Stocastico** e **RSI**.
- Mostrare sui grafici i segnali operativi che forniscono, sugli stessi titoli e negli stessi periodi.

## Cosa è implementato

| Ambito | Contenuto |
|---|---|
| Medie mobili | Semplice (SMA), ponderata (WMA), esponenziale (EMA), di Wilder, di Hull (HMA), esponenziale doppia (DEMA) e tripla (TEMA) |
| Indicatori classici | MACD, RSI, oscillatore Stocastico (veloce e lento), Stochastic MACD |
| Schaff Trend Cycle | Indicatore con media mobile a scelta, segnali di acquisto e vendita, confronto con MACD e Stocastico |
| B-Xtrender | Componenti di breve e di lungo periodo, fasi rialziste e ribassiste, segnali di apertura e chiusura delle posizioni, confronto con RSI e Stocastico |
| Grafici dei prezzi | Lineare, a barre open-high-low-close e a candele giapponesi |

## Gli indicatori

**Schaff Trend Cycle** (Doug Schaff). Un MACD a cui viene applicato due volte il calcolo dello stocastico, così da oscillare tra 0 e 100 e reagire più rapidamente del MACD. Parametri predefiniti 23, 50, 10, 3:

1. MACD = EMA<sub>23</sub>(chiusura) − EMA<sub>50</sub>(chiusura) (la media mobile si può sostituire con SMA, WMA, HMA, DEMA o TEMA)
2. %K<sub>1</sub> = 100 · (MACD − MACD minimo) / (MACD massimo − MACD minimo), su un ciclo di 10 giorni
3. %D<sub>1</sub> = EMA<sub>3</sub>(%K<sub>1</sub>)
4. %K<sub>2</sub> = lo stesso calcolo stocastico applicato a %D<sub>1</sub>
5. STC = EMA<sub>3</sub>(%K<sub>2</sub>)

Segnale di acquisto quando lo STC supera 25 verso l'alto, segnale di vendita quando scende sotto 75.

**B-Xtrender** (B. Jhunjhunwala, IFTA Journal, 2019). Due istogrammi centrati sullo zero, con parametri predefiniti 5, 20, 15:

- Indicatore di breve periodo = RSI<sub>15</sub>(EMA<sub>5</sub>(chiusura) − EMA<sub>20</sub>(chiusura)) − 50
- Indicatore di lungo periodo = RSI<sub>15</sub>(EMA<sub>20</sub>(chiusura)) − 50

Quando entrambe le componenti sono positive la tendenza è rialzista, quando sono entrambe negative è ribassista. Una posizione lunga si apre quando diventano entrambe positive e si chiude appena una delle due diventa negativa; per le posizioni corte vale il contrario. L'RSI usa la media di Wilder.

**Stochastic MACD** (Vitali Apirine, 2019). Le due medie mobili del MACD vengono prima normalizzate con il massimo dei massimi e il minimo dei minimi degli ultimi 45 giorni:

- STMACD = 100 · [(EMA<sub>12</sub> − LL<sub>45</sub>) − (EMA<sub>26</sub> − LL<sub>45</sub>)] / (HH<sub>45</sub> − LL<sub>45</sub>), con linea di segnale a 9 giorni e livelli di ipercomprato e ipervenduto a +10 e −10.

## Le funzioni

Le 13 funzioni principali della tesi, divise tra indicatori e confronti:

| Indicatore | Funzioni |
|---|---|
| Schaff Trend Cycle | [`SchaffTrendCycle(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle.m)<br>[`SchaffTrendCycle_signal2(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)`](src/stc/SchaffTrendCycle_signal2.m) |
| B-Xtrender | [`BXTRENDER_breveperiodo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_breveperiodo.m)<br>[`BXTRENDER_lungoperiodo(nomeT,day1,day2,pl,p,T)`](src/bxt/BXTRENDER_lungoperiodo.m)<br>[`BXTRENDER_completo(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo.m)<br>[`BXTRENDER_completo_variante(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXTRENDER_completo_variante.m) |

| Confronto | Funzioni |
|---|---|
| Schaff Trend Cycle vs MACD | [`STC_MACD_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_MACD_signal.m) |
| Schaff Trend Cycle vs Stocastico | [`STC_Stocastico_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc/STC_Stocastico_signal.m) |
| B-Xtrender vs RSI | [`BXT_RSI_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2.m)<br>[`BXT_RSI_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_RSI_signal2v.m) |
| B-Xtrender vs Stocastico | [`BXT_Stocastico_signal2(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2.m)<br>[`BXT_Stocastico_signal2v(nomeT,day1,day2,ps,pl,p,T)`](src/bxt/BXT_Stocastico_signal2v.m) |
| Schaff Trend Cycle vs B-Xtrender | [`STC_BXT_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)`](src/stc_bxt/STC_BXT_signal.m) |

Parametri: `nomeT` tabella dei prezzi, `day1` e `day2` inizio e fine del periodo, `ps` e `pl` periodi delle medie mobili corta e lunga, `c` lunghezza del ciclo, `d_1_2` periodo di smussamento, `p` periodo dell'RSI del B-Xtrender, `MAtype` tipo di media mobile, `T` nome del titolo.

Per i capitoli introduttivi ci sono anche i grafici dei prezzi ([`trend`](src/charts/trend.m), [`trend2`](src/charts/trend2.m), [`trend3`](src/charts/trend3.m), [`trend_confronto`](src/charts/trend_confronto.m)), il MACD e lo Stochastic MACD ([`MACD`](src/macd/MACD.m), [`SMACD`](src/macd/SMACD.m), [`confrontoMACDeSTMACD`](src/macd/confrontoMACDeSTMACD.m)) e la funzione di supporto per gli assi [`MyAxisPadded`](src/utils/MyAxisPadded.m). Lo script `run_thesis.m` prende il posto del Live Script della tesi: richiama tutte le funzioni sugli stessi titoli e periodi e salva i grafici.

## Esempi

MACD e Stochastic MACD sullo stesso grafico, Amazon 2022:

![MACD e Stochastic MACD, Amazon 2022](figures/fig2_16_macd_vs_stmacd_amazon.png)

Schaff Trend Cycle a confronto con il MACD, Google, da gennaio ad aprile 2022:

![Schaff Trend Cycle e MACD, Google](figures/fig4_06_stc_macd_google_jan_apr.png)

B-Xtrender su Walmart nel 2022: le bande verdi e rosse indicano i giorni in cui le due componenti sono concordi:

![B-Xtrender, Walmart 2022](figures/fig5_07_bxt_walmart_2022.png)

B-Xtrender e RSI con i rispettivi segnali, Google 2022:

![B-Xtrender e RSI, Google 2022](figures/fig5_11_bxt_rsi_signals_google_2022.png)

Schaff Trend Cycle e B-Xtrender sullo stesso grafico, con i segnali di entrambi sui prezzi, UniCredit 2022:

![Schaff Trend Cycle e B-Xtrender, UniCredit 2022](figures/fig6_09_stc_bxt_unicredit.png)

## Altri grafici

Clicca su un grafico per aprirlo a grandezza piena.

<table>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig1_01_line_microsoft.png"><img src="figures/fig1_01_line_microsoft.png" alt="Prezzi di chiusura, Microsoft, 2020-2023"></a><br><sub>Prezzi di chiusura, Microsoft, 2020-2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_03_ohlc_apple.png"><img src="figures/fig2_03_ohlc_apple.png" alt="Barre open-high-low-close, Apple, ottobre 2022-gennaio 2023"></a><br><sub>Barre open-high-low-close, Apple, ottobre 2022-gennaio 2023</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_05_candlestick_google.png"><img src="figures/fig2_05_candlestick_google.png" alt="Candele giapponesi, Google, luglio-dicembre 2022"></a><br><sub>Candele giapponesi, Google, luglio-dicembre 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_06_chart_types_intesa.png"><img src="figures/fig2_06_chart_types_intesa.png" alt="Grafico lineare, a barre colorate e a candele sugli stessi prezzi, Intesa Sanpaolo, ottobre-novembre 2022"></a><br><sub>Grafico lineare, a barre colorate e a candele sugli stessi prezzi, Intesa Sanpaolo, ottobre-novembre 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig2_14_macd_amazon.png"><img src="figures/fig2_14_macd_amazon.png" alt="MACD (12, 26, 9), Amazon 2022"></a><br><sub>MACD (12, 26, 9), Amazon 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig2_15_stmacd_amazon.png"><img src="figures/fig2_15_stmacd_amazon.png" alt="Stochastic MACD con linea di segnale e istogramma, Amazon 2022"></a><br><sub>Stochastic MACD con linea di segnale e istogramma, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig4_09_stc_macd_unicredit_jan_apr.png"><img src="figures/fig4_09_stc_macd_unicredit_jan_apr.png" alt="Schaff Trend Cycle e MACD con i rispettivi segnali, UniCredit, gennaio-aprile 2022"></a><br><sub>Schaff Trend Cycle e MACD con i rispettivi segnali, UniCredit, gennaio-aprile 2022</sub></td>
    <td width="50%" valign="top"><a href="figures/fig4_12_stc_stochastic_google_h1.png"><img src="figures/fig4_12_stc_stochastic_google_h1.png" alt="Schaff Trend Cycle e Stocastico veloce con i rispettivi segnali, Google, primo semestre 2022"></a><br><sub>Schaff Trend Cycle e Stocastico veloce con i rispettivi segnali, Google, primo semestre 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_02_bxt_walmart_2016.png"><img src="figures/fig5_02_bxt_walmart_2016.png" alt="B-Xtrender su Walmart, maggio-dicembre 2016, l'esempio dell'articolo originale"></a><br><sub>B-Xtrender su Walmart, maggio-dicembre 2016, l'esempio dell'articolo originale</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_06_bxt_tradingview_amazon.png"><img src="figures/fig5_06_bxt_tradingview_amazon.png" alt="B-Xtrender nello stile di TradingView, Amazon 2022"></a><br><sub>B-Xtrender nello stile di TradingView, Amazon 2022</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png"><img src="figures/fig5_09_bxt_rsi_signals_google_2020_2021.png" alt="B-Xtrender e RSI con i rispettivi segnali, Google, ottobre 2020-dicembre 2021"></a><br><sub>B-Xtrender e RSI con i rispettivi segnali, Google, ottobre 2020-dicembre 2021</sub></td>
    <td width="50%" valign="top"><a href="figures/fig5_13_bxt_stochastic_signals_meta_2021.png"><img src="figures/fig5_13_bxt_stochastic_signals_meta_2021.png" alt="B-Xtrender e Stocastico lento con i rispettivi segnali, Meta 2021"></a><br><sub>B-Xtrender e Stocastico lento con i rispettivi segnali, Meta 2021</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="figures/fig5_16_bxt_stochastic_signals_banca_generali.png"><img src="figures/fig5_16_bxt_stochastic_signals_banca_generali.png" alt="B-Xtrender e Stocastico lento con i rispettivi segnali, Banca Generali, gennaio 2022-gennaio 2023"></a><br><sub>B-Xtrender e Stocastico lento con i rispettivi segnali, Banca Generali, gennaio 2022-gennaio 2023</sub></td>
    <td width="50%" valign="top"><a href="figures/fig6_15_stc_bxt_telecom.png"><img src="figures/fig6_15_stc_bxt_telecom.png" alt="Schaff Trend Cycle e B-Xtrender sullo stesso grafico, Telecom Italia 2022"></a><br><sub>Schaff Trend Cycle e B-Xtrender sullo stesso grafico, Telecom Italia 2022</sub></td>
  </tr>
</table>

Tutti i grafici sono nella cartella [figures](figures).

## Struttura del repository

```
run_thesis.m          rigenera nella cartella figures/ i grafici della tesi pubblicati qui
src/
  charts/             grafici dei prezzi: lineare, OHLC e a candele
  macd/               MACD e Stochastic MACD
  stc/                Schaff Trend Cycle e confronti con MACD e Stocastico
  bxt/                B-Xtrender e confronti con RSI e Stocastico
  stc_bxt/            Schaff Trend Cycle e B-Xtrender sullo stesso grafico
  utils/              funzione di supporto per gli assi
data/                 file dei prezzi (non inclusi, vedi data/README.md)
figures/              grafici prodotti da run_thesis.m
```

A parte la funzione per gli assi, ogni file in `src` disegna un grafico. L'intestazione spiega i parametri e i calcoli sono nelle funzioni locali in fondo al file, così ogni file si può leggere da solo.

## Come eseguirlo

Requisiti: MATLAB R2021a o successivo. Non servono toolbox e funziona anche [MATLAB Online](https://matlab.mathworks.com).

1. Metti i file dei prezzi giornalieri nella cartella `data/`, come descritto in [data/README.md](data/README.md).
2. Lancia `run_thesis.m`. I grafici vengono salvati nella cartella `figures/`.

Si può anche chiamare una singola funzione, per esempio:

```matlab
addpath(genpath("src"));
GOOG = readtable("data/GOOG.csv", ImportErrorRule="omitrow", VariableNamingRule="preserve");
SchaffTrendCycle_signal2(GOOG, datetime(2022,1,1), datetime(2022,12,31), 23, 50, 10, 3, "EMA", "Google");
BXT_RSI_signal2v(GOOG, datetime(2022,1,1), datetime(2022,12,31), 5, 20, 15, "Google");
```

## Note

- Il codice, i commenti e le intestazioni delle funzioni sono in italiano, come la tesi.
- È un lavoro accademico sugli indicatori tecnici, non una consulenza finanziaria.

## Licenza

[MIT](LICENSE) © 2023 Emanuele Pardossi
