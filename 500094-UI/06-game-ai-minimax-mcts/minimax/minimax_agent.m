function [radek, sloupec] = minimax_agent(deska, ai_hrac)
% MINIMAX_AGENT Vrati nejlepsi tah pro AI pomoci minimax s alfa-beta orezavanim
%
% Vstup:
%   deska   - 3x3 matice (0=prazdne, 1=X, 2=O)
%   ai_hrac - cislo hrace AI (default: 2)
%
% Vystup:
%   radek, sloupec - nejlepsi tah pro AI (indexy 1..3)

    if nargin < 2
        ai_hrac = 2;
    end
    oponent = 3 - ai_hrac;

    pozice = volne_pozice(deska);
    if isempty(pozice)
        error('minimax_agent: Zadne volne pozice na desce!');
    end

    nejlepsi_skore = -Inf;
    radek   = pozice(1, 1);
    sloupec = pozice(1, 2);

    % Prochazi vsechny tahy AI a hleda nejlepsi pomoci minimax
    for i = 1:size(pozice, 1)
        r = pozice(i, 1);
        s = pozice(i, 2);
        deska(r, s) = ai_hrac;
        % Po tahu AI je na rade clovek (minimalizator) -> je_max = false
        skore = minimax(deska, 0, false, -Inf, Inf, ai_hrac, oponent);
        deska(r, s) = 0;

        if skore > nejlepsi_skore
            nejlepsi_skore = skore;
            radek   = r;
            sloupec = s;
        end
    end
end

% =========================================================================
%  POMOCNA FUNKCE: pocitani uzlu pro statistiky alfa-beta
% =========================================================================

function [uzly_bez, uzly_s] = spocitej_uzly(ai_hrac)
% SPOCITEJ_UZLY Spusti minimax z prazdne desky a vrati pocty navstivenych uzlu
%
% Vstup:  ai_hrac - cislo AI hrace (default 2)
% Vystup: uzly_bez - pocet uzlu BEZ orezavani
%         uzly_s   - pocet uzlu S alfa-beta orezavanim
    if nargin < 1
        ai_hrac = 2;
    end
    oponent = 3 - ai_hrac;
    prazdna = zeros(3, 3);

    [~, uzly_bez] = minimax_count(prazdna, 0, true, -Inf, Inf, ai_hrac, oponent, false);
    [~, uzly_s  ] = minimax_count(prazdna, 0, true, -Inf, Inf, ai_hrac, oponent, true);
end

% =========================================================================
%  LOKALNI SUBFUNKCE -- minimax jadro
% =========================================================================

function skore = minimax(deska, hloubka, je_max, alfa, beta, ai_hrac, oponent)
% MINIMAX Rekurzivni minimax s alfa-beta orezavanim
%
% Hodnoticí funkce:
%   +10 - hloubka  ... AI vyhrava (drive = lepsi)
%   -10 + hloubka  ... clovek vyhrava (drive = horsi pro AI)
%    0             ... remiza nebo hra pokracuje
%
% Vstup: deska, hloubka, je_max (true=AI hraje), alfa, beta, ai_hrac, oponent
% Vystup: skore

    % Terminalni stavy
    if je_vitez(deska, ai_hrac)
        skore = 10 - hloubka; return;
    end
    if je_vitez(deska, oponent)
        skore = -10 + hloubka; return;
    end
    if je_remiza(deska)
        skore = 0; return;
    end

    pozice = volne_pozice(deska);

    if je_max
        % Maximalizujici hrac = AI
        skore = -Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i, 1); s = pozice(i, 2);
            deska(r, s) = ai_hrac;
            hodnota = minimax(deska, hloubka+1, false, alfa, beta, ai_hrac, oponent);
            deska(r, s) = 0;
            skore = max(skore, hodnota);
            alfa  = max(alfa, skore);
            if alfa >= beta
                break;  % Beta orez: MIN uz ma lepsi alternativu
            end
        end
    else
        % Minimalizujici hrac = clovek
        skore = Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i, 1); s = pozice(i, 2);
            deska(r, s) = oponent;
            hodnota = minimax(deska, hloubka+1, true, alfa, beta, ai_hrac, oponent);
            deska(r, s) = 0;
            skore = min(skore, hodnota);
            beta  = min(beta, skore);
            if alfa >= beta
                break;  % Alfa orez: MAX uz ma lepsi alternativu
            end
        end
    end
end

% -------------------------------------------------------------------------

function [skore, pocet] = minimax_count(deska, hloubka, je_max, alfa, beta, ...
                                        ai_hrac, oponent, pouzij_ab)
% MINIMAX_COUNT Minimax s pocitadlem navstivenych uzlu
%
% Vstup: ... pouzij_ab - true = alfa-beta aktivni, false = bez orezavani
% Vystup: skore, pocet (pocet navstivenych uzlu vcetne tohoto)

    pocet = 1;  % Pocitame aktualni uzel

    if je_vitez(deska, ai_hrac)
        skore = 10 - hloubka; return;
    end
    if je_vitez(deska, oponent)
        skore = -10 + hloubka; return;
    end
    if je_remiza(deska)
        skore = 0; return;
    end

    pozice = volne_pozice(deska);

    if je_max
        skore = -Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i, 1); s = pozice(i, 2);
            deska(r, s) = ai_hrac;
            [hodnota, sub] = minimax_count(deska, hloubka+1, false, alfa, beta, ...
                                           ai_hrac, oponent, pouzij_ab);
            pocet = pocet + sub;
            deska(r, s) = 0;
            skore = max(skore, hodnota);
            if pouzij_ab
                alfa = max(alfa, skore);
                if alfa >= beta, break; end
            end
        end
    else
        skore = Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i, 1); s = pozice(i, 2);
            deska(r, s) = oponent;
            [hodnota, sub] = minimax_count(deska, hloubka+1, true, alfa, beta, ...
                                           ai_hrac, oponent, pouzij_ab);
            pocet = pocet + sub;
            deska(r, s) = 0;
            skore = min(skore, hodnota);
            if pouzij_ab
                beta = min(beta, skore);
                if alfa >= beta, break; end
            end
        end
    end
end

% =========================================================================
%  LOKALNI KOPIE HERNI LOGIKY
%  (MATLAB subfunkce nejsou sdilene mezi soubory -- nutna kopie)
% =========================================================================

function vitez = je_vitez(deska, hrac)
    vitez = false;
    for r = 1:3
        if all(deska(r, :) == hrac), vitez = true; return; end
    end
    for s = 1:3
        if all(deska(:, s) == hrac), vitez = true; return; end
    end
    if all(diag(deska) == hrac),        vitez = true; return; end
    if all(diag(fliplr(deska)) == hrac), vitez = true; end
end

function remiza = je_remiza(deska)
    remiza = all(deska(:) ~= 0) && ~je_vitez(deska, 1) && ~je_vitez(deska, 2);
end

function pozice = volne_pozice(deska)
    pozice = [];
    for r = 1:3
        for s = 1:3
            if deska(r, s) == 0
                pozice = [pozice; r s]; %#ok<AGROW>
            end
        end
    end
end
