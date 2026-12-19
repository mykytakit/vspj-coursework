% SROVNANI_VSECH - Souhrnny skript projektu
%
% PROC tento skript:
%   Zadani vyzaduje hlavni srovnavaci graf a tabulku, ktera by
%   vizualne zhustila vysledky vsech experimentu na jednom miste.
%   Slouzi take jako rychly check, ze vsechny experimenty produkuji
%   konzistentni vystupy.
%
% Predpoklad:
%   - Vsechny experimenty (baseline + e1-e4) byly spusteny a vytvorily
%     .mat soubory ve slozce vysledky/.
%   - Pokud nektery soubor chybi, skript hlasi co je potreba spustit.
%
% Vystupy:
%   - vysledky/grafy/srovnani_hlavni.png  -- HLAVNI souhrnny graf
%   - vysledky/tabulky/srovnani_vsech.txt -- HLAVNI souhrnna tabulka

clear; close all; clc;
addpath('pomocne_funkce');

%% Kontrola existence vstupnich dat
potrebne_mat = {'baseline.mat', 'e1_aktivace.mat', 'e2_architektura.mat', ...
                'e3_inicializace.mat', 'e4_learning_rate.mat'};
chyby = {};
for i = 1:length(potrebne_mat)
    cesta = fullfile('..', 'vysledky', potrebne_mat{i});
    if ~exist(cesta, 'file')
        chyby{end+1} = potrebne_mat{i};
    end
end
if ~isempty(chyby)
    fprintf('Chybi nasledujici .mat soubory:\n');
    for i = 1:length(chyby)
        fprintf('  - %s\n', chyby{i});
    end
    fprintf('\nNejprve spustte: baseline, experiment_01_aktivace, ...\n');
    return;
end

%% Nacti vsechna data
bd = load('../vysledky/baseline.mat');
d1 = load('../vysledky/e1_aktivace.mat');
d2 = load('../vysledky/e2_architektura.mat');
d3 = load('../vysledky/e3_inicializace.mat');
d4 = load('../vysledky/e4_learning_rate.mat');

%% Sestaveni hlavni tabulky
% Kazdy radek: experiment, varianta, % konv, median epoch, MSE, uspesnost

radky = {};

% Baseline
radky(end+1, :) = {'Baseline', '2-2-1 / sig / Xav / lr=1', ...
    100*mean(bd.konvergoval), median(bd.epochy(bd.konvergoval)), ...
    mean(bd.finalni_mse), mean(bd.uspesnosti)};

% E1
for v = 1:length(d1.aktivace_seznam)
    radky(end+1, :) = {'E1 aktivace', d1.aktivace_seznam{v}, ...
        d1.souhrn.pct_konvergence(v), d1.souhrn.median_epoch(v), ...
        d1.souhrn.mean_mse(v), d1.souhrn.mean_uspesnost(v)};
end

% E2
for v = 1:length(d2.neurony_seznam)
    radky(end+1, :) = {'E2 architektura', sprintf('2-%d-1', d2.neurony_seznam(v)), ...
        d2.souhrn.pct_konvergence(v), d2.souhrn.median_epoch(v), ...
        d2.souhrn.mean_mse(v), d2.souhrn.mean_uspesnost(v)};
end

% E3
for v = 1:length(d3.init_seznam)
    radky(end+1, :) = {'E3 inicializace', d3.init_seznam{v}, ...
        d3.souhrn.pct_konvergence(v), d3.souhrn.median_epoch(v), ...
        d3.souhrn.mean_mse(v), d3.souhrn.mean_uspesnost(v)};
end

% E4
for v = 1:length(d4.lr_seznam)
    radky(end+1, :) = {'E4 learning rate', sprintf('lr=%.2f', d4.lr_seznam(v)), ...
        d4.souhrn.pct_konvergence(v), d4.souhrn.median_epoch(v), ...
        d4.souhrn.mean_mse(v), d4.souhrn.mean_uspesnost(v)};
end

%% Hlavni souhrnna tabulka
fprintf('=== SOUHRN VSECH EXPERIMENTU ===\n\n');
fprintf('%-18s | %-25s | %7s | %12s | %10s | %10s\n', ...
    'Experiment', 'Varianta', '%konv', 'medianEpoch', 'meanMSE', 'uspesnost');
fprintf('%s\n', repmat('-', 1, 100));
for i = 1:size(radky, 1)
    fprintf('%-18s | %-25s | %6.1f%% | %12.0f | %10.4f | %8.2f/4\n', ...
        radky{i, 1}, radky{i, 2}, radky{i, 3}, radky{i, 4}, ...
        radky{i, 5}, radky{i, 6});
