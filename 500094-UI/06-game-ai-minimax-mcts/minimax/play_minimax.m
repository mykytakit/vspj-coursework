function play_minimax()
% PLAY_MINIMAX Piskvorky 3x3 -- Clovek vs Minimax AI (alfa-beta orezavani)
%
% Spusteni: >> play_minimax
%
% Strucny popis:
%   1. Inicializuje prazdnou desku
%   2. Zepta se hrace na volbu symbolu (X=prvni / O=druhy)
%   3. Strida tahy cloveka a AI
%   4. Po kazdem tahu zobrazuje desku
%   5. Detekuje vyhru / prohru / remiizu a vypise vysledek
%   6. Na konci zobrazi statistiky alfa-beta orezavani

    clc;
    fprintf('=========================================\n');
    fprintf('  PISKVORKY 3x3 -- Minimax + alfa-beta\n');
    fprintf('=========================================\n\n');

    % ---- Volba symbolu ----
    fprintf('Hrajete jako X (prvni) nebo O (druhy)?\n');
    volba = '';
    while ~strcmpi(volba, 'x') && ~strcmpi(volba, 'o')
        volba = input('Zadejte X nebo O: ', 's');
        if isempty(volba), volba = ''; end
    end

    if strcmpi(volba, 'x')
        clovek = 1; ai = 2;
        fprintf('\nHrajete jako X (prvni). AI hraje jako O.\n\n');
    else
        clovek = 2; ai = 1;
        fprintf('\nHrajete jako O (druhy). AI hraje jako X (prvni).\n\n');
    end

    % ---- Hlavni smycka ----
    deska    = inicializuj_desku();
    aktualni = 1;    % X vzdy zacina
    bezi     = true;

    fprintf('Zadavejte pozici jako cislo radku a sloupce (1 az 3).\n');
    zobraz_desku(deska);

    while bezi
        if aktualni == clovek
            % --- Tah cloveka ---
            fprintf('Vas tah (%s):\n', sym(aktualni));
            ok = false;
            while ~ok
                r = input('  Radek  (1-3): ');
                s = input('  Sloupec (1-3): ');
                if ~isnumeric(r) || ~isnumeric(s) || ...
                   numel(r) ~= 1 || numel(s) ~= 1 || ...
                   r < 1 || r > 3 || s < 1 || s > 3
                    fprintf('  Neplatny vstup. Zadejte cela cisla 1 az 3.\n');
                elseif deska(r, s) ~= 0
                    fprintf('  Pole [%d,%d] je obsazeno. Zkuste jine.\n', r, s);
                else
                    ok = true;
                end
            end
        else
            % --- Tah AI (minimax s alfa-beta) ---
            fprintf('AI (%s) voli tah...\n', sym(aktualni));
            [r, s] = minimax_agent(deska, ai);
            fprintf('AI hraje na [%d, %d].\n', r, s);
        end

        deska(r, s) = aktualni;
        zobraz_desku(deska);

        % Kontrola vysledku
        if je_vitez(deska, aktualni)
            if aktualni == clovek
                fprintf('*** GRATULUJEME! Vyhravate! ***\n\n');
            else
                fprintf('*** AI vyhrava! Lepsi stesti priste. ***\n\n');
            end
            bezi = false;
        elseif je_remiza(deska)
            fprintf('*** Remiza! Dobre zahrano. ***\n\n');
            bezi = false;
        else
            aktualni = 3 - aktualni;  % Strida hraci
        end
    end

    % ---- D) Statistiky alfa-beta orezavani ----
    fprintf('-------------------------------------------\n');
    fprintf('       Statistiky alfa-beta orezavani\n');
    fprintf('-------------------------------------------\n');
    fprintf('Pocitam uzly na prazdne desce...\n');

    [uzly_bez, uzly_s] = spocitej_uzly(ai);
    uspora = (1 - uzly_s / uzly_bez) * 100;

    fprintf('\nPorovnani minimax vs alfa-beta:\n');
    fprintf('  Minimax bez orezavani: %7d uzlu\n', uzly_bez);
    fprintf('  Minimax s alfa-beta:   %7d uzlu\n', uzly_s);
    fprintf('  Uspora:                %6.1f %%\n\n', uspora);
end

% =========================================================================
%  LOKALNI SUBFUNKCE -- herni logika
%  (Kopie z piskvorky_hra.m; MATLAB sdileni subfunkci mezi soubory nedovoli)
% =========================================================================

function deska = inicializuj_desku()
    deska = zeros(3, 3);
end

function zobraz_desku(deska)
    symboly = {'.', 'X', 'O'};
    fprintf('\n    1   2   3\n');
    fprintf('  +-----------+\n');
    for r = 1:3
        fprintf('%d | ', r);
        for s = 1:3
            fprintf(' %s ', symboly{deska(r, s) + 1});
        end
        fprintf('|\n');
    end
    fprintf('  +-----------+\n\n');
end

function vitez = je_vitez(deska, hrac)
    vitez = false;
    for r = 1:3
        if all(deska(r, :) == hrac), vitez = true; return; end
    end
    for s = 1:3
        if all(deska(:, s) == hrac), vitez = true; return; end
    end
    if all(diag(deska) == hrac),         vitez = true; return; end
    if all(diag(fliplr(deska)) == hrac), vitez = true; end
end

function remiza = je_remiza(deska)
    remiza = all(deska(:) ~= 0) && ~je_vitez(deska,1) && ~je_vitez(deska,2);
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

function s = sym(hrac)
    if hrac == 1, s = 'X'; else, s = 'O'; end
end

% =========================================================================
%  STATISTIKY ALFA-BETA OREZAVANI
%  (spocitej_uzly neni volatelna z minimax_agent.m -- MATLAB omezeni)
% =========================================================================

function [uzly_bez, uzly_s] = spocitej_uzly(ai_hrac)
% SPOCITEJ_UZLY Spusti minimax z prazdne desky a vrati pocty navstivenych uzlu
    oponent  = 3 - ai_hrac;
    prazdna  = zeros(3, 3);
    [~, uzly_bez] = minimax_count(prazdna, 0, true, -Inf, Inf, ai_hrac, oponent, false);
    [~, uzly_s  ] = minimax_count(prazdna, 0, true, -Inf, Inf, ai_hrac, oponent, true);
end

function [skore, pocet] = minimax_count(deska, h, je_max, alfa, beta, ai, op, ab)
% MINIMAX_COUNT Minimax s pocitadlem uzlu; ab=true zapina alfa-beta orezavani
    pocet = 1;
    if je_vitez(deska, ai), skore =  10 - h; return; end
    if je_vitez(deska, op), skore = -10 + h; return; end
    if je_remiza(deska),    skore = 0;       return; end

    pozice = volne_pozice(deska);
    if je_max
        skore = -Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i,1); s = pozice(i,2);
            deska(r,s) = ai;
            [v, sub] = minimax_count(deska, h+1, false, alfa, beta, ai, op, ab);
            pocet = pocet + sub;
            deska(r,s) = 0;
            skore = max(skore, v);
            if ab
                alfa = max(alfa, skore);
                if alfa >= beta, break; end
            end
        end
    else
        skore = Inf;
        for i = 1:size(pozice, 1)
            r = pozice(i,1); s = pozice(i,2);
            deska(r,s) = op;
            [v, sub] = minimax_count(deska, h+1, true, alfa, beta, ai, op, ab);
            pocet = pocet + sub;
            deska(r,s) = 0;
            skore = min(skore, v);
            if ab
                beta = min(beta, skore);
                if alfa >= beta, break; end
            end
        end
    end
end