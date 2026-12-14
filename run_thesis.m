%RUN_THESIS Rigenera i grafici della tesi a partire dai file CSV in data/.
%   Ogni grafico viene salvato come immagine PNG in figures/, senza bordi
%   bianchi; il nome di ogni file inizia con il numero della figura
%   corrispondente nella tesi.
%   Requisiti: MATLAB R2021a o successivo, nessun toolbox.
%   Dati: i file CSV elencati in data/README.md.
%   Ogni sezione si può eseguire anche da sola, dopo "Impostazioni e dati".

%% Impostazioni e dati
clear;
close all;

radice = fileparts(mfilename("fullpath"));
if isempty(radice)
    radice = pwd;
end
addpath(genpath(fullfile(radice, "src")));
cartellaDati = fullfile(radice, "data");
cartellaFigure = fullfile(radice, "figures");
if ~isfolder(cartellaFigure)
    mkdir(cartellaFigure);
end
d = @(s) datetime(s, InputFormat="yyyy-MM-dd");
falliti = strings(0);

MSFT = caricaPrezzi(cartellaDati, "MSFT.csv");
AMZN = caricaPrezzi(cartellaDati, "AMZN.csv");
AAPL = caricaPrezzi(cartellaDati, "AAPL.csv");
GOOG = caricaPrezzi(cartellaDati, "GOOG.csv");
ISP  = caricaPrezzi(cartellaDati, "ISP.MI.csv");
UCG  = caricaPrezzi(cartellaDati, "UCG.MI.csv");
WMT  = caricaPrezzi(cartellaDati, "WMT.csv");
META = caricaPrezzi(cartellaDati, "META.csv");
BGN  = caricaPrezzi(cartellaDati, "BGN.MI.csv");
TIT  = caricaPrezzi(cartellaDati, "TIT.MI.csv");