end

% Ulozeni do souboru
fid = fopen('../vysledky/tabulky/srovnani_vsech.txt', 'w');
fprintf(fid, 'SOUHRN VSECH EXPERIMENTU PROJEKTU\n');
fprintf(fid, '======================================\n\n');
fprintf(fid, '%-18s | %-25s | %7s | %12s | %10s | %10s\n', ...
    'Experiment', 'Varianta', '%konv', 'medianEpoch', 'meanMSE', 'uspesnost');
fprintf(fid, '%s\n', repmat('-', 1, 100));
for i = 1:size(radky, 1)
    fprintf(fid, '%-18s | %-25s | %6.1f%% | %12.0f | %10.4f | %8.2f/4\n', ...
        radky{i, 1}, radky{i, 2}, radky{i, 3}, radky{i, 4}, ...
        radky{i, 5}, radky{i, 6});
end
fclose(fid);

%% HLAVNI GRAF: bar chart % konvergence pres vsechny varianty
% Tento graf je centralni vystup projektu -- jednim pohledem ukazuje,
% ktere konfigurace XOR site uspeji a ktere selzou.

figure('Visible', 'off', 'Position', [50 50 1400 700]);

% Konstruktor dat
popisky_pl = {};
hodnoty    = [];
skupiny    = [];

% Baseline
popisky_pl{end+1} = 'Baseline';
hodnoty(end+1)    = 100*mean(bd.konvergoval);
skupiny(end+1)    = 1;

% E1
for v = 1:length(d1.aktivace_seznam)
    popisky_pl{end+1} = d1.aktivace_seznam{v};
    hodnoty(end+1)    = d1.souhrn.pct_konvergence(v);
    skupiny(end+1)    = 2;
end

% E2
for v = 1:length(d2.neurony_seznam)
    popisky_pl{end+1} = sprintf('2-%d-1', d2.neurony_seznam(v));
    hodnoty(end+1)    = d2.souhrn.pct_konvergence(v);
    skupiny(end+1)    = 3;
end

% E3
popisky_init = {'nula', 'U(-0.5,0.5)', 'Xavier', 'He'};
for v = 1:length(d3.init_seznam)
    popisky_pl{end+1} = popisky_init{v};
    hodnoty(end+1)    = d3.souhrn.pct_konvergence(v);
    skupiny(end+1)    = 4;
end

% E4
for v = 1:length(d4.lr_seznam)
    popisky_pl{end+1} = sprintf('lr=%.2f', d4.lr_seznam(v));
    hodnoty(end+1)    = d4.souhrn.pct_konvergence(v);
    skupiny(end+1)    = 5;
end

% Barvy podle skupin
barvy_skup = {[0.4 0.4 0.4], [0.0 0.45 0.74], [0.85 0.33 0.10], ...
              [0.47 0.67 0.19], [0.49 0.18 0.56]};
nazvy_skup = {'Baseline', 'E1: Aktivace', 'E2: Architektura', ...
              'E3: Inicializace', 'E4: Learning rate'};

hold on;
b_handles = zeros(1, 5);
for s = 1:5
    idx = skupiny == s;
    b_handles(s) = bar(find(idx), hodnoty(idx), 0.7, ...
        'FaceColor', barvy_skup{s}, 'EdgeColor', barvy_skup{s} * 0.6, ...
        'LineWidth', 1.2);
end

