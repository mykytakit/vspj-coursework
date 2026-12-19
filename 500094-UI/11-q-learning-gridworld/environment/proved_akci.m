function [novy_stav, odmena, je_terminal] = proved_akci(prostredi, stav, akce)
% PROVED_AKCI Prechodova funkce GridWorldu - aplikuje akci na stav.
%
% Vstup:
%   prostredi - struktura z vytvor_prostredi
%   stav      [r, s] aktualni pozice (radek, sloupec)
%   akce      1 = nahoru, 2 = dolu, 3 = doleva, 4 = doprava
%
% Vystup:
%   novy_stav   [r, s] nova pozice
%   odmena      okamzita odmena za prechod
%   je_terminal true pokud novy stav je cil nebo past
%
% PROC: Tato funkce reprezentuje dynamiku prostredi P(s'|s,a).
% V deterministickem GridWorldu vede kazda akce vzdy ke stejnemu vysledku.

    [R, S] = size(prostredi.mapa);
    r = stav(1);
    s = stav(2);

    % Kandidatni nova pozice podle akce.
    % PROC: kodovani 1-4 odpovida zadani cviceni
    switch akce
        case 1  % nahoru
            nr = r - 1;
            ns = s;
        case 2  % dolu
            nr = r + 1;
            ns = s;
        case 3  % doleva
            nr = r;
            ns = s - 1;
        case 4  % doprava
            nr = r;
            ns = s + 1;
        otherwise
            error('Neplatna akce: %d. Povolene jsou 1-4.', akce);
    end

    % Kontrola hranic mapy.
    % PROC: pokud agent vyjede mimo mapu, zustane na miste s penalizaci -0.1
    mimo_mapu = (nr < 1 || nr > R || ns < 1 || ns > S);

    if mimo_mapu
        novy_stav = stav;
        odmena = -0.1;
        je_terminal = false;
        return;
    end

    % Kontrola zdi.
    % PROC: zed je neprostupna, agent zustane na miste se step penalty
    if prostredi.mapa(nr, ns) == 1
        novy_stav = stav;
        odmena = -0.1;
        je_terminal = false;
        return;
    end

    % Pohyb je platny - aplikuj.
    novy_stav = [nr, ns];
    odmena = prostredi.odmeny(nr, ns);

    % Detekce terminalniho stavu.
    % PROC: epizoda konci pri dosazeni cile (+10) nebo pasti (-10)
    je_cil = (nr == prostredi.cil(1) && ns == prostredi.cil(2));
    je_past = false;
    for k = 1:size(prostredi.pasti, 1)
        if prostredi.pasti(k, 1) == nr && prostredi.pasti(k, 2) == ns
            je_past = true;
            break;
        end
    end
    je_terminal = je_cil || je_past;
end
