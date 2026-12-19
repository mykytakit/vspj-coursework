function [W1, b1, W2, b2] = inicializuj_vahy(strategie, n_vstup, n_skryta, n_vystup)
% INICIALIZUJ_VAHY - Inicializace vah a biasu site podle zvolene strategie.
%
% PROC tato funkce:
%   Experiment E3 srovnava 4 inicializacni strategie. Centralizace logiky
%   na jednom miste zaruci ferove srovnani -- ostatni casti site jsou
%   identicke.
%
% Vstup:
%   strategie -- 'nulova' | 'mala_nahodna' | 'xavier' | 'he'
%   n_vstup   -- pocet vstupnich neuronu (pro XOR vzdy 2)
%   n_skryta  -- pocet skrytych neuronu (E2: 1, 2, 4, 8)
%   n_vystup  -- pocet vystupnich neuronu (pro XOR vzdy 1)
%
% Vystup:
%   W1 -- vahy vstup -> skryta vrstva (n_skryta x n_vstup)
%   b1 -- biasy skryte vrstvy (n_skryta x 1)
%   W2 -- vahy skryta -> vystup (n_vystup x n_skryta)
%   b2 -- biasy vystupni vrstvy (n_vystup x 1)
%
% POZN: pouzivame format "neurony v radcich" (n_skryta x n_vstup),
%       tedy forward = W * x + b. Tim se zbavime transpozic ve smycce.

switch lower(strategie)
    case 'nulova'
        % Vsechny vahy = 0. Ocekavame, ze sit se nenauci kvuli symetrii:
        % vsechny skryte neurony pocitaji totez a maji stejny gradient.
        W1 = zeros(n_skryta, n_vstup);
        b1 = zeros(n_skryta, 1);
        W2 = zeros(n_vystup, n_skryta);
        b2 = zeros(n_vystup, 1);

    case 'mala_nahodna'
        % Naivni inicializace U(-0.5, 0.5). Funguje pro male site,
        % ale neskaluje na hlubsi.
        W1 = (rand(n_skryta, n_vstup) - 0.5);
        b1 = (rand(n_skryta, 1) - 0.5);
        W2 = (rand(n_vystup, n_skryta) - 0.5);
        b2 = (rand(n_vystup, 1) - 0.5);

    case 'xavier'
        % Xavier/Glorot (2010) -- pro sigmoid a tanh.
        % std = sqrt(2 / (fan_in + fan_out)), normalni rozdeleni.
        std1 = sqrt(2 / (n_vstup + n_skryta));
        std2 = sqrt(2 / (n_skryta + n_vystup));
        W1 = randn(n_skryta, n_vstup) * std1;
        b1 = zeros(n_skryta, 1);
        W2 = randn(n_vystup, n_skryta) * std2;
        b2 = zeros(n_vystup, 1);

    case 'he'
        % He et al. (2015) -- urceno pro ReLU.
        % std = sqrt(2 / fan_in), normalni rozdeleni.
        std1 = sqrt(2 / n_vstup);
        std2 = sqrt(2 / n_skryta);
        W1 = randn(n_skryta, n_vstup) * std1;
        b1 = zeros(n_skryta, 1);
        W2 = randn(n_vystup, n_skryta) * std2;
        b2 = zeros(n_vystup, 1);

    otherwise
        error('Neznama inicializacni strategie: %s', strategie);
end
end
