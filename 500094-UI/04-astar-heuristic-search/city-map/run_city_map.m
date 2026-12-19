% RUN_CITY_MAP Porovnani Dijkstra vs Greedy vs A* na mape mest
% Mapa: Alpov -> Hradec

clear; clc;

% Nacteni mapy
mapa_mest;
% Promenne: mesta, matice_vzdalenosti, letecke_vzdalenosti, start, cil

% -------------------------------------------------------
% Spusteni algoritmu
[cesta_d, delka_d, nav_d] = dijkstra(matice_vzdalenosti, letecke_vzdalenosti, start, cil);
[cesta_g, delka_g, nav_g] = greedy_search(matice_vzdalenosti, letecke_vzdalenosti, start, cil);
[cesta_a, delka_a, nav_a] = astar_mapa(matice_vzdalenosti, letecke_vzdalenosti, start, cil);

% -------------------------------------------------------
% Vypis tabulky
fprintf('=== Porovnani algoritmu: %s -> %s ===\n\n', mesta{start}, mesta{cil});
fprintf('%-10s | %-40s | %8s | %12s\n', 'Algoritmus', 'Cesta', 'Delka', 'Navstiveno');
fprintf('%s\n', repmat('-', 1, 80));

for algo = 1:3
    switch algo
        case 1; nazev='Dijkstra'; cesta=cesta_d; delka=delka_d; nav=nav_d;
        case 2; nazev='Greedy';   cesta=cesta_g; delka=delka_g; nav=nav_g;
        case 3; nazev='A*';       cesta=cesta_a; delka=delka_a; nav=nav_a;
    end
    if isempty(cesta)
        cesta_str = '(nenalezena)';
    else
        cesta_str = strjoin(mesta(cesta), ' -> ');
    end
    fprintf('%-10s | %-40s | %6.0f km | %8d mest\n', nazev, cesta_str, delka, nav);
end

% -------------------------------------------------------
% Odpovedi na otazky
fprintf('\n=== Odpovedi na otazky ===\n');
[~, nejkratsi_idx] = min([delka_d, delka_g, delka_a]);
alg_nazvy = {'Dijkstra', 'Greedy', 'A*'};
fprintf('1) Nejkratsi cestu nasel: %s (%d km)\n', alg_nazvy{nejkratsi_idx}, min([delka_d, delka_g, delka_a]));
[~, nejmen_idx] = min([nav_d, nav_g, nav_a]);
fprintf('2) Nejmene uzlu navstivil: %s (%d mest)\n', alg_nazvy{nejmen_idx}, min([nav_d, nav_g, nav_a]));
if delka_g == delka_d
    fprintf('3) Greedy NASEL optimalni cestu (shoda s Dijkstrou = %d km)\n', delka_d);
else
    fprintf('3) Greedy NENASEL optimalni cestu (%d km vs optimum %d km)\n', delka_g, delka_d);
    fprintf('   Duvod: Greedy ignoruje g(n) a ridi se jen h(n), muze vybrat suboptimalni smer.\n');
end

% -------------------------------------------------------
% VIZUALIZACE MAPY
mkdir('vysledky');

% Souradnice mest pro vizualizaci
pos = [0.05, 0.50;  % 1 Alpov
       0.35, 0.85;  % 2 Borkov
       0.60, 0.85;  % 3 Dolany
       0.80, 0.85;  % 4 Grunov
       0.95, 0.50;  % 5 Hradec
       0.80, 0.15;  % 6 Filipov
       0.60, 0.15;  % 7 Edlov
       0.35, 0.15]; % 8 Cedrov

barvy_alg  = {[0.1 0.6 1.0], [1.0 0.5 0.1], [0.1 0.8 0.3]};
cesty_all  = {cesta_d, cesta_g, cesta_a};
nazvy_alg  = {'Dijkstra', 'Greedy', 'A*'};
delky_alg  = [delka_d, delka_g, delka_a];
nav_alg    = [nav_d, nav_g, nav_a];
lw_alg     = [4.0, 3.0, 2.0];
offset_alg = [0.010, 0.0, -0.010];

