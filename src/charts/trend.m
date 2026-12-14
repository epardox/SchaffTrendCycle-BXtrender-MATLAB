function trend(T1,day1,day2,nomeT1)
%TREND Grafico lineare dei prezzi di chiusura giornalieri.
%   trend(T1, day1, day2, nomeT1)
%     T1      tabella dei prezzi letta da un CSV di Yahoo Finance
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     nomeT1  nome del titolo, usato nel titolo del grafico
%   Tesi: capitoli 1-2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono dalle tabelle i vettori dei dati utili
D1=T1.Date;
C1=T1.Close;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT1=find(D1>=day1 & D1<=day2);

if isempty(righeT1)
    error("T1 non ha dati per il periodo [d1,d2]");
end

% si disegna la figura
figure(Name="Trend");
%
plot(D1(righeT1),C1(righeT1),'r');
hold on;

hold off;
%
grid on;
grid minor;
MyAxisPadded;
title("Grafico lineare dei prezzi di chiusura del titolo "+nomeT1);
legend(nomeT1,Location="best");
xlabel("Giornate");
ylabel("Prezzi di Chiusura");

end
