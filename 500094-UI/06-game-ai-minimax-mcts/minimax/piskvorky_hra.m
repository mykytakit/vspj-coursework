function piskvorky_hra()
% PISKVORKY_HRA Knihovna herni logiky pro piskvorky 3x3
%
% Obsahuje:
%   inicializuj_desku()        -- vraci prazdnou desku 3x3
%   zobraz_desku(deska)        -- vypise desku do konzole
%   je_vitez(deska, hrac)      -- vraci true, pokud hrac vyhral
%   je_remiza(deska)           -- vraci true, pokud je remiza
%   volne_pozice(deska)        -- vraci seznam volnych policek [r, s]
%
% Reprezentace:
%   0 = prazdne pole
%   1 = hrac X (clovek)
%   2 = hrac O (AI)
%
% Spusteni bez argumentu provede jednoduchy test logiky:
    fprintf('=== Test herní logiky piskvorky_hra.m ===\n\n');

    deska = inicializuj_desku();
    fprintf('Prazdna deska:\n');
    zobraz_desku(deska);

    deska(1,1) = 1; deska(1,2) = 1; deska(1,3) = 1;  % Radek X
    fprintf('Po vyplneni radku 1 hracem X:\n');
    zobraz_desku(deska);
    fprintf('je_vitez(deska, 1) = %d  (ocekavano: 1)\n', je_vitez(deska, 1));
    fprintf('je_vitez(deska, 2) = %d  (ocekavano: 0)\n', je_vitez(deska, 2));

    deska = [1 2 1; 2 1 2; 2 1 2];
    fprintf('\nPlna deska bez viteze:\n');
    zobraz_desku(deska);
    fprintf('je_remiza(deska) = %d  (ocekavano: 1)\n', je_remiza(deska));

    deska = inicializuj_desku();
    deska(2,2) = 1;
    fprintf('\nDeska s jednim kamenem:\n');
    zobraz_desku(deska);
    pos = volne_pozice(deska);
    fprintf('Pocet volnych policek: %d  (ocekavano: 8)\n', size(pos, 1));
    fprintf('\nTest OK.\n');
end


% =========================================================================
%  HERNÍ LOGIKA -- lokalni subfunkce (dostupne pouze uvnitr tohoto souboru)
% =========================================================================

function deska = inicializuj_desku()
% INICIALIZUJ_DESKU Vraci prazdnou hraci desku 3x3 (matice nul)
    deska = zeros(3, 3);
end

% -------------------------------------------------------------------------

function zobraz_desku(deska)
% ZOBRAZ_DESKU Vypise aktualni stav desky do konzole
%
%   . = prazdne pole
%   X = hrac 1
%   O = hrac 2 (AI)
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

% -------------------------------------------------------------------------

function vitez = je_vitez(deska, hrac)
% JE_VITEZ Vraci true, pokud dany hrac vyhral
%
% Vstup:  deska - 3x3 matice, hrac - 1 nebo 2
% Vystup: vitez - logicka hodnota
    vitez = false;

    % Kontrola radku
    for r = 1:3
        if all(deska(r, :) == hrac)
            vitez = true; return;
        end
    end

    % Kontrola sloupcu
    for s = 1:3
        if all(deska(:, s) == hrac)
            vitez = true; return;
        end
    end

    % Kontrola hlavni diagonaly
    if all(diag(deska) == hrac)
        vitez = true; return;
    end

    % Kontrola vedlejsi diagonaly
    if all(diag(fliplr(deska)) == hrac)
        vitez = true;
    end
end

% -------------------------------------------------------------------------

function remiza = je_remiza(deska)
% JE_REMIZA Vraci true, pokud je deska plna a nikdo nevyhral
%
% Vstup:  deska - 3x3 matice
% Vystup: remiza - logicka hodnota
    remiza = all(deska(:) ~= 0) && ...
             ~je_vitez(deska, 1)  && ...
             ~je_vitez(deska, 2);
end

% -------------------------------------------------------------------------

function pozice = volne_pozice(deska)
% VOLNE_POZICE Vraci seznam volnych pozic na desce
%
% Vstup:  deska  - 3x3 matice
% Vystup: pozice - matice Nx2, kazdy radek = [radek, sloupec]
    pozice = [];
    for r = 1:3
        for s = 1:3
            if deska(r, s) == 0
                pozice = [pozice; r s]; %#ok<AGROW>
            end
        end
    end
end
