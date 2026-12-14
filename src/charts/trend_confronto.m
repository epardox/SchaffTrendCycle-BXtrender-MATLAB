function trend_confronto(T1,day1,day2,nomeT1)
%TREND_CONFRONTO Grafico lineare, a barre colorate e a candele a confronto.
%   trend_confronto(T1, day1, day2, nomeT1)
%     T1      tabella dei prezzi letta da un CSV di Yahoo Finance
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     nomeT1  nome del titolo (non compare in questo grafico)
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono dalla tabella T1 i vettori dei dati utili
D1=T1.Date;
C1=T1.Close;
O1=T1.Open;
L1=T1.Low;
H1=T1.High;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT1=find(D1>=day1 & D1<=day2);

if isempty(righeT1)
    error("T1 non ha dati per il periodo [d1,d2]");
end

% si disegna la figura
figure(Name="Confronto grafici temporali");
%
subplot(1,3,1);
plot(D1(righeT1),C1(righeT1),'b');
grid on;
grid minor;
MyAxisPadded;
title("Grafico Lineare");
xlabel("Giornate");
ylabel("Quotazioni");
%

subplot(1,3,2);
hold on;
for i=righeT1(1):righeT1(end)
    if i==1
        opt="b";
    elseif C1(i)>C1(i-1)
        opt="g";
    elseif C1(i)<C1(i-1)
        opt="r";
    else
        opt="b";
    end
    plot([D1(i),D1(i)],[L1(i),H1(i)],opt);
    plot([D1(i),D1(i)+0.4],[C1(i),C1(i)],opt);
    plot([D1(i)-0.4,D1(i)],[O1(i),O1(i)],opt);
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Grafico a Barre (Colorato)");
xlabel("Giornate");
ylabel("Quotazioni");

subplot(1,3,3);
hold on;
for i=righeT1(1):righeT1(end)
    plot([D1(i),D1(i)],[L1(i),H1(i)],"k");
    if C1(i)<O1(i)
        opt="r";
    else
        opt="g";
    end
    patch([D1(i)-0.25,D1(i)+0.25,D1(i)+0.25,D1(i)-0.25],[C1(i),C1(i),O1(i),O1(i)],opt);
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Grafico Candlestick");
xlabel("Giornate");
ylabel("Quotazioni");
%

end
