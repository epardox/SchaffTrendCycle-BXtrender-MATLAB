function trend2(T1,day1,day2,nomeT1)
%TREND2 Grafico a barre Open-High-Low-Close.
%   trend2(T1, day1, day2, nomeT1)
%     T1      tabella dei prezzi letta da un CSV di Yahoo Finance
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     nomeT1  nome del titolo, usato nel titolo del grafico
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono dalle tabelle i vettori dei dati utili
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

figure(Name="Grafico Open-High-Low-Close");
%
hold on;
for i=righeT1(1):righeT1(end)
plot([D1(i),D1(i)],[L1(i),H1(i)],"k");
plot([D1(i),D1(i)+0.4],[C1(i),C1(i)],"k");
plot([D1(i)-0.4,D1(i)],[O1(i),O1(i)],"k");
end
hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Grafico a barre dei prezzi Open-High-Low-Close del titolo "+nomeT1);
legend(nomeT1,Location="best");
xlabel("Giornate");
ylabel("Quotazioni");

end
