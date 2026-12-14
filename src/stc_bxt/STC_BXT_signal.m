function STC_BXT_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)
%STC_BXT_SIGNAL Prezzi con i segnali di Schaff Trend Cycle e B-Xtrender, e i due indicatori.
%   STC_BXT_signal(nomeT, day1, day2, ps, pl, c, d_1_2, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps, pl, c, d_1_2  parametri dello STC, descritti nei commenti qui sotto
%     T      nome del titolo, usato nei titoli dei grafici
%   B-Xtrender con i parametri predefiniti 5, 20, 15.
%   Sui prezzi i cerchi sono i segnali dello STC.
%   Sui prezzi i triangoli sono le aperture (in su o a destra) e le
%   chiusure (in giù o a sinistra) delle posizioni del B-Xtrender.
%   Tesi: capitolo 6.

% 23,50,10,3
% ps sta per periodo corto della EMA ed è predefinito essere 23
% pl sta per periodo lungo della EMA ed è predefinito essere 50
% c sta per la lunghezza del ciclo ed p predefinito essere 10
% d_1_2 è il fattore di smussamento dello stocastico e che viene usato due volte

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i dati necessari al calcolo dell'STC
D=nomeT.Date;
C=nomeT.Close;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
% un segnale nel giorno i richiede anche il giorno i-1: si esclude la prima riga dei dati
righeT=righeT(righeT>1);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

%Calcolo il B-Xtrender di BrevePeriodo e di LungoPeriodo
bxtrenderBP=BXtrenderBP(C,5,20,15);
bxtrenderLP=BXtrenderLP(C,20,15);

% 1. si procede inizialmente al calcolo dell'MACD
pg=9;
[macd,~,~]=Macd(C,ps,pl,pg);

% 2. si procede al calcolo del massimo valore e del minimo valore dell'MACD
[Hmacd,Lmacd]=MaxMinMob(macd,macd,c);

% 3. si procede al calcolo del primo stocastico sui valori determ. al punto 2
firstk=100*(macd-Lmacd)./(Hmacd-Lmacd);

% 4. si procede al calcolo della EMA a d_1_2 periodi dello stocastico determinato al punto 3
PF=Ema(firstk,d_1_2);

% 5. si procede al calcolo del massimo e minimo valore del valore determinato al punto 4 e si calcola il secondo stocastico
secondperck=SecondPercD(PF,c);

% 6. si ri-utilizza il fattore di smussamento d_1_2 sul valore determinato al punto 5
stc=Ema(secondperck,d_1_2);

% colore di default delle barre (indicatore nullo o non ancora definito)
opt="r";

% si disegna la figura
figure(Name="Confronto tra STC e BXT");
%

% Rappresentazione Line Chart e dei segnali dell'STC e del BXT
subplot(4,1,1);
hold on
plot(D(righeT),C(righeT),'b');
for i=righeT(2):righeT(end)
    if stc(i-1)<25 && stc(i)>=25
        plot (D(i),C(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g','MarkerSize',6);
    elseif stc(i-1)>75 && stc(i)<75
        plot (D(i),C(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',6);
    end
    if bxtrenderBP(i)>0
        opt="g";
        if bxtrenderLP(i)>0
            xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
        end
    elseif bxtrenderBP(i)<0
        opt="r";
        if bxtrenderLP(i)<0
            xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.2);
        end
    end
    if (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)>0)
        plot (D(i),C(i),"^",'MarkerEdgeColor','k','MarkerFaceColor','g','MarkerSize',5); % S. Acquisto (inizio Long)
    elseif (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)<0)
        plot (D(i),C(i),">",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',5); % S. Vendita (inizio Short)
    elseif (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)>0)
        plot (D(i),C(i),"v",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',5); % S. Vendita (fine Long)
    elseif (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)<0)
        plot (D(i),C(i),"<",'MarkerEdgeColor','k','MarkerFaceColor','g','MarkerSize',5); % S. Acquisto (fine Short)
    end
end

hold off
grid on;
grid minor;
MyAxisPadded;
title("Grafico delle chiusure giornaliere del titolo "+T+" e dei segnali operativi");
legend("Prezzi di chiusura",Location="best");
xlabel("Giornate");
ylabel("Prezzi di chiusura");
%
subplot(4,1,2);
plot(D(righeT),stc(righeT),"b");
hold on;
yline(25,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(75,"--k","ipercomprato",LabelVerticalAlignment="top");
%
for i=righeT(1):righeT(end)
    if stc(i-1)<25 && stc(i)>=25
        plot (D(i),stc(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(i),"LineStyle","--","Color",[0.4660 0.6740 0.1880],"Label","S. di acquisto STC",LabelVerticalAlignment="top");
    elseif stc(i-1)>75 && stc(i)<75
        plot (D(i),stc(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(i),"--r","S. di vendita STC",LabelVerticalAlignment="top");
    end
end
%
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Schaff Trend Cycle del titolo "+T+" con relativi segnali operativi");
legend("Schaff Trend Cycle",Location="best");
xlabel("Giornate");
ylabel("Schaff Trend Cycle");
%
subplot(4,1,3);
hold on;
for i=righeT(1):righeT(end)
    if bxtrenderBP(i)>0
        opt="g";
        if bxtrenderLP(i)>0
            xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
        end
    elseif bxtrenderBP(i)<0
        opt="r";
        if bxtrenderLP(i)<0
            xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
        end
    end
    bar(D(i),bxtrenderBP(i),opt);
end
for i=righeT(1):righeT(end)
    if (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)>0)
        xline(D(i),"Color",[0.4660 0.6740 0.1880]);
        plot (D(i),0,"^",'MarkerEdgeColor','k','MarkerFaceColor',"#97f006",'MarkerSize',7); %S. Acquisto (inizio Long)
    elseif (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)<0)
        xline(D(i),"r")
        plot (D(i),0,">",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',7); % S. Vendita (inizio Short)
    elseif (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)>0)
        xline(D(i),"Color",[0.4660 0.6740 0.1880])
        plot (D(i),0,"v",'MarkerEdgeColor','k','MarkerFaceColor','r','MarkerSize',7); % S. Vendita (fine Long)
    elseif (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)<0)
        xline(D(i),"r")
        plot (D(i),0,"<",'MarkerEdgeColor','k','MarkerFaceColor',"#97f006",'MarkerSize',7); % S. Acquisto (fine Short)
    end
end
hold off;
grid on;
grid minor;
MyAxisPadded;
title("B-Xtrender del titolo "+T+" con relativi segnali operativi");
ylabel("Short-Term Trend");
%
% Grafico del Long-Term Indicator
subplot(4,1,4);
hold on;
for i=righeT(1):righeT(end)
    if bxtrenderLP(i)>0
        opt="g";
        if bxtrenderBP(i)>0
            xline(D(i),"g","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
        end
    elseif bxtrenderLP(i)<0
        opt="r";
        if bxtrenderBP(i)<0
            xline(D(i),"r","LineStyle",":","LineWidth",2.5,"Alpha",0.3);
        end
    end
    bar(D(i),bxtrenderLP(i),opt);
    if (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)>0)
        xline(D(i),"Color",[0.4660 0.6740 0.1880]);
    elseif (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)<0)
        xline(D(i),"r")
    elseif (bxtrenderBP(i-1)>0 && bxtrenderBP(i)<0 && bxtrenderLP(i)>0) || (bxtrenderLP(i-1)>0 && bxtrenderLP(i)<0 && bxtrenderBP(i)>0)
        xline(D(i),"Color",[0.4660 0.6740 0.1880])
    elseif (bxtrenderLP(i-1)<0 && bxtrenderLP(i)>0 && bxtrenderBP(i)<0) || (bxtrenderBP(i-1)<0 && bxtrenderBP(i)>0 && bxtrenderLP(i)<0)
        xline(D(i),"r")
    end
end
hold off;
grid on;
grid minor;
MyAxisPadded;
xlabel("Giornate");
ylabel("Long-Term Trend");

% subfunctions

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

    function M=Ema(v,p)
        alpha=2/(p+1);
        M=EmaG(v,p,alpha);
    end

    function [HP,LP]=MaxMinMob(H,L,p)
        n=length(H);
        HP=NaN(n,1);
        LP=NaN(n,1);
        for h=p:n
            HP(h)=max(H((h-p+1):h));
            LP(h)=min(L((h-p+1):h));
        end
    end

    function secondperck=SecondPercD(PF,c)
        [HPF,LPF]=MaxMinMob(PF,PF,c);
        n=length(PF);
        secondperck=zeros(n,1);
        for h=2:n
            if (HPF(h)-LPF(h))>0
                secondperck(h)=100*(PF(h)-LPF(h))./(HPF(h)-LPF(h));
            else
                secondperck(h)=secondperck(h-1);
            end
        end
    end

    function [macd,signal,macdhist]=Macd(v,ps,pl,pg)
        macd=Ema(v,ps)-Ema(v,pl);
        signal=Ema(macd,pg);
        macdhist=macd-signal;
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

    function M=EmaW(v,p)
        alpha=1/p;
        M=EmaG(v,p,alpha);
    end

end
