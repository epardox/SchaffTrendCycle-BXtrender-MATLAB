function MyAxisPadded(p)
%MYAXISPADDED Assi adattati ai dati con un piccolo margine orizzontale.
%   MyAxisPadded(p) adatta gli assi ai dati e aggiunge su entrambi i lati
%   il p per cento dell'intervallo delle x (predefinito 5).

    if nargin<1, p=5; end
    axis tight;
    xl=xlim;
    dx=(xl(2)-xl(1))*(p/100);
    axis padded;
    xlim([xl(1)-dx,xl(2)+dx]);
end
