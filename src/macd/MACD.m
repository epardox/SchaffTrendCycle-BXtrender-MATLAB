function MACD(nomeT,day1,day2,ps,pl,pg,T)
%MACD Prezzi di chiusura e MACD (linea MACD, linea di segnale, istogramma).
%   MACD(nomeT, day1, day2, ps, pl, pg, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della EMA corta (predefinito 12)
%     pl     periodo della EMA lunga (predefinito 26)
%     pg     periodo della EMA della linea di segnale (predefinito 9)
%     T      nome del titolo, usato nei titoli dei grafici
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i dati necessari al calcolo dell'MACD
D=nomeT.Date;
C=nomeT.Close;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeP=find(D>=day1 & D<=day2);
if isempty(righeP)
    error("T non ha dati per il periodo [d1,d2]");
end

% si calcola l'MACD
[macd,signal,macdhist]=Macd(C,ps,pl,pg);

% si procede alla rappresentazione grafica dei prezzi di chiusura e dell'MACD
figure(Name="MACD");
%
subplot(2,1,1);
plot(D(righeP),C(righeP),"b");
grid on;
grid minor;
MyAxisPadded;
title("Grafico delle chiusure giornaliere del titolo " +T);
legend("Prezzi di chiusura",Location="best");
xlabel("Giornate");
ylabel("Quotazioni");
%
subplot (2,1,2)
hold on
plot(D(righeP),macd(righeP),"Color",[0 0.4470 0.7410]);
plot(D(righeP),signal(righeP),"Color",[0.8500 0.3250 0.0980]);
yline(0,"k")
for i=righeP(1):righeP(end)
    if macdhist(i)>0
        bar(D(i),macdhist(i),'FaceColor',"g");
    elseif macdhist(i)<0
        bar(D(i),macdhist(i),'FaceColor',"r");
    end
end
%
grid on;
grid minor;
MyAxisPadded;
title("MACD del titolo " +T);
legend("MACD Line", "Signal Line",Location="best");
xlabel("Giornate");
ylabel("MACD");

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

    function [macd,signal,macdhist]=Macd(v,ps,pl,pg)
        macd=Ema(v,ps)-Ema(v,pl);
        signal=Ema(macd,pg);
        macdhist=macd-signal;
    end

end
