function bludiste = generuj_bludiste(n, hustota)
% GENERUJ_BLUDISTE - Generuje nahodne ctvercove bludiste
%
% Vstup:
%   n       - rozmer bludiste (n x n), default 20
%   hustota - procento prekazek (0..1), default 0.15
%
% Vystup:
%   bludiste - matice n x n (0 = volno, 1 = prekazka)

% Vychozi hodnoty argumentu
if nargin < 1
    n = 20;
end
if nargin < 2
    hustota = 0.15;
end

% Vygeneruj nahodnou matici prekazek
% rand() vraci hodnoty 0..1; prekazka tam, kde hodnota < hustota
bludiste = double(rand(n, n) < hustota);

% Zajisti, ze start [1,1] a cil [n,n] jsou vzdy volne (hodnota 0)
bludiste(1, 1) = 0;
bludiste(n, n) = 0;

end