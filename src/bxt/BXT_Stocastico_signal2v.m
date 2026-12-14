function BXT_Stocastico_signal2v(nomeT,day1,day2,ps,pl,p,T)
%BXT_STOCASTICO_SIGNAL2V Prezzi, Stocastico lento e B-Xtrender (componenti sullo stesso grafico) con i segnali di apertura e chiusura.
%   BXT_Stocastico_signal2v(nomeT, day1, day2, ps, pl, p, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della EMA corta (predefinito 5)
%     pl     periodo della EMA lunga (predefinito 20)
%     p      periodo dell'RSI del B-Xtrender (predefinito 15)
%     T      nome del titolo, usato nei titoli dei grafici
%   Stocastico 14/3/3; segnali sotto 20 e sopra 80.
%   Sui prezzi i cerchi sono i segnali dello Stocastico; le bande verdi (rosse) segnano i giorni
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
L=nomeT.Low;
H=nomeT.High;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
% un segnale nel giorno i richiede anche il giorno i-1: si esclude la prima riga dei dati
righeT=righeT(righeT>1);
if isempty(righeT)
    error("nomeT non ha dati per il periodo [d1,d2]");
end

% si settano per default i dati dello Stocastico e si procede al suo calcolo
pf=14;
pd=3;
[Kline,Dline]=Stocastic(C,H,L,pf,3,pd);

% si calcola il B-Xtrender di BrevePeriodo e di LungoPeriodo
bxtrenderBP=BXtrenderBP(C,ps,pl,p);
bxtrenderLP=BXtrenderLP(C,pl,p);

% colore di default delle barre (indicatore nullo o non ancora definito)
opt="r";

% si disegna la figura che illustra il confronto
figure(Name="Confronto tra BXT e Stocastico");
%
% Rappresentazione Line Chart e dei segnali
subplot(3,1,1);
hold on;
plot(D(righeT),C(righeT),'b');
for i=righeT(1):righeT(end)
    if bxtrenderBP(i)>0 && bxtrenderLP(i)>0
        xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
    elseif bxtrenderBP(i)<0 && bxtrenderLP(i)<0
        xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
    end
end
for i=righeT(1):righeT(end)
    if (Dline(i-1)>Kline(i-1) && Dline(i)<Kline(i)) && (Kline(i)<20 && Dline(i)<20)
        xline(D(i),"--k","S. di acquisto Stocastico",LabelVerticalAlignment="bottom");
        plot (D(i),C(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
    elseif (Dline(i-1)<Kline(i-1) && Dline(i)>Kline(i)) && (Kline(i)>80 && Dline(i)>80)
        xline(D(i),"--r","S. di vendita Stocastico",LabelVerticalAlignment="top");
        plot (D(i),C(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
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
% Rappresentazione dello Stocastico e dei segnali
subplot (3,1,2)
hold on
%
plot(D(righeT),Kline(righeT),"b");
plot(D(righeT),Dline(righeT),"m");
for i=righeT(1):righeT(end)
    if (Dline(i-1)>Kline(i-1) && Dline(i)<Kline(i)) && (Kline(i)<20 && Dline(i)<20)
        plot (D(i),Dline(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(i),"LineStyle","--","Color",[0.4660 0.6740 0.1880],"Label","S. di acquisto Stocastico",LabelVerticalAlignment="bottom");
    elseif (Dline(i-1)<Kline(i-1) && Dline(i)>Kline(i)) && (Kline(i)>80 && Dline(i)>80)
        plot (D(i),Dline(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(i),"--r","S. di vendita Stocastico",LabelVerticalAlignment="top");
    end
end
yline(20,"--k","ipervenduto",LabelVerticalAlignment="bottom",LabelHorizontalAlignment="right");
yline(80,"--k","ipercomprato",LabelVerticalAlignment="top",LabelHorizontalAlignment="right");
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Oscillatore Stocastico del titolo "+T);
legend("Kline","Dline",Location="best");
xlabel("Giornate");
ylabel("Stocastico");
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

    function M=Sma(v,p)
        n=length(v);
        M=NaN(n,1);
        for k=p:n
            vals=v((k-p+1):k);
            M(k)=mean(vals,"omitnan");
        end
    end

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

    function [HP,LP]=Lhl(H,L,p)
        n=length(H);
        HP=NaN(n,1);
        LP=NaN(n,1);
        for k=p:n
            HP(k)=max(H((k-p+1):k));
            LP(k)=min(L((k-p+1):k));
        end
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

    function [Kline,Dline]=Stocastic(C,H,L,pf,ps,pd)
        [HP,LP]=Lhl(H,L,pf);
        Kfast=100*(C-LP)./(HP-LP);
        Kline=Sma(Kfast,ps);
        Dline=Sma(Kline,pd);
    end

end
