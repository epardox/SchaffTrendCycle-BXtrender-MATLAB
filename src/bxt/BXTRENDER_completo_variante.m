function BXTRENDER_completo_variante(nomeT,day1,day2,ps,pl,p,T)
%BXTRENDER_COMPLETO_VARIANTE B-Xtrender con le componenti di breve e di lungo periodo sullo stesso grafico.
%   BXTRENDER_completo_variante(nomeT, day1, day2, ps, pl, p, T)
%     nomeT  tabella dei prezzi letta da un CSV di Yahoo Finance (Date, Open, High, Low, Close)
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     ps     periodo della EMA corta (predefinito 5)
%     pl     periodo della EMA lunga (predefinito 20)
%     p      periodo dell'RSI del B-Xtrender (predefinito 15)
%     T      nome del titolo, usato nei titoli dei grafici
%   Tesi: capitolo 5.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono i valori
D=nomeT.Date;
C=nomeT.Close;
L=nomeT.Low;
H=nomeT.High;
O=nomeT.Open;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

%Calcolo il B-Xtrender di BrevePeriodo e di LungoPeriodo
bxtrenderBP=BXtrenderBP(C,ps,pl,p);
bxtrenderLP=BXtrenderLP(C,pl,p);

% si disegna la figura
figure(Name="Grafico Candlestick giornaliero e B-Xtrender");
%
% Grafico delle candele giapponesi e dei segnali bearish e bullish
subplot(2,1,1);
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
% Grafico del B-Xtrender (Short Term + Long Term Indicator)
subplot(2,1,2);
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
end
plot(D(righeT),bxtrenderLP(righeT),"k-","LineWidth",1);
hold off;
grid on;
grid minor;
MyAxisPadded;
title("B-Xtrender");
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
