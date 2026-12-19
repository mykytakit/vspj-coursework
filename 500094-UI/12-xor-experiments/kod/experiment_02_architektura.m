% EXPERIMENT_02_ARCHITEKTURA - Vliv poctu skrytych neuronu na XOR
%
% HYPOTEZA (sepsana pred spustenim):
%   H2a: Sit s 1 skrytym neuronem NEMUZE vyresit XOR. Geometricky:
%        1 neuron deli prostor jednou primkou, XOR vyzaduje dve.
%   H2b: Sit s 2 neurony je teoreticky postacujici (Minsky-Papert),
%        prakticky vsak casto selze kvuli lokalnim minimum.
%   H2c: Site se 4 nebo 8 neurony dosahnou uspesnosti >= 95 % --
%        redundance neuronu poskytuje vice cest k spravnemu reseni.
%   H2d: Cas poroste s poctem neuronu PODLINEARNE (vektorizace),
%        ale pocet epoch do konvergence klesne.
%
% PROVEDENI:
%   - 30 behu (seed 1..30) na kazdou velikost skryte vrstvy
%   - architektury 2-1-1, 2-2-1, 2-4-1, 2-8-1
%   - sigmoid, init Xavier, lr 1.0, max 10000 epoch
%
% VYSTUPY:
%   - konzole: tabulka pres 4 velikosti
%   - graf:    vysledky/grafy/e2_uspesnost.png  (bar chart)
%              vysledky/grafy/e2_epochy.png      (boxplot)
%              vysledky/grafy/e2_cas.png         (skalovani casu)
%   - data:    vysledky/e2_architektura.mat

clear; close all; clc;
addpath('pomocne_funkce');

%% Konfigurace experimentu
neurony_seznam = [1, 2, 4, 8];
pocet_behu     = 30;

cfg_zaklad = struct();
cfg_zaklad.aktivace        = 'sigmoid';
cfg_zaklad.aktivace_vystup = 'sigmoid';
cfg_zaklad.init            = 'xavier';
cfg_zaklad.lr              = 1.0;
cfg_zaklad.max_epoch       = 10000;
cfg_zaklad.cil_chyba       = 0.01;

%% Akumulator
n_var = length(neurony_seznam);
souhrn = struct();
souhrn.n_skryta          = neurony_seznam(:);
souhrn.pct_konvergence   = nan(n_var, 1);
souhrn.median_epoch      = nan(n_var, 1);
souhrn.std_epoch         = nan(n_var, 1);
souhrn.mean_mse          = nan(n_var, 1);
souhrn.std_mse           = nan(n_var, 1);
souhrn.mean_uspesnost    = nan(n_var, 1);
souhrn.mean_cas          = nan(n_var, 1);
souhrn.std_cas           = nan(n_var, 1);

detail = cell(n_var, 1);

%% Hlavni smycka
fprintf('=== E2: POCET SKRYTYCH NEURONU ===\n');
fprintf('Behu na variantu: %d, sigmoid + Xavier + lr = %.2f\n\n', ...
    pocet_behu, cfg_zaklad.lr);

for v = 1:n_var
    H = neurony_seznam(v);
    fprintf('--- Architektura 2-%d-1 ---\n', H);

    epochy      = nan(pocet_behu, 1);
    finalni_mse = nan(pocet_behu, 1);
    uspesnosti  = nan(pocet_behu, 1);
    casy        = nan(pocet_behu, 1);
    konvergoval = false(pocet_behu, 1);
    historie    = cell(pocet_behu, 1);

    for k = 1:pocet_behu
        cfg = cfg_zaklad;
        cfg.n_skryta = H;
        cfg.seed     = k;

        vr = trenuj_sit(cfg);

        epochy(k)      = vr.epocha_konvergence;
        finalni_mse(k) = vr.finalni_mse;
        uspesnosti(k)  = vr.uspesnost;
        casy(k)        = vr.cas;
        konvergoval(k) = vr.konvergoval;
        historie{k}    = vr.mse_historie;
    end

    pct_konv = 100 * mean(konvergoval);
    if any(konvergoval)
        med_ep = median(epochy(konvergoval));
        std_ep = std(epochy(konvergoval));
    else
        med_ep = NaN;  std_ep = NaN;
    end

    fprintf('  Konvergence:  %d/%d (%.1f %%)\n', sum(konvergoval), pocet_behu, pct_konv);
    fprintf('  Median epoch: %.0f (std %.0f)\n', med_ep, std_ep);
    fprintf('  Finalni MSE:  %.4f +- %.4f\n', mean(finalni_mse), std(finalni_mse));
    fprintf('  Uspesnost:    %.2f / 4\n', mean(uspesnosti));
    fprintf('  Cas:          %.2f +- %.2f s\n\n', mean(casy), std(casy));

    souhrn.pct_konvergence(v) = pct_konv;
    souhrn.median_epoch(v)    = med_ep;
    souhrn.std_epoch(v)       = std_ep;
    souhrn.mean_mse(v)        = mean(finalni_mse);
    souhrn.std_mse(v)         = std(finalni_mse);
    souhrn.mean_uspesnost(v)  = mean(uspesnosti);
    souhrn.mean_cas(v)        = mean(casy);
    souhrn.std_cas(v)         = std(casy);

    detail{v} = struct('epochy', epochy, 'finalni_mse', finalni_mse, ...
        'uspesnosti', uspesnosti, 'casy', casy, ...
        'konvergoval', konvergoval, 'historie', {historie});
end

%% Ulozeni
if ~exist('../vysledky', 'dir'); mkdir('../vysledky'); end
save('../vysledky/e2_architektura.mat', 'souhrn', 'detail', 'cfg_zaklad', 'neurony_seznam');

