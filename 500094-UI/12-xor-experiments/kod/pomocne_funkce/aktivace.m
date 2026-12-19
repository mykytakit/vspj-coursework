function [fce, derivace] = aktivace(nazev)
% AKTIVACE - Vrati handle na aktivacni funkci a jeji derivaci.
%
% PROC tato funkce:
%   V experimentu E1 srovnavame ctyri aktivacni funkce. Misto if-else
%   uvnitr trenovaci smycky (pomale, neprehledne) vratime ukazatele na
%   funkce a derivaci se vola jednim radkem. Trenovaci kod se nemeni.
%
% Vstup:
%   nazev -- jeden z 'sigmoid', 'tanh', 'relu', 'prahova'
%
% Vystup:
%   fce      -- handle f(s)   ... aktivacni funkce
%   derivace -- handle df(s, y)... derivace vyjadrena pres VYSTUP y = f(s)
%                                 (rychlejsi, nepotrebujeme znovu s)
%
% POZN: 'prahova' nema spojitou derivaci, vracime 0 (gradient se neuci).
%       Slouzi v E1 k empirickemu prokazani, ze backprop s prahovou
%       funkci nefunguje (vsechny delty jsou nulove).

switch lower(nazev)
    case 'sigmoid'
        fce      = @(s) 1 ./ (1 + exp(-s));
        derivace = @(s, y) y .* (1 - y);

    case 'tanh'
        fce      = @(s) tanh(s);
        derivace = @(s, y) 1 - y.^2;

    case 'relu'
        % Pozn: pro s == 0 je derivace formalne nedefinovana,
        % konvenci volime 0 (sub-gradient).
        fce      = @(s) max(0, s);
        derivace = @(s, y) double(s > 0);

    case 'prahova'
        % Heavisidova funkce: 1 pro s >= 0, jinak 0.
        % Derivace je nulova vsude krome s = 0 (kde je Dirac).
        % Vracime 0 -- backprop pak neaktualizuje vahy.
        fce      = @(s) double(s >= 0);
        derivace = @(s, y) zeros(size(s));

    otherwise
        error('Neznama aktivacni funkce: %s', nazev);
end
end