figure('Position', [100 100 1050 600]);
ax = axes('Position', [0.03 0.05 0.62 0.90]);
hold(ax, 'on'); axis(ax, 'off');
title(ax, sprintf('Mapa mest – porovnani Dijkstra / Greedy / A*\n%s → %s', ...
    mesta{start}, mesta{cil}), 'FontSize', 13, 'FontWeight', 'bold');

n = size(matice_vzdalenosti, 1);

% Nakresli vsechny silnice (sede) - BEZ pridani do legendy
for i = 1:n
    for j = i+1:n
        if matice_vzdalenosti(i,j) > 0
            plot(ax, [pos(i,1), pos(j,1)], [pos(i,2), pos(j,2)], ...
                '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 1.8, ...
                'HandleVisibility', 'off');
            mx = (pos(i,1)+pos(j,1))/2;
            my = (pos(i,2)+pos(j,2))/2;
            text(ax, mx, my, sprintf('%d', matice_vzdalenosti(i,j)), ...
                'FontSize', 8, 'HorizontalAlignment', 'center', ...
                'BackgroundColor', 'white', 'Color', [0.3 0.3 0.3]);
        end
    end
end

% Nakresli cesty algoritmu - HandleVisibility 'on' pouze pro prvni segment
for a = 1:3
    c = cesty_all{a};
    if isempty(c); continue; end
    for k = 1:length(c)-1
        i = c(k); j = c(k+1);
        xd = [pos(i,1), pos(j,1)];
        yd = [pos(i,2)+offset_alg(a), pos(j,2)+offset_alg(a)];
        if k == 1
            % Pouze prvni segment se zobrazi v legende
            if isempty(c)
                lbl = sprintf('%s: nenalezena', nazvy_alg{a});
            else
                lbl = sprintf('%s: %d km, %d mest', nazvy_alg{a}, delky_alg(a), nav_alg(a));
            end
            plot(ax, xd, yd, '-', 'Color', barvy_alg{a}, 'LineWidth', lw_alg(a), ...
                'DisplayName', lbl);
        else
            plot(ax, xd, yd, '-', 'Color', barvy_alg{a}, 'LineWidth', lw_alg(a), ...
                'HandleVisibility', 'off');
        end
    end
end

% Nakresli uzly - HandleVisibility 'off' aby nespamovaly legendu
for i = 1:n
    if i == start
        fc = [0.2 0.78 0.2]; ec = [0.05 0.4 0.05]; sz = 22;
    elseif i == cil
        fc = [0.9 0.2 0.2];  ec = [0.5 0.05 0.05]; sz = 22;
    else
        fc = [0.53 0.73 0.95]; ec = [0.1 0.35 0.65]; sz = 18;
    end
    plot(ax, pos(i,1), pos(i,2), 'o', ...
        'MarkerSize', sz, 'MarkerFaceColor', fc, 'MarkerEdgeColor', ec, ...
        'LineWidth', 1.8, 'HandleVisibility', 'off');
    text(ax, pos(i,1), pos(i,2), mesta{i}, ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
        'FontSize', 9, 'FontWeight', 'bold', 'Color', [0.05 0.05 0.05]);
    text(ax, pos(i,1), pos(i,2)-0.085, sprintf('h=%d', letecke_vzdalenosti(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', [0.35 0.35 0.35]);
end

xlim(ax, [0.0 1.0]); ylim(ax, [0.0 1.05]);

% Legenda - jen algoritmy, zadne "data1, data2..."
legend(ax, 'Location', 'southeast', 'FontSize', 10, 'Box', 'on');

saveas(gcf, 'vysledky/mapa_porovnani.png');
fprintf('\nGraf ulozen: vysledky/mapa_porovnani.png\n');
fprintf('Dokonceno.\n');