%% Graf 1: bar chart uspesnosti konvergence
if ~exist('../vysledky/grafy', 'dir'); mkdir('../vysledky/grafy'); end

figure('Visible', 'off', 'Position', [100 100 800 500]);
bar(1:n_var, souhrn.pct_konvergence, 0.6, 'FaceColor', [0.2 0.5 0.8]);
set(gca, 'XTick', 1:n_var, 'XTickLabel', ...
    arrayfun(@(x) sprintf('2-%d-1', x), neurony_seznam, 'UniformOutput', false));
xlabel('Architektura site');
ylabel('Konvergence [%]');
title('E2: Uspesnost konvergence pro ruzne pocty skrytych neuronu');
ylim([0 105]);
grid on;
% Hodnoty nad sloupci
for v = 1:n_var
    text(v, souhrn.pct_konvergence(v) + 3, ...
        sprintf('%.1f %%', souhrn.pct_konvergence(v)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
saveas(gcf, '../vysledky/grafy/e2_uspesnost.png');
close;

%% Graf 2: boxplot epoch
figure('Visible', 'off', 'Position', [100 100 800 500]);
hold on;
barvy = {[0.85 0.33 0.10], [0.00 0.45 0.74], [0.47 0.67 0.19], [0.49 0.18 0.56]};

for v = 1:n_var
    ep = detail{v}.epochy(detail{v}.konvergoval);
    if isempty(ep); continue; end
    q = quantile(ep, [0.25 0.5 0.75]);
    mn = min(ep); mx = max(ep);
    fc = 1 - 0.3 * (1 - barvy{v});
    rectangle('Position', [v-0.3, q(1), 0.6, q(3)-q(1)], ...
        'EdgeColor', barvy{v}, 'LineWidth', 1.5, 'FaceColor', fc);
    plot([v-0.3 v+0.3], [q(2) q(2)], 'Color', barvy{v}, 'LineWidth', 2.5);
    plot([v v], [mn q(1)], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v v], [q(3) mx], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v-0.1 v+0.1], [mn mn], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v-0.1 v+0.1], [mx mx], 'Color', barvy{v}, 'LineWidth', 1);
    plot(v + 0.05*randn(size(ep)), ep, 'o', 'MarkerSize', 4, ...
        'MarkerEdgeColor', barvy{v}, 'MarkerFaceColor', 'w');
end
set(gca, 'XTick', 1:n_var, 'XTickLabel', ...
    arrayfun(@(x) sprintf('2-%d-1', x), neurony_seznam, 'UniformOutput', false));
xlim([0.4 n_var+0.6]);
xlabel('Architektura site');
ylabel('Epocha konvergence');
title('E2: Rozptyl epoch do konvergence (jen konvergovane behy)');
grid on;
saveas(gcf, '../vysledky/grafy/e2_epochy.png');
close;

%% Graf 3: skalovani casu
figure('Visible', 'off', 'Position', [100 100 800 500]);
% Manualni errorbar (Octave je v errorbar pricky na typy)
x = double(neurony_seznam(:));
y = double(souhrn.mean_cas);
e = double(souhrn.std_cas);
hold on;
plot(x, y, 'o-', 'LineWidth', 1.8, 'MarkerSize', 8, ...
    'MarkerFaceColor', [0.2 0.5 0.8], 'Color', [0.2 0.5 0.8]);
% Svisle chybove cary
for i = 1:length(x)
    plot([x(i) x(i)], [y(i)-e(i) y(i)+e(i)], 'Color', [0.2 0.5 0.8], 'LineWidth', 1.2);
    plot([x(i)-0.15 x(i)+0.15], [y(i)-e(i) y(i)-e(i)], 'Color', [0.2 0.5 0.8], 'LineWidth', 1.2);
    plot([x(i)-0.15 x(i)+0.15], [y(i)+e(i) y(i)+e(i)], 'Color', [0.2 0.5 0.8], 'LineWidth', 1.2);
end
xlabel('Pocet skrytych neuronu');
ylabel('Cas trenovani [s]');
title('E2: Skalovani casu s velikosti site');
grid on;
set(gca, 'XTick', neurony_seznam);
saveas(gcf, '../vysledky/grafy/e2_cas.png');
close;

%% Souhrnna tabulka do TXT
fid = fopen('../vysledky/tabulky/e2_souhrn.txt', 'w');
fprintf(fid, 'E2: Pocet skrytych neuronu -- souhrn pres 30 behu\n');
fprintf(fid, '==================================================\n\n');
fprintf(fid, '%-12s | %7s | %12s | %10s | %10s | %8s\n', ...
    'Architektura', '%konv', 'medianEpoch', 'meanMSE', 'uspesnost', 'cas[s]');
fprintf(fid, '%s\n', repmat('-', 1, 78));
for v = 1:n_var
    fprintf(fid, '2-%d-1%-7s | %6.1f%% | %12.0f | %10.4f | %8.2f/4 | %7.2f\n', ...
        neurony_seznam(v), '', souhrn.pct_konvergence(v), souhrn.median_epoch(v), ...
        souhrn.mean_mse(v), souhrn.mean_uspesnost(v), souhrn.mean_cas(v));
end
fclose(fid);

fprintf('Ulozeno:\n');
fprintf('  vysledky/e2_architektura.mat\n');
fprintf('  vysledky/grafy/e2_uspesnost.png\n');
fprintf('  vysledky/grafy/e2_epochy.png\n');
fprintf('  vysledky/grafy/e2_cas.png\n');
fprintf('  vysledky/tabulky/e2_souhrn.txt\n');
