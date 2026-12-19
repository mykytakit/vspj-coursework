% run_maze.m
% Hlavni skript: Prohledavani bludiste BFS vs DFS
%
% Co skript dela:
%   1. Vygeneruje 100 pruchozich bludist 20x20 s 15% prekazek
%   2. Spusti BFS a DFS na kazdem bludisti
%   3. Vypise textove statistiky (delka cesty, pocet kroku, srovnani)
%   4. Vytvori sloupcovy graf pro prvnich 5 bludist
%   5. Vizualizuje jedno bludiste s cestami BFS a DFS

clear; clc; close all;

% Parametry bludiste
N = 20;          % rozmer bludiste (20x20)
HUSTOTA = 0.15;  % 15% prekazek
POCET = 100;     % pocet pruchozich bludist

START = [1, 1];
CIL   = [N, N];

% Vytvor slozku pro vysledky (pokud neexistuje)
if ~exist('vysledky', 'dir')
    mkdir('vysledky');
end

%% =========================================================
%  CAST 1: Generovani 100 pruchozich bludist
% ==========================================================
fprintf('Generuji %d pruchozich bludist...\n', POCET);

bludiste_sada = cell(1, POCET);  % uloziste bludist
pocet_pruchozich = 0;
pocet_pokusu = 0;

while pocet_pruchozich < POCET
    pocet_pokusu = pocet_pokusu + 1;
    b = generuj_bludiste(N, HUSTOTA);
    % Overeni pruchoznosti: BFS najde cestu, pokud existuje
    [cesta_test, ~, ~] = bfs(b, START, CIL);
    if ~isempty(cesta_test)
        pocet_pruchozich = pocet_pruchozich + 1;
        bludiste_sada{pocet_pruchozich} = b;
    end
end

fprintf('Hotovo! Celkem pokusu generatoru: %d\n\n', pocet_pokusu);

%% =========================================================
%  CAST 2: Spusteni BFS a DFS na vsech bludistich
% ==========================================================
fprintf('Spoustim BFS a DFS na vsech %d bludistich...\n', POCET);

% Pole pro ulozeni vysledku
bfs_delka   = zeros(1, POCET);
dfs_delka   = zeros(1, POCET);
bfs_kroky   = zeros(1, POCET);
dfs_kroky   = zeros(1, POCET);

for i = 1:POCET
    b = bludiste_sada{i};

    [cesta_bfs, kroky_bfs, ~] = bfs(b, START, CIL);
    [cesta_dfs, kroky_dfs, ~] = dfs(b, START, CIL);

    bfs_delka(i) = size(cesta_bfs, 1);  % pocet policek v ceste
    dfs_delka(i) = size(cesta_dfs, 1);
    bfs_kroky(i) = kroky_bfs;
    dfs_kroky(i) = kroky_dfs;
end

fprintf('Hotovo!\n\n');

%% =========================================================
%  CAST 3: Textove statistiky
% ==========================================================
fprintf('========================================\n');
fprintf('  STATISTIKY: BFS vs DFS (100 bludist)\n');
fprintf('========================================\n\n');

fprintf('--- Delka nalezene cesty (pocet policek) ---\n');
fprintf('          BFS         DFS\n');
fprintf('Prumer: %6.1f      %6.1f\n', mean(bfs_delka), mean(dfs_delka));
fprintf('Min:    %6d      %6d\n',   min(bfs_delka),  min(dfs_delka));
fprintf('Max:    %6d      %6d\n\n', max(bfs_delka),  max(dfs_delka));

fprintf('--- Pocet prozkoumanych uzlu (kroky algoritmu) ---\n');
fprintf('          BFS         DFS\n');
fprintf('Prumer: %6.1f      %6.1f\n', mean(bfs_kroky), mean(dfs_kroky));
fprintf('Min:    %6d      %6d\n',   min(bfs_kroky),  min(dfs_kroky));
fprintf('Max:    %6d      %6d\n\n', max(bfs_kroky),  max(dfs_kroky));

dfs_delsi = sum(dfs_delka > bfs_delka);
fprintf('DFS naslo delsi cestu nez BFS: %d / %d pripadu (%.1f %%)\n\n', ...
    dfs_delsi, POCET, 100*dfs_delsi/POCET);

%% =========================================================
%  CAST 4A: Sloupcovy graf pro prvnich 5 bludist
% ==========================================================
obr1 = figure('Visible', 'off', 'Position', [100 100 900 600]);

% Horni graf: delka cesty
subplot(2, 1, 1);
x = 1:5;
bar(x, [bfs_delka(1:5)', dfs_delka(1:5)']);
legend('BFS', 'DFS', 'Location', 'northwest');
title('Delka cesty - prvnich 5 bludist');
xlabel('Cislo bludiste');
ylabel('Pocet policek');
set(gca, 'XTick', x);
grid on;

% Dolni graf: pocet prozkoumanych uzlu
subplot(2, 1, 2);
bar(x, [bfs_kroky(1:5)', dfs_kroky(1:5)']);
legend('BFS', 'DFS', 'Location', 'northwest');
title('Pocet prozkoumanych uzlu - prvnich 5 bludist');
xlabel('Cislo bludiste');
ylabel('Pocet uzlu');
set(gca, 'XTick', x);
grid on;

