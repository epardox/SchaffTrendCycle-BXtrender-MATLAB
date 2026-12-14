function BXTRENDER_completo(nomeT,day1,day2,ps,pl,p,T)
%BXTRENDER_COMPLETO Grafico a candele con le due componenti del B-Xtrender in pannelli separati.
%   BXTRENDER_completo(nomeT, day1, day2, ps, pl, p, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della EMA corta (predefinito 5)
%     pl     periodo della EMA lunga (predefinito 20)
%     p      periodo dell'RSI del B-Xtrender (predefinito 15)
%     T      nome del titolo, usato nei titoli dei grafici
%   I giorni con entrambe le componenti positive (negative) sono evidenziati
%   in verde (rosso).
%   Tesi: capitolo 5.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i dati necessari al calcolo del B-Xtrender e delle Candlesticks
D=nomeT.Date;    %dato necessario per il calcolo del B-Xtrender e rappr. delle Candlesticks
C=nomeT.Close;   %dato necessario per il calcolo del B-Xtrender e rappr. delle Candlesticks
L=nomeT.Low;     %dato necessario per la rappresentazione delle Candlesticks
H=nomeT.High;    %dato necessario per la rappresentazione delle Candlesticks
O=nomeT.Open;    %dato necessario per la rappresentazione delle Candlesticks

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

% Si calcola il B-Xtrender di Breve Periodo e di Lungo Periodo
bxtrenderBP=BXtrenderBP(C,ps,pl,p);
bxtrenderLP=BXtrenderLP(C,pl,p);

% si disegna la figura
figure(Name="Grafico Candlestick giornaliero e B-Xtrender");
%
% Grafico delle candele giapponesi e dei segnali bearish e bullish
subplot(3,1,1);
hold on;
for i=righeT(1):righeT(end)
    plot([D(i),D(i)],[L(i),H(i)],"b");
    if C(i)<O(i)
        opt="r";
    else
        opt="g";
    end
    patch([D(i)-0.25,D(i)+0.25,D(i)+0.25,D(i)-0.25],[C(i),C(i),O(i),O(i)],opt);
    if bxtrenderBP(i)>0 && bxtrenderLP(i)>0
        xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
    elseif bxtrenderBP(i)<0 && bxtrenderLP(i)<0
        xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
    end
end

hold off;
grid on;
grid minor;
MyAxisPadded;
title("Grafico Candlestick giornaliero del titolo "+T);
xlabel("Giornate");
ylabel("Prezzi");
%
% Grafico del B-Xtrender (Short-Term + Long-Term Indicator)
% Grafico dello Short-Term Indicator
subplot(3,1,2);
hold on;
for i=righeT(1):righeT(end)
    if bxtrenderBP(i)>0
        opt="g";
    elseif bxtrenderBP(i)<0
        opt="r";
    end
    bar(D(i),bxtrenderBP(i),opt);
end
hold off;
grid on;
grid minor;
MyAxisPadded;
title("B-Xtrender completo del titolo "+T);
ylabel("Short-Term Trend");
%
% Grafico del Long-Term Indicator
subplot(3,1,3);
hold on;
for i=righeT(1):righeT(end)
    if bxtrenderLP(i)>0
        opt="g";
    elseif bxtrenderLP(i)<0
        opt="r";
    end
    bar(D(i),bxtrenderLP(i),opt);
end
hold off;
grid on;
grid minor;
MyAxisPadded;
xlabel("Giornate");
ylabel("Long-Term Trend");

%subfunctions

    function M=EmaG(v,p,alpha)
        n=length(v);
        M=NaN(n,1);
        for k=p:n
            if k==1 || isnan(M(k-1))
                vals=v((k-p+1):k);
                M(k)=mean(vals,"omitnan");
            elseif isnan(v(k))
                M(k)=M(k-1);
            else
                M(k)=(1-alpha)*M(k-1)+alpha*v(k);
            end
        end
    end

    function M=EmaW(v,p)
        alpha=1/p;
        M=EmaG(v,p,alpha);
    end

    function M=Ema(v,p)
        alpha=2/(p+1);
        M=EmaG(v,p,alpha);
    end

    function rsi=Rsi(v,p)
        n=length(v);
        Rialzi=NaN(n,1);
        Ribassi=NaN(n,1);
        for k=2:n
            varass=v(k)-v(k-1);
            Rialzi(k)=max(0,varass);
            Ribassi(k)=max(0,-varass);
        end
        mediarialzi=EmaW(Rialzi,p);
        mediaribassi=EmaW(Ribassi,p);
        rsi=100*mediarialzi./(mediarialzi+mediaribassi);
    end

    function bxtrenderBP=BXtrenderBP(C,ps,pl,p)
        bxtrenderBP=(Rsi((Ema(C,ps)-Ema(C,pl)),p))-50;
    end

    function bxtrenderLP=BXtrenderLP(C,pl,p)
        bxtrenderLP=Rsi(Ema(C,pl),p)-50;
    end

end
