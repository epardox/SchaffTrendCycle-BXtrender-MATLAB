function SchaffTrendCycle(nomeT,day1,day2,ps,pl,c,d_1_2,MAtype,T)
%SCHAFFTRENDCYCLE Schaff Trend Cycle con media mobile a scelta.
%   SchaffTrendCycle(nomeT, day1, day2, ps, pl, c, d_1_2, MAtype, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della media mobile corta del MACD (predefinito 23)
%     pl     periodo della media mobile lunga del MACD (predefinito 50)
%     c      lunghezza del ciclo dei due stocastici (predefinito 10)
%     d_1_2  periodo di smussamento, usato due volte (predefinito 3)
%     MAtype media mobile usata per il MACD: "SMA", "WMA", "EMA", "HMA",
%            "DEMA" o "TEMA" (lo STC originale di Schaff usa "EMA")
%     T      nome del titolo, usato nei titoli dei grafici
%   Tesi: capitolo 4.

%23,50,10,3

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

if not(MAtype=="SMA" || MAtype=="WMA" || MAtype=="EMA" || MAtype=="HMA" || MAtype=="DEMA" || MAtype=="TEMA")
    error ("Selezionare correttamente il tipo di media mobile fra SMA, WMA, EMA, HMA, DEMA, TEMA")
end

% si estraggono i dati necessari al calcolo dell'STC
D=nomeT.Date;
C=nomeT.Close;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

% si procede al calcolo dell'MACD
[macd]=Macd(C,ps,pl,MAtype);

% si procede al calcolo del massimo valore e del minimo valore
[Hmacd,Lmacd]=MaxMinMob(macd,c);

firstK=100*(macd-Lmacd)./(Hmacd-Lmacd);

firstD=Ema(firstK,d_1_2);

secondK=SecondPercD(firstD,c);

stc=Ema(secondK,d_1_2);

% si procede alla rappresentazione grafica dell'STC
figure(Name="Schaff Trend Cycle");
%
plot(D(righeT),stc(righeT),"b");
hold on;
yline(25,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(75,"--k","ipercomprato",LabelVerticalAlignment="top");

hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Schaff Trend Cycle con media " +MAtype+ " del titolo "+T);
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
