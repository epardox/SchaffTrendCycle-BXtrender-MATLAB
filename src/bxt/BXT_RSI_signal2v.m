function BXT_RSI_signal2v(nomeT,day1,day2,ps,pl,p,T)
%BXT_RSI_SIGNAL2V Prezzi, RSI e B-Xtrender (componenti sullo stesso grafico) con i segnali di apertura e chiusura.
%   BXT_RSI_signal2v(nomeT, day1, day2, ps, pl, p, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della EMA corta (predefinito 5)
%     pl     periodo della EMA lunga (predefinito 20)
%     p      periodo dell'RSI del B-Xtrender (predefinito 15)
%     T      nome del titolo, usato nei titoli dei grafici
%   RSI a 14 giorni; segnali all'uscita dalle zone 30 e 70.
%   Sui prezzi i cerchi sono i segnali dell'RSI; le bande verdi (rosse) segnano i giorni
%   con entrambe le componenti del B-Xtrender positive (negative). Nel pannello del
%   B-Xtrender i triangoli sono le aperture e le chiusure delle posizioni.
%   Tesi: capitolo 5.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i dati necessari al calcolo del BXT
D=nomeT.Date;
C=nomeT.Close;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
% un segnale nel giorno i richiede anche il giorno i-1: si esclude la prima riga dei dati
righeT=righeT(righeT>1);
if isempty(righeT)
    error("nomeT non ha dati per il periodo [d1,d2]");
end

% si procede al calcolo dell'RSI
rsi=Rsi(C,14);

% si calcola il B-Xtrender di BrevePeriodo e di LungoPeriodo
bxtrenderBP=BXtrenderBP(C,ps,pl,p);
bxtrenderLP=BXtrenderLP(C,pl,p);

% colore di default delle barre (indicatore nullo o non ancora definito)
opt="r";

% si disegna la figura
figure(Name="Confronto tra BXT e RSI");
%
% Rappresentazione Line Chart e dei segnali
subplot(3,1,1);
hold on;
plot(D(righeT),C(righeT),'b');
for i=righeT(1):righeT(end)
    if bxtrenderBP(i)>0 && bxtrenderLP(i)>0
        xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
    elseif bxtrenderBP(i)<0 && bxtrenderLP(i)<0
        xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
    end
end
for h=righeT(2):righeT(end)
    if rsi(h-1)<30 && rsi(h)>=30
        plot (D(h),C(h),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(h),"--k","Segnale di acquisto RSI",LabelVerticalAlignment="bottom");
    elseif rsi(h-1)>70 && rsi(h)<70
        plot (D(h),C(h),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(h),"--r","Segnale di vendita RSI",LabelVerticalAlignment="top");
    end
end
hold off;
grid on;
grid minor;
MyAxisPadded;
title("Grafico delle chiusure giornaliere del titolo "+T);
legend("Prezzi di Chiusura",Location="best");
xlabel("Giornate");
ylabel("Prezzi di chiusura");
%
% Rappresentazione dell'RSI e dei segnali
subplot (3,1,2)
hold on
%
plot(D(righeT),rsi(righeT),"b");
for i=righeT(2):righeT(end)
    if rsi(i-1)<30 && rsi(i)>=30
        plot (D(i),rsi(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(i),"LineStyle","--","Color",[0.4660 0.6740 0.1880],"Label","S. di acquisto RSI",LabelVerticalAlignment="bottom");
    elseif rsi(i-1)>70 && rsi(i)<70
        plot (D(i),rsi(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(i),"--r","Segnale di vendita RSI",LabelVerticalAlignment="top");
    end
end
yline(30,"--k","ipervenduto",LabelVerticalAlignment="bottom",LabelHorizontalAlignment="right");
yline(70,"--k","ipercomprato",LabelVerticalAlignment="top",LabelHorizontalAlignment="right");
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Oscillatore RSI sul titolo "+T);
legend("RSI",Location="best");
xlabel("Giornate");
ylabel("Relative Strength Index");
%
%Rappresentazione del BXT e dei segnali
subplot(3,1,3)
hold on;
for i=righeT(1):righeT(end)
    if bxtrenderLP(i)>0
        opt=[0 1 0];
    elseif bxtrenderLP(i)<0
        opt=[1 0 0];
    end
    bar(D(i),bxtrenderLP(i),0.5,'FaceColor',opt,'FaceAlpha',.8);
    if bxtrenderBP(i)>0
        opt=[0.4660 0.6740 0.1880];
    elseif bxtrenderBP(i)<0
        opt=[1 0 0];
    end
    bar(D(i),bxtrenderBP(i),1,'FaceColor',opt,'FaceAlpha',.6);
    if bxtrenderBP(i)>0 && bxtrenderLP(i)>0
        xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
    elseif bxtrenderBP(i)<0 && bxtrenderLP(i)<0
        xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
    end

    if (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)>0)
        plot (D(i),0,"^",'MarkerEdgeColor','k','MarkerFaceColor','g','MarkerSize',8);
    elseif (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)<0) || (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)<0)
        plot (D(i),0,">",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',8);
    elseif (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)>0)
        plot (D(i),0,"v",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',8);
    elseif (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)<0)
        plot (D(i),0,"<",'MarkerEdgeColor','k','MarkerFaceColor','g','MarkerSize',8);
    end
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("B-Xtrender del titolo "+T);
xlabel("Giornate");
ylabel("Short Term Trend + Long Term Trend");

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

    function bxtrenderBP=BXtrenderBP(C,ps,pl,p)
        bxtrenderBP=(Rsi((Ema(C,ps)-Ema(C,pl)),p))-50;
    end

    function bxtrenderLP=BXtrenderLP(C,pl,p)
        bxtrenderLP=Rsi(Ema(C,pl),p)-50;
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

end