% Hodnoty nad sloupci
for i = 1:length(hodnoty)
    if hodnoty(i) > 0
        text(i, hodnoty(i) + 3, sprintf('%.0f', hodnoty(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
    else
        text(i, 3, '0', 'HorizontalAlignment', 'center', ...
            'FontSize', 8, 'FontWeight', 'bold');
    end
end

set(gca, 'XTick', 1:length(popisky_pl), 'XTickLabel', popisky_pl, ...
    'FontSize', 9);
% Rotace popisku
try
    xtickangle(40);
catch
    % Starsi MATLAB / Octave -- ponechame bez rotace
end

xlabel('Konfigurace', 'FontSize', 11);
ylabel('Konvergence [%]', 'FontSize', 11);
title('Souhrn vsech experimentu: uspesnost konvergence XOR (30 behu na variantu)', ...
    'FontSize', 13);
legend(b_handles, nazvy_skup, 'Location', 'eastoutside');
ylim([0 110]);
grid on;
set(gca, 'GridAlpha', 0.3);

saveas(gcf, '../vysledky/grafy/srovnani_hlavni.png');
close;

%% Druhy graf: nejlepsi vs nejhorsi konfigurace v kazdem experimentu
figure('Visible', 'off', 'Position', [50 50 900 500]);

% Vyber nejlepsi a nejhorsi pro kazdy experiment (E1-E4)
exp_nazvy = {'E1 aktivace', 'E2 architektura', 'E3 inicializace', 'E4 learning rate'};
nej_konv  = zeros(4, 2);   % [nejhorsi nejlepsi]
nej_pop   = cell(4, 2);

% E1
[mn, im] = min(d1.souhrn.pct_konvergence);  [mx, ix] = max(d1.souhrn.pct_konvergence);
nej_konv(1,:) = [mn, mx];  nej_pop{1,1} = d1.aktivace_seznam{im};  nej_pop{1,2} = d1.aktivace_seznam{ix};

% E2
[mn, im] = min(d2.souhrn.pct_konvergence);  [mx, ix] = max(d2.souhrn.pct_konvergence);
nej_konv(2,:) = [mn, mx];
nej_pop{2,1} = sprintf('2-%d-1', d2.neurony_seznam(im));
nej_pop{2,2} = sprintf('2-%d-1', d2.neurony_seznam(ix));

% E3
[mn, im] = min(d3.souhrn.pct_konvergence);  [mx, ix] = max(d3.souhrn.pct_konvergence);
nej_konv(3,:) = [mn, mx];
nej_pop{3,1} = d3.init_seznam{im};  nej_pop{3,2} = d3.init_seznam{ix};

% E4
[mn, im] = min(d4.souhrn.pct_konvergence);  [mx, ix] = max(d4.souhrn.pct_konvergence);
nej_konv(4,:) = [mn, mx];
nej_pop{4,1} = sprintf('lr=%.2f', d4.lr_seznam(im));
nej_pop{4,2} = sprintf('lr=%.2f', d4.lr_seznam(ix));

x = 1:4;
sirka = 0.35;
hold on;
b1 = bar(x - sirka/2, nej_konv(:,1), sirka, ...
    'FaceColor', [0.85 0.33 0.10], 'EdgeColor', [0.5 0.15 0.05], 'LineWidth', 1.3);
b2 = bar(x + sirka/2, nej_konv(:,2), sirka, ...
    'FaceColor', [0.4 0.7 0.4], 'EdgeColor', [0.2 0.5 0.2], 'LineWidth', 1.3);

% Popisky variant pod sloupci
for i = 1:4
    text(x(i) - sirka/2, nej_konv(i,1) + 3, ...
        sprintf('%s\n%.0f%%', nej_pop{i,1}, nej_konv(i,1)), ...
        'HorizontalAlignment', 'center', 'FontSize', 8);
    text(x(i) + sirka/2, nej_konv(i,2) + 3, ...
        sprintf('%s\n%.0f%%', nej_pop{i,2}, nej_konv(i,2)), ...
        'HorizontalAlignment', 'center', 'FontSize', 8);
end

set(gca, 'XTick', x, 'XTickLabel', exp_nazvy);
xlabel('Experiment');
ylabel('Konvergence [%]');
title('Souhrn: nejhorsi vs nejlepsi konfigurace v kazdem experimentu');
legend([b1 b2], {'Nejhorsi varianta', 'Nejlepsi varianta'}, 'Location', 'southeast');
ylim([0 120]);
grid on;
saveas(gcf, '../vysledky/grafy/srovnani_nej.png');
close;

%% Vystupni hlaseni
fprintf('\nUlozeno:\n');
fprintf('  vysledky/grafy/srovnani_hlavni.png  (HLAVNI graf projektu)\n');
fprintf('  vysledky/grafy/srovnani_nej.png\n');
fprintf('  vysledky/tabulky/srovnani_vsech.txt (HLAVNI tabulka projektu)\n');

%% Vyhodnoceni nejlepsi konfigurace
fprintf('\n=== ZAVERY ===\n');
[~, best_idx] = max(hodnoty);
fprintf('Nejvyssi konvergence (%.1f %%): %s\n', hodnoty(best_idx), popisky_pl{best_idx});
fprintf('Doporucena finalni konfigurace pro XOR: 2-4-1, sigmoid, Xavier, lr v rozmezi 1.0--10.0\n');
fprintf('Klicova zjisteni:\n');
fprintf('  - 1 neuron NIKDY nevyresi XOR (E2)\n');
fprintf('  - Nulova inicializace NIKDY nefunguje (E3, kvuli symetrii)\n');
fprintf('  - Prahova aktivace NIKDY nekonverguje (E1, nulova derivace)\n');
fprintf('  - Maly lr (0.01, 0.1) NESTACI v 10000 epochach (E4)\n');
fprintf('  - 4+ skryte neurony zajisti 100%% konvergence (E2)\n');
