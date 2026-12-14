function trend3(T,day1,day2,nomeT)
%TREND3 Grafico a candele giapponesi.
%   trend3(T, day1, day2, nomeT)
%     T      tabella dei prezzi letta da un CSV di Yahoo Finance
%     day1   primo giorno del periodo da disegnare (datetime)
%     day2   ultimo giorno del periodo da disegnare (datetime)
%     nomeT  nome del titolo, usato nel titolo del grafico
%   Tesi: capitolo 2.

% controlli iniziali
if not(day1<day2)
    error("la data day1 non precede la data day2");
end

% si estraggono dalle tabelle i vettori dei dati utili
D=T.Date;
C=T.Close;
L=T.Low;
H=T.High;
O=T.Open;

% si cercano le righe corrispondenti al periodo [day1,day2]
righeT=find(D>=day1 & D<=day2);
if isempty(righeT)
    error("T non ha dati per il periodo [d1,d2]");
end

% si disegna la figura
figure(Name="Candlestick");
%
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
title("Grafico a candele giapponesi del titolo "+nomeT);
xlabel("Giornate");
ylabel("Prezzi");

end
