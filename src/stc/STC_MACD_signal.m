function STC_MACD_signal(nomeT,day1,day2,ps,pl,c,d_1_2,T)
%STC_MACD_SIGNAL Prezzi, MACD e Schaff Trend Cycle con i segnali di entrambi.
%   STC_MACD_signal(nomeT, day1, day2, ps, pl, c, d_1_2, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps, pl, c, d_1_2  parametri dello STC, descritti nei commenti qui sotto
%     T      nome del titolo, usato nei titoli dei grafici
%   Il MACD del pannello centrale usa i parametri standard 12, 26, 9.
%   Tesi: capitolo 4.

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

[macd_o,signal_o,macdhist_o]=Macd(C,12,26,9);

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
% un segnale nel giorno i richiede anche il giorno i-1: si esclude la prima riga dei dati
righeT=righeT(righeT>1);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

% 1. si procede inizialmente al calcolo dell'MACD
[macd,~,~]=Macd(C,ps,pl,9);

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

% si disegna la figura
figure(Name="Confronto tra STC e MACD");
%

% Rappresentazione Line Chart e dei segnali dell'MACD e STC
subplot(3,1,1);
hold on;
plot(D(righeT),C(righeT),'b');
for i=righeT(2):righeT(end)
    if macdhist_o(i-1)<0 && macdhist_o(i)>0
        xline(D(i),"LineStyle","--","Color",'#266402',"Label","S. di acquisto MACD",LabelVerticalAlignment="bottom");
    elseif macdhist_o(i-1)>0 && macdhist_o(i)<0
        xline(D(i),"--r","Segnale di vendita MACD",LabelVerticalAlignment="top");
    end
    if stc(i-1)<25 && stc(i)>=25
        xline(D(i),"LineStyle","--","Color",'#266402',"Label","S. di acquisto STC",LabelVerticalAlignment="bottom");
    elseif stc(i-1)>75 && stc(i)<75
        xline(D(i),"--r","Segnale di vendita STC",LabelVerticalAlignment="top");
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
subplot (3,1,2)
hold on
plot(D(righeT),macd_o(righeT),"b");
hold on;
plot(D(righeT),signal_o(righeT),"m");
yline(0,"k")
for i=righeT(1):righeT(end)
    if macdhist_o(i)>0
        bar(D(i),macdhist_o(i),'FaceColor',"g");
    elseif macdhist_o(i)<0
        bar(D(i),macdhist_o(i),'FaceColor',"r");
    end
end
for i=righeT(2):righeT(end)
    if macdhist_o(i-1)<0 && macdhist_o(i)>0
        plot (D(i),signal_o(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(i),"LineStyle","--","Color",'#266402',"Label","S. di acquisto MACD",LabelVerticalAlignment="bottom");
    elseif macdhist_o(i-1)>0 && macdhist_o(i)<0
        plot (D(i),signal_o(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(i),"--r","Segnale di vendita MACD",LabelVerticalAlignment="top");
    end
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("MACD del titolo " +T);
legend("MACD Line", "Signal Line",Location="best");
xlabel("Giornate");
ylabel("MACD");
%
subplot(3,1,3)
plot(D(righeT),stc(righeT),"b");
hold on;
yline(25,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(75,"--k","ipercomprato",LabelVerticalAlignment="top");
for i=righeT(1):righeT(end)
    if stc(i-1)<25 && stc(i)>=25
        plot (D(i),stc(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','g');
        xline(D(i),"LineStyle","--","Color",'#266402',"Label","S. di acquisto STC",LabelVerticalAlignment="bottom");
    elseif stc(i-1)>75 && stc(i)<75
        plot (D(i),stc(i),"o",'MarkerEdgeColor','k','MarkerFaceColor','r');
        xline(D(i),"--r","Segnale di vendita STC",LabelVerticalAlignment="top");
    end
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Schaff Trend Cycle del titolo "+T);
legend("Schaff Trend Cycle",Location="best");
xlabel("Giornate");
ylabel("Schaff Trend Cycle");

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

end
