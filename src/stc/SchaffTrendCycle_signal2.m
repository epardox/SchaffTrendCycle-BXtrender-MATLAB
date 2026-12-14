function SchaffTrendCycle_signal2(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)
%SCHAFFTRENDCYCLE_SIGNAL2 Grafico a candele e Schaff Trend Cycle con segnali di acquisto e di vendita.
%   SchaffTrendCycle_signal2(nomeT, day1, day2, ps, pl, c, d_1_2, MAtype, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps, pl, c, d_1_2  parametri dello STC, descritti nei commenti qui sotto
%     MAtype media mobile usata per il MACD: "SMA", "WMA", "EMA", "HMA",
%            "DEMA" o "TEMA" (lo STC originale di Schaff usa "EMA")
%     T      nome del titolo, usato nei titoli dei grafici
%   Acquisto: lo STC supera 25 verso l'alto. Vendita: lo STC scende sotto 75.
%   Tesi: capitolo 4.

% 23,50,10,3
           % ps sta per periodo corto della EMA ed è il parametro che di default è: 23
           % pl sta per periodo lungo della EMA ed è il parametro che di default è: 50
           %  c sta per la lunghezza del ciclo  ed è il parametro che di default è: 10
           % d_1_2 è il fattore di smussamento dello stocastico veloce e che viene usato due volte, il parametro di default è: 3

% Controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

if not(MAtype=="SMA" || MAtype=="WMA" || MAtype=="EMA" || MAtype=="HMA" || MAtype=="DEMA" ...
        || MAtype=="TEMA")
    error ("Selezionare correttamente il tipo di media mobile fra SMA, WMA, EMA, HMA, DEMA, TEMA")
end

% Si estraggono i dati necessari al calcolo dell'STC
D=nomeT.Date;
C=nomeT.Close;
O=nomeT.Open;
L=nomeT.Low;
H=nomeT.High;

% Si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

% 1. si procede inizialmente al calcolo dell'MACD
[macd]=Macd(C,ps,pl,MAtype);

% 2. si procede al calcolo del massimo valore e del minimo valore dell'MACD
[Hmacd,Lmacd]=MaxMinMob(macd,c);

% 3. si procede al calcolo del primo stocastico sui valori determinato al punto 2
firstK=100*(macd-Lmacd)./(Hmacd-Lmacd); % sarebbe la prima K-line

% 4. si procede al calcolo della EMA a d_1_2 periodi dello stocastico determinato al punto 3
firstD=Ema(firstK,d_1_2);               % sarebbe la prima D-Line

% 5. si procede al calcolo del massimo e minimo valore del valore determinato al punto 4 e si calcola il secondo stocastico
secondK=SecondPercD(firstD,c);          % sarebbe la seconda K-line

% 6. si ri-utilizza il fattore di smussamento d_1_2 sul valore determinato al punto 5
stc=Ema(secondK,d_1_2);                 % sarebbe la seconda D-line e il valore dell'STC

% Si procede alla rappresentazione grafica dell'STC
figure(Name="Schaff Trend Cycle");
%
subplot(2,1,1);
hold on;
for i=righeT(1):righeT(end)
    plot([D(i),D(i)],[L(i),H(i)],"k");
    if C(i)<O(i)
        opt="r";
    else
        opt="g";
    end
    patch([D(i)-0.25,D(i)+0.25,D(i)+0.25,D(i)-0.25],[C(i),C(i),O(i),O(i)],opt);
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Grafico Candlestick del titolo "+T);
xlabel("Giornate");
ylabel("Quotazioni");
subplot(2,1,2);
plot(D(righeT),stc(righeT),"b");
hold on;
yline(25,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(75,"--k","ipercomprato",LabelVerticalAlignment="top");
%
for i=righeT(2):righeT(end)
    if stc(i-1)<25 && stc(i)>=25
        plot (D(i),stc(i),"o",'MarkerEdgeColor','#266402','MarkerFaceColor','#266402');
        xline(D(i),"LineStyle","--","Color",'#266402',"Label","S. di acquisto STC",LabelVerticalAlignment="bottom");
    elseif stc(i-1)>75 && stc(i)<75
        plot (D(i),stc(i),"o",'MarkerEdgeColor','r','MarkerFaceColor','r');
        xline(D(i),"--r","Segnale di vendita",LabelVerticalAlignment="top");
    end
end
%
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Schaff Trend Cycle del titolo "+T+ " con relativi segnali operativi");
legend("Schaff Trend Cycle",Location="best");
xlabel("Giornate");
ylabel("Schaff Trend Cycle");

% subfunctions

    function M=Sma(v,p)
        n=length(v);
        M=NaN(n,1);
        for k=p:n
            vals=v((k-p+1):k);
            M(k)=mean(vals,"omitnan");
        end
    end

    function M=Wma(v,p)
        n=length(v);
        M=NaN(n,1);
        pesi=(1:p)';
        for k=p:n
            vals=v((k-p+1):k);
            good=not(isnan(vals));
            M(k)=sum(vals(good).*pesi(good))/sum(pesi(good));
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

    function M=Ema(v,p)
        alpha=2/(p+1);
        M=EmaG(v,p,alpha);
    end

    function M=Hma(v,p)
        w0=Wma(v,p);
        w1=Wma(v,round(p/2));
        M=Wma(2*w1-w0,round(sqrt(p)));
    end

    function M=Dema(v,p)
        e1=Ema(v,p);
        M=2*e1-Ema(e1,p);
    end

    function M=Tema(v,p)
        e1=Ema(v,p);
        e2=Ema(e1,p);
        e3=Ema(e2,p);
        M=3*e1-3*e2+e3;
    end

    function [macd]=Macd(v,ps,pl,matype)
        if matype=="SMA"
            macd=Sma(v,ps)-Sma(v,pl);
        elseif matype=="WMA"
            macd=Wma(v,ps)-Wma(v,pl);
        elseif matype=="EMA"
            macd=Ema(v,ps)-Ema(v,pl);
        elseif matype=="HMA"
            macd=Hma(v,ps)-Hma(v,pl);
        elseif matype=="DEMA"
            macd=Dema(v,ps)-Dema(v,pl);
        elseif matype=="TEMA"
            macd=Tema(v,ps)-Tema(v,pl);
        end
    end

    function [HP,LP]=MaxMinMob(V,p)
        n=length(V);
        HP=NaN(n,1);
        LP=NaN(n,1);
        for h=p:n
            HP(h)=max(V((h-p+1):h));
            LP(h)=min(V((h-p+1):h));
        end
    end

    function secondperck=SecondPercD(PF,c)
        [HPF,LPF]=MaxMinMob(PF,c);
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

end
