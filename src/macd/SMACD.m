function SMACD(nomeT,day1,day2,T)
%SMACD Prezzi di chiusura e Stochastic MACD (Apirine) con linea di segnale e istogramma.
%   SMACD(nomeT, day1, day2, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     T      nome del titolo, usato nei titoli dei grafici
%   Parametri: EMA 12 e 26, segnale 9, periodo dello stocastico 45;
%   ipercomprato e ipervenduto a +10 e -10.
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

D=nomeT.Date;
C=nomeT.Close;
H=nomeT.High;
L=nomeT.Low;

[r1,r2]=FindRows(nomeT.Date,day1,day2);
righeP=r1:r2;

ps=12;
pl=26;
pg=9;
lbperiod=45;

[smacd,signal,smacdhist]=Smacd(C,H,L,ps,pl,pg,lbperiod);

figure(Name="STMACD");
%
subplot(2,1,1);
plot(D(righeP),C(righeP),"b");
grid on;
grid minor;
MyAxisPadded;
title("Grafico delle chiusure giornaliere del titolo "+T);
legend("Prezzi di chiusura",Location="best");
xlabel("Giornate");
ylabel("Quotazioni");
%
subplot (2,1,2)
hold on
plot(D(righeP),smacd(righeP),"Color",[0 0.4470 0.7410]);
hold on;
plot(D(righeP),signal(righeP),"Color",[0.8500 0.3250 0.0980]);
yline(0,"k")
yline(-10,"--k","ipervenduto",LabelVerticalAlignment="bottom");
yline(10,"--k","ipercomprato",LabelVerticalAlignment="top");
for i=righeP(1):righeP(end)
    if smacdhist(i)>0
        bar(D(i),smacdhist(i),'FaceColor',"g");
    elseif smacdhist(i)<0
        bar(D(i),smacdhist(i),'FaceColor',"r");
    end
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("STMACD");
legend("STMACD Line", "Signal Line",Location="best");
xlabel("Giornate");
ylabel("STMACD");

% subfunctions

    function [r1,r2]=FindRows(days,d1,d2)
        if days(end)<d1 || days(1)>d2
            error("Non vi sono dati per il periodo [d1,d2]");
        end
        r1=find(days>=d1,1);
        r2=find(days<=d2,1,"last");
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