saveas(obr1, 'vysledky/porovnani_5_bludist.png');
fprintf('Graf ulozen: vysledky/porovnani_5_bludist.png\n');

%% =========================================================
%  CAST 4B: Vizualizace jednoho bludiste - BFS vs DFS cesta
% ==========================================================
% Pouzijeme prvni bludiste ze sady
idx_viz = 1;
b_viz = bludiste_sada{idx_viz};

[cesta_bfs_viz, ~, nav_bfs] = bfs(b_viz, START, CIL);
[cesta_dfs_viz, ~, nav_dfs] = dfs(b_viz, START, CIL);

obr2 = figure('Visible', 'off', 'Position', [100 100 1100 520]);

% Pomocna funkce pro sestaveni RGB obrazu bludiste
%   Bily  = volno
%   Cerny = prekazka
%   Sedy  = prozkoumane uzly
%   Modry = nalezena cesta
%   Zeleny = start
%   Cerveny = cil
    function obraz = sestavObraz(bludiste, cesta, navstivene, n)
        obraz = ones(n, n, 3);  % zakladem je bila
        for rr = 1:n
            for cc = 1:n
                if bludiste(rr, cc) == 1
                    obraz(rr, cc, :) = [0.0, 0.0, 0.0];    % cerna - prekazka
                elseif navstivene(rr, cc)
                    obraz(rr, cc, :) = [0.85, 0.85, 0.85]; % seda - prozkoumano
                end
            end
        end
        % Zakresli cestu modrou barvou
        for k = 1:size(cesta, 1)
            obraz(cesta(k,1), cesta(k,2), :) = [0.2, 0.5, 1.0]; % modra
        end
        % Start = zelena, Cil = cervena (prekreslime na vrch)
        obraz(1,  1,  :) = [0.0, 0.8, 0.0]; % zelena
        obraz(n,  n,  :) = [1.0, 0.0, 0.0]; % cervena
    end

% Pomocna funkce: vykreslí bludiste s mrizkou presne zarovnanou na bunky
    function kresli_bludiste(ax, obraz, n, nadpis)
        % imagesc umisti pixely na souradnice 1..n
        imagesc(ax, obraz);
        axis(ax, 'equal', 'tight');

        % Ticky presne na stred kazde bunky (1, 2, ... n)
        set(ax, 'XTick', 1:n, 'YTick', 1:n);
        set(ax, 'XTickLabel', arrayfun(@num2str, 1:n, 'UniformOutput', false));
        set(ax, 'YTickLabel', arrayfun(@num2str, 1:n, 'UniformOutput', false));
        ax.XAxis.FontSize = 6;
        ax.YAxis.FontSize = 6;
        ax.XAxisLocation = 'top';   % cisla sloupcu zobraz nahore

        % ylabel normalne vlevo
        ylabel(ax, 'Radek (r)', 'FontSize', 9);

        % xlabel rucne dole jako text - xlabel() by ho jinak presunulo
        % nahore spolu s XAxisLocation='top'
        text(ax, (n+1)/2, n + 1.8, 'Sloupec (c)', ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 9, 'Units', 'data');

        % Rucne nakreslene mrizkovaci cary presne na hranach bunek
        % imagesc ma bunky od 0.5 do n+0.5, hranice jsou na 1.5, 2.5, ...
        hold(ax, 'on');
        for k = 1.5 : 1 : n - 0.5
            xline(ax, k, 'Color', [0.5 0.5 0.5], 'LineWidth', 0.4);  % svisle
            yline(ax, k, 'Color', [0.5 0.5 0.5], 'LineWidth', 0.4);  % vodorovne
        end
        hold(ax, 'off');

        title(ax, nadpis, 'FontSize', 11);
    end

% Levy panel: BFS
ax1 = subplot(1, 2, 1);
obraz_bfs = sestavObraz(b_viz, cesta_bfs_viz, nav_bfs, N);
kresli_bludiste(ax1, obraz_bfs, N, ...
    sprintf('BFS  |  Cesta: %d policek  |  Prozkoumano: %d uzlu', ...
    size(cesta_bfs_viz,1), bfs_kroky(idx_viz)));

% Pravy panel: DFS
ax2 = subplot(1, 2, 2);
obraz_dfs = sestavObraz(b_viz, cesta_dfs_viz, nav_dfs, N);
kresli_bludiste(ax2, obraz_dfs, N, ...
    sprintf('DFS  |  Cesta: %d policek  |  Prozkoumano: %d uzlu', ...
    size(cesta_dfs_viz,1), dfs_kroky(idx_viz)));

% Spolecny nadpis
sgtitle('Vizualizace bludiste c.1: BFS (vlevo) vs DFS (vpravo)', 'FontSize', 13);

saveas(obr2, 'vysledky/bludiste_bfs_vs_dfs.png');
fprintf('Vizualizace ulozena: vysledky/bludiste_bfs_vs_dfs.png\n\n');

fprintf('Skript dokoncen.\n');