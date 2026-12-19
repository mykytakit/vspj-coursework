% HITORI_HRA - Hlavni skript pro hru Hitori
%
% Faze 1: Hrac hraje rucne pres GUI (klikani na pole)
% Faze 2: Agent resi stejne zadani
% Faze 3: Porovnani statistik
%
% Ovladani: Klik na pole prepina stav (zacerneno/nezacerneno)

clear; clc; close all;

% =============================================
% INICIALIZACE - pouziti pevneho zadani 5x5
% =============================================
mrizka = [4, 2, 3, 2, 5;
          5, 3, 4, 1, 3;
          3, 4, 5, 3, 1;
          2, 5, 1, 4, 4;
          1, 3, 2, 5, 2];

N = size(mrizka, 1);
fprintf('=== HITORI %dx%d ===\n', N, N);
fprintf('Zadani:\n');
disp(mrizka);

% Ulozeni zadani pro pozdejsi prehrani agentem
mrizka_zadani = mrizka;

% =============================================
% FAZE 1: HRAC
% =============================================
fprintf('--- FAZE 1: HRAC ---\n');
fprintf('Klikejte na pole pro zacerneni/odbeleni. Zavrte okno pro ukonceni.\n\n');

zacernene = false(N, N);
stat_hrac.pokusy = 0;
stat_hrac.spatne = 0;
stat_hrac.vysledek = 'Nedokonceno';

figure('Name', 'Hitori - Hrac', 'NumberTitle', 'off', 'Position', [100, 100, 500, 500]);
vizualizuj_hitori(mrizka, zacernene);
saveas(gcf, 'screenshot_zacatek.png');

tic;  % Spusteni casovace

hra_bezi = true;
while hra_bezi
    try
        [x, y, ~] = ginput(1);
    catch
        break;
    end

    sloupec = round(x);
    radek = round(y);

    if radek < 1 || radek > N || sloupec < 1 || sloupec > N
        continue;
    end

    % Prepnout stav zacerneni
    zacernene(radek, sloupec) = ~zacernene(radek, sloupec);
    stat_hrac.pokusy = stat_hrac.pokusy + 1;

    if zacernene(radek, sloupec)
        fprintf('Tah %d: zacerneno pole [%d,%d] (cislo %d)\n', ...
            stat_hrac.pokusy, radek, sloupec, mrizka(radek, sloupec));
    else
        fprintf('Tah %d: odbeleno pole [%d,%d]\n', ...
            stat_hrac.pokusy, radek, sloupec);
    end

    % Kontrola omezeni po kazde zmene
    ok = zkontroluj_omezeni_hitori(mrizka, zacernene);
    vizualizuj_hitori(mrizka, zacernene);

    if ok && any(zacernene(:))
        title('RESENI NALEZENO!');
        stat_hrac.vysledek = 'Nalezeno';
        fprintf('Hrac nasel reseni!\n');
        hra_bezi = false;
    else
        if ~ok
            % Spocitat spatne pokusy (omezeni poruseno)
            stat_hrac.spatne = stat_hrac.spatne + 1;
        end
        if ok
            title('Hitori - omezeni OK (pokracuj)');
        else
            title('Hitori - omezeni PORUSENO');
        end
    end
end

stat_hrac.cas = toc;
saveas(gcf, 'screenshot_hrac_konec.png');
fprintf('Hrac: cas=%.2f s, pokusy=%d, spatne=%d, vysledek=%s\n\n', ...
    stat_hrac.cas, stat_hrac.pokusy, stat_hrac.spatne, stat_hrac.vysledek);

% =============================================
% FAZE 2: AGENT
% =============================================
fprintf('--- FAZE 2: AGENT ---\n');

figure('Name', 'Hitori - Agent', 'NumberTitle', 'off', 'Position', [650, 100, 500, 500]);

tic;

% Spustit logickeho agenta
stav = hitori_agent(mrizka_zadani);
logicky_rozhodnuto = sum(stav(:) ~= 0);
fprintf('Agent: logicky rozhodnuto %d/%d poli pred backtrackingem\n', logicky_rozhodnuto, N*N);

% Zobrazit stav agenta v prubehu
for i = 1:N
    for j = 1:N
        if stav(i, j) == 1
            fprintf('Agent: pole [%d,%d]=%d -> BILE (pravidlo)\n', i, j, mrizka(i,j));
        elseif stav(i, j) == -1
            fprintf('Agent: pole [%d,%d]=%d -> CERNE (pravidlo)\n', i, j, mrizka(i,j));
        end
    end
end

% Spustit resic s backtrackingem
[reseni, nalezeno] = resit_hitori(mrizka_zadani);

stat_agent.cas = toc;
stat_agent.logicky = logicky_rozhodnuto;
stat_agent.backtrack = sum(stav(:) == 0);

if nalezeno
    stat_agent.vysledek = 'Nalezeno';
    fprintf('Agent nasel reseni!\n');
    vizualizuj_hitori(mrizka_zadani, reseni);
    title('Hitori - Agent: RESENI');
else
    stat_agent.vysledek = 'Nenalezeno';
    fprintf('Agent nenasel reseni!\n');
    vizualizuj_hitori(mrizka_zadani, false(N, N));
    title('Hitori - Agent: BEZ RESENI');
end

saveas(gcf, 'screenshot_agent_konec.png');
fprintf('Agent: cas=%.4f s, logicky=%d poli, backtrack=%d poli\n\n', ...
    stat_agent.cas, stat_agent.logicky, stat_agent.backtrack);

% =============================================
% FAZE 3: POROVNANI
% =============================================
fprintf('============================================\n');
fprintf('       POROVNANI: HRAC vs. AGENT\n');
fprintf('============================================\n');
fprintf('                 | Hrac       | Agent\n');
fprintf('--------------------------------------------\n');
fprintf('Cas (s)          | %-10.2f | %.4f\n', stat_hrac.cas, stat_agent.cas);
fprintf('Spatne pokusy    | %-10d | 0 (backtrack)\n', stat_hrac.spatne);
fprintf('Backtrack kroky  | %-10s | %d\n', '--', stat_agent.backtrack);
fprintf('Logicky rozhodnut| %-10s | %d/%d poli\n', '--', stat_agent.logicky, N*N);
fprintf('Vysledek         | %-10s | %s\n', stat_hrac.vysledek, stat_agent.vysledek);
fprintf('============================================\n');