%% Capitoli 1-2: grafici dei prezzi
falliti = salvaGrafico(falliti, cartellaFigure, "fig1_01_line_microsoft", [12 6], ...
    @() trend(MSFT, d("2020-01-01"), d("2023-01-30"), "Microsoft"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_01_line_amazon", [12 6], ...
    @() trend(AMZN, d("2022-01-01"), d("2022-12-31"), "Amazon"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_03_ohlc_apple", [12 6], ...
    @() trend2(AAPL, d("2022-10-01"), d("2023-01-30"), "Apple"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_05_candlestick_google", [12 6], ...
    @() trend3(GOOG, d("2022-07-01"), d("2022-12-31"), "Google"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_06_chart_types_intesa", [14 7], ...
    @() trend_confronto(ISP, d("2022-10-01"), d("2022-11-30"), "Intesa Sanpaolo"));

%% Capitolo 2: MACD e Stochastic MACD
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_14_macd_amazon", [14 8], ...
    @() MACD(AMZN, d("2022-01-01"), d("2022-12-31"), 12, 26, 9, "Amazon"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_15_stmacd_amazon", [14 8], ...
    @() SMACD(AMZN, d("2022-01-01"), d("2022-12-31"), "Amazon"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig2_16_macd_vs_stmacd_amazon", [14 7], ...
    @() confrontoMACDeSTMACD(AMZN, d("2022-01-01"), d("2022-12-31"), "Amazon"));

%% Capitolo 4: Schaff Trend Cycle (23, 50, 10, 3)
falliti = salvaGrafico(falliti, cartellaFigure, "fig4_02_stc_google", [14 6], ...
    @() SchaffTrendCycle(GOOG, d("2022-01-01"), d("2022-12-31"), 23, 50, 10, 3, "EMA", "Google"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig4_05_stc_signals_google", [14 9], ...
    @() SchaffTrendCycle_signal2(GOOG, d("2022-01-01"), d("2022-12-31"), 23, 50, 10, 3, "EMA", "Google"));

% STC e MACD, quattro mesi per grafico
periodi = ["2022-01-01" "2022-04-30"; "2022-05-01" "2022-08-31"; "2022-09-01" "2022-12-31"];
etichette = ["jan_apr" "may_aug" "sep_dec"];
for k = 1:3
    falliti = salvaGrafico(falliti, cartellaFigure, sprintf("fig4_%02d_stc_macd_google_%s", 5 + k, etichette(k)), [14 10], ...
        @() STC_MACD_signal(GOOG, d(periodi(k, 1)), d(periodi(k, 2)), 23, 50, 10, 3, "Google"));
end
for k = 1:3
    falliti = salvaGrafico(falliti, cartellaFigure, sprintf("fig4_%02d_stc_macd_unicredit_%s", 8 + k, etichette(k)), [14 10], ...
        @() STC_MACD_signal(UCG, d(periodi(k, 1)), d(periodi(k, 2)), 23, 50, 10, 3, "UniCredit"));
end

% STC e Stocastico veloce, sei mesi per grafico
periodi = ["2022-01-01" "2022-06-30"; "2022-07-01" "2022-12-31"];
etichette = ["h1" "h2"];
for k = 1:2
    falliti = salvaGrafico(falliti, cartellaFigure, sprintf("fig4_%02d_stc_stochastic_google_%s", 11 + k, etichette(k)), [14 10], ...
        @() STC_Stocastico_signal(GOOG, d(periodi(k, 1)), d(periodi(k, 2)), 23, 50, 10, 3, "Google"));
end
for k = 1:2
    falliti = salvaGrafico(falliti, cartellaFigure, sprintf("fig4_%02d_stc_stochastic_unicredit_%s", 13 + k, etichette(k)), [14 10], ...
        @() STC_Stocastico_signal(UCG, d(periodi(k, 1)), d(periodi(k, 2)), 23, 50, 10, 3, "UniCredit"));
end

%% Capitolo 5: B-Xtrender (5, 20, 15)
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_02_bxt_walmart_2016", [14 10], ...
    @() BXTRENDER_completo(WMT, d("2016-05-01"), d("2016-12-31"), 5, 20, 15, "Walmart"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_03_bxt_short_term_walmart_2016", [14 8], ...
    @() BXTRENDER_breveperiodo(WMT, d("2016-05-01"), d("2016-12-31"), 5, 20, 15, "Walmart"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_04_bxt_long_term_walmart_2016", [14 8], ...
    @() BXTRENDER_lungoperiodo(WMT, d("2016-05-01"), d("2016-12-31"), 20, 15, "Walmart"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_06_bxt_tradingview_amazon", [14 8], ...
    @() BXTRENDER_completo_variante(AMZN, d("2022-01-01"), d("2022-12-31"), 5, 20, 15, "Amazon"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_07_bxt_walmart_2022", [14 10], ...
    @() BXTRENDER_completo(WMT, d("2022-01-01"), d("2022-12-31"), 5, 20, 15, "Walmart"));

% B-Xtrender e RSI
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_08_bxt_rsi_google_2020_2021", [14 12], ...
    @() BXT_RSI_signal2(GOOG, d("2020-10-01"), d("2021-12-31"), 5, 20, 15, "Google"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_09_bxt_rsi_signals_google_2020_2021", [14 10], ...
    @() BXT_RSI_signal2v(GOOG, d("2020-10-01"), d("2021-12-31"), 5, 20, 15, "Google"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_10_bxt_rsi_google_2022", [14 12], ...
    @() BXT_RSI_signal2(GOOG, d("2022-01-01"), d("2022-12-31"), 5, 20, 15, "Google"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_11_bxt_rsi_signals_google_2022", [14 10], ...
    @() BXT_RSI_signal2v(GOOG, d("2022-01-01"), d("2022-12-31"), 5, 20, 15, "Google"));
% solo il pannello del B-Xtrender della figura 5.11, per il README
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_11_bxt_panel_google_2022", [14 4.5], ...
    @() soloUltimoPannello(@() BXT_RSI_signal2v(GOOG, d("2022-01-01"), d("2022-12-31"), 5, 20, 15, "Google")));

% B-Xtrender e Stocastico lento
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_12_bxt_stochastic_meta_2021", [14 12], ...
    @() BXT_Stocastico_signal2(META, d("2021-01-01"), d("2021-12-31"), 5, 20, 15, "Meta"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_13_bxt_stochastic_signals_meta_2021", [14 10], ...
    @() BXT_Stocastico_signal2v(META, d("2021-01-01"), d("2021-12-31"), 5, 20, 15, "Meta"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_15_bxt_stochastic_banca_generali", [14 12], ...
    @() BXT_Stocastico_signal2(BGN, d("2022-01-01"), d("2023-01-31"), 5, 20, 15, "Banca Generali"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig5_16_bxt_stochastic_signals_banca_generali", [14 10], ...
    @() BXT_Stocastico_signal2v(BGN, d("2022-01-01"), d("2023-01-31"), 5, 20, 15, "Banca Generali"));

%% Capitolo 6: Schaff Trend Cycle e B-Xtrender sullo stesso grafico
falliti = salvaGrafico(falliti, cartellaFigure, "fig6_09_stc_bxt_unicredit", [14 12], ...
    @() STC_BXT_signal(UCG, d("2022-01-01"), d("2022-12-31"), 23, 50, 10, 3, "UniCredit"));
falliti = salvaGrafico(falliti, cartellaFigure, "fig6_15_stc_bxt_telecom", [14 12], ...
    @() STC_BXT_signal(TIT, d("2022-01-01"), d("2022-12-31"), 23, 50, 10, 3, "Telecom Italia"));

%% Riepilogo
immagini = dir(fullfile(cartellaFigure, "*.png"));
fileVuoti = string({immagini([immagini.bytes] == 0).name});
if isempty(falliti) && isempty(fileVuoti)
    fprintf("Tutti i %d grafici salvati in %s\n", numel(immagini), cartellaFigure);
end
if ~isempty(falliti)
    fprintf(2, "Grafici non riusciti (%d): %s\n", numel(falliti), strjoin(falliti, ", "));
end
if ~isempty(fileVuoti)
    fprintf(2, "File vuoti (%d): %s\n", numel(fileVuoti), strjoin(fileVuoti, ", "));
end

%% Funzioni locali

function T = caricaPrezzi(cartellaDati, nomeFile)
%CARICAPREZZI Legge un CSV di prezzi giornalieri nel formato di Yahoo Finance.
%   Le righe con valori mancanti ("null") vengono scartate e le righe sono
%   ordinate per data.
    percorso = fullfile(cartellaDati, nomeFile);
    if ~isfile(percorso)
        error("Manca il file dei dati %s (vedi data/README.md).", percorso);
    end
    T = readtable(percorso, ImportErrorRule="omitrow", VariableNamingRule="preserve");
    colonne = ["Date", "Open", "High", "Low", "Close"];
    mancanti = colonne(~ismember(colonne, string(T.Properties.VariableNames)));
    if ~isempty(mancanti)
        error("%s: mancano le colonne %s.", nomeFile, strjoin(mancanti, ", "));
    end
    T = sortrows(T, "Date");
end

function falliti = salvaGrafico(falliti, cartellaFigure, nomeFile, dimensioniPollici, disegnaGrafico)
%SALVAGRAFICO Disegna un grafico, lo salva come PNG in cartellaFigure e lo chiude.
%   Il PNG viene scritto prima in una cartella temporanea, gli si tolgono i
%   bordi bianchi e lo si copia in cartellaFigure solo quando è completo; se
%   la stampa lascia un file vuoto, il grafico viene salvato da una cattura
%   dello schermo. Un grafico che non riesce viene segnalato e aggiunto
%   all'elenco dei falliti, e lo script passa al successivo.
    try
        disegnaGrafico();
        f = gcf;
        f.PaperUnits = "inches";
        f.PaperPosition = [0 0 dimensioniPollici];
        drawnow;
        cartellaTemp = fullfile(tempdir, "grafici_stc_bxt");
        if ~isfolder(cartellaTemp)
            mkdir(cartellaTemp);
        end
        fileTemp = fullfile(cartellaTemp, nomeFile + ".png");
        if isfile(fileTemp)
            delete(fileTemp);
        end
        print(f, fileTemp, "-dpng", "-r110");
        modo = "";
        if ~attendiFile(fileTemp, 10)
            frame = getframe(f);
            imwrite(frame.cdata, fileTemp);
            modo = " (cattura dello schermo)";
        end
        ritagliaBordi(fileTemp);
        copyfile(fileTemp, fullfile(cartellaFigure, nomeFile + ".png"));
        close(f);
        fprintf("salvato  %s.png%s\n", nomeFile, modo);
    catch err
        close all;
        falliti(end + 1) = nomeFile;
        fprintf(2, "ERRORE   %s: %s\n", nomeFile, err.message);
    end
end

function soloUltimoPannello(disegnaGrafico)
%SOLOULTIMOPANNELLO Disegna un grafico a più pannelli e tiene solo quello in basso, a tutta figura.
    disegnaGrafico();
    f = gcf;
    assi = findobj(f, "Type", "axes");
    posizioni = vertcat(assi.Position);
    [~, inBasso] = min(posizioni(:, 2));
    delete(findobj(f, "Type", "legend"));
    delete(assi(setdiff(1:numel(assi), inBasso)));
    assi(inBasso).OuterPosition = [0 0 1 1];
end

function ritagliaBordi(percorso)
%RITAGLIABORDI Toglie i bordi bianchi intorno a un grafico salvato, lasciandone 10 pixel.
    img = imread(percorso);
    contenuto = any(img < 250, 3);
    righe = find(any(contenuto, 2));
    colonneImg = find(any(contenuto, 1));
    if isempty(righe)
        return
    end
    margine = 10;
    r = max(righe(1) - margine, 1):min(righe(end) + margine, size(img, 1));
    c = max(colonneImg(1) - margine, 1):min(colonneImg(end) + margine, size(img, 2));
    imwrite(img(r, c, :), percorso);
end

function ok = attendiFile(percorso, secondi)
%ATTENDIFILE Vero se entro il tempo indicato il file esiste e non è vuoto.
    ok = false;
    t = tic;
    while toc(t) < secondi
        info = dir(percorso);
        if ~isempty(info) && info.bytes > 0
            ok = true;
            return
        end
        pause(0.2);
    end
end
