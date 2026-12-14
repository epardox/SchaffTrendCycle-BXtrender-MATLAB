function confrontoMACDeSTMACD(nomeT,day1,day2,T)
%CONFRONTOMACDESTMACD MACD e Stochastic MACD (Apirine) sullo stesso grafico.
%   confrontoMACDeSTMACD(nomeT, day1, day2, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     T      nome del titolo, usato nei titoli dei grafici
%   Parametri: EMA 12 e 26, segnale 9, periodo dello stocastico 45.
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i dati necessari al calcolo dell'MACD e dell'STMACD
D=nomeT.Date;
C=nomeT.Close;
H=nomeT.High;
L=nomeT.Low;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeP=find(D>=day1 & D<=day2);
if isempty(righeP)
    error("T non ha dati per il periodo [d1,d2]");
end

% si impostano di default i dati per l'MACD e l'STMACD
ps=12;
pl=26;
pg=9;
lbperiod=45;

% si calcolano l'MACD e l'STMACD
[macd,signalMACD,~]=Macd(C,ps,pl,pg);
[smacd,signalSMACD,~]=Smacd(C,H,L,ps,pl,pg,lbperiod);

% si procede alla rappresentazione grafica dell'MACD e dell'STMACD
figure(Name="Confronto MACD e STMACD");
%
yyaxis left
plot(D(righeP),smacd(righeP),"Color",[0.3010 0.7450 0.9330]);
hold on;
plot(D(righeP),signalSMACD(righeP),"LineStyle","--","Color",[0.9290 0.6940 0.1250]);
yline(0,"k")
yline(-10,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(10,"--k","ipercomprato",LabelVerticalAlignment="top");
hold off;
ylabel("STMACD")
%
yyaxis right
plot(D(righeP),macd(righeP),"b");
hold on;
plot(D(righeP),signalMACD(righeP),"LineStyle","--","Color","r");
grid on;
grid minor;
MyAxisPadded;
title("Confronto MACD e STMACD relativo al titolo "+T);
xlabel("Giornate");
legend("STMACD Line", "Signal Line STMACD", "", "", "", "MACD Line", "Signal Line MACD", Location="best");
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

    function [smacd,signal,smacdhist]=Smacd(chius,high,low,ps,pl,pg,lbperiod)
        [HP,LP]=Lhl(high,low,lbperiod);
        StochEMAs=(Ema(chius,ps)-LP)./(HP-LP);
        StochEMAl=(Ema(chius,pl)-LP)./(HP-LP);
        smacd=(StochEMAs-StochEMAl)*100;
        signal=Ema(smacd,pg);
        smacdhist=smacd-signal;
    end

    function [HP,LP]=Lhl(H,L,p)
        % massimo dei massimi e minimo dei minimi sugli ultimi p giorni, giorno per giorno
        n=length(H);
        HP=NaN(n,1);
        LP=NaN(n,1);
        for h=p:n
            HP(h)=max(H((h-p+1):h));
            LP(h)=min(L((h-p+1):h));
        end
    end

end
