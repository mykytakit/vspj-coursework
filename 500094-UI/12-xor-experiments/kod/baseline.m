% BASELINE - Referencni reseni XOR site (2-2-1, sigmoid, Xavier, lr = 0.1)
%
% PROC tento skript:
%   Stanovuje vychozi konfiguraci, vuci ktere se v experimentech E1-E4
%   srovnavaji ostatni varianty. Bez baseline nelze vyhodnotit, zda
%   experimenty neco vylepsily.
%
% Zaznamenavame: epochu konvergence, finalni MSE, uspesnost, cas.
% Vystupy:
%   - konzole: souhrnna tabulka pres pocet_behu inicializaci
%   - graf:    vysledky/grafy/baseline_konvergence.png
%   - data:    vysledky/baseline.mat

clear; close all; clc;
addpath('pomocne_funkce');

%% Konfigurace baseline
cfg = struct();
cfg.aktivace        = 'sigmoid';
cfg.aktivace_vystup = 'sigmoid';
cfg.n_skryta        = 2;
cfg.init            = 'xavier';
cfg.lr              = 1.0;        % stejne jako v puvodni implementaci -- pro sigmoid + XOR potreba vyssi LR
cfg.max_epoch       = 20000;
cfg.cil_chyba       = 0.01;

pocet_behu = 30;   % min. 10 dle zadani, volime 30 pro lepsi std

%% Akumulatory
epochy      = nan(pocet_behu, 1);
finalni_mse = nan(pocet_behu, 1);
uspesnosti  = nan(pocet_behu, 1);
casy        = nan(pocet_behu, 1);
konvergoval = false(pocet_behu, 1);
historie    = cell(pocet_behu, 1);

%% Smycka pres seedy
fprintf('=== BASELINE: XOR, 2-2-1, sigmoid, Xavier, lr = %.2f ===\n', cfg.lr);
fprintf('Pocet behu: %d\n\n', pocet_behu);

for k = 1:pocet_behu
    cfg.seed = k;   % seed 1..pocet_behu
    v = trenuj_sit(cfg);

    epochy(k)      = v.epocha_konvergence;
    finalni_mse(k) = v.finalni_mse;
    uspesnosti(k)  = v.uspesnost;
    casy(k)        = v.cas;
    konvergoval(k) = v.konvergoval;
    historie{k}    = v.mse_historie;
end

%% Souhrn
pct_konv = 100 * mean(konvergoval);
fprintf('Konvergence: %d / %d behu (%.1f %%)\n', sum(konvergoval), pocet_behu, pct_konv);

% Pro statistiky beru jen konvergovane behy (ostatni maji Inf epochu)
if any(konvergoval)
    fprintf('Epocha konvergence: %.0f +- %.0f (median %.0f)\n', ...
        mean(epochy(konvergoval)), std(epochy(konvergoval)), ...
        median(epochy(konvergoval)));
end
fprintf('Finalni MSE:        %.4f +- %.4f\n', mean(finalni_mse), std(finalni_mse));
fprintf('Uspesnost klasifikace: %.2f / 4   (prumer pres behy)\n', mean(uspesnosti));
fprintf('Cas trenovani:      %.3f +- %.3f s\n', mean(casy), std(casy));

%% Ulozeni dat
if ~exist('../vysledky', 'dir')
    mkdir('../vysledky');
end
save('../vysledky/baseline.mat', 'cfg', 'epochy', 'finalni_mse', ...
     'uspesnosti', 'casy', 'konvergoval', 'historie');

%% Graf konvergence (kazdy beh jako tenka cara, prumer tucne)
if ~exist('../vysledky/grafy', 'dir')
    mkdir('../vysledky/grafy');
end

figure('Visible', 'off', 'Position', [100 100 800 500]);
hold on;
max_ep = max(cellfun(@length, historie));
matice_h = nan(pocet_behu, max_ep);
for k = 1:pocet_behu
    n = length(historie{k});
    matice_h(k, 1:n) = historie{k};
    plot(1:n, historie{k}, 'Color', [0.7 0.7 0.85], 'LineWidth', 0.8);
end
% Prumer pres epochy. Behy, ktere skoncily drive (konvergencni stop),
% maji NaN -- v prumeru je IGNORUJEME. Tim grafe nevznikaji schody.
prumer = nan(1, max_ep);
pocet  = nan(1, max_ep);
for j = 1:max_ep
    sloupec = matice_h(:, j);
    sloupec = sloupec(~isnan(sloupec));
    if ~isempty(sloupec)
        prumer(j) = mean(sloupec);
        pocet(j)  = length(sloupec);
    end
end
% Zobrazujeme prumer jen tam, kde mame data alespon z poloviny behu --
% jinak prumer skace dle outlieru.
prumer(pocet < pocet_behu/2) = NaN;
plot(1:max_ep, prumer, 'b-', 'LineWidth', 2.5, 'DisplayName', 'Prumer');
% Cilova chyba jako vodorovna cara (portable pres MATLAB i Octave)
xl = xlim;
plot(xl, [cfg.cil_chyba, cfg.cil_chyba], 'r--', 'LineWidth', 1.5, ...
     'DisplayName', sprintf('Cilova chyba %.2f', cfg.cil_chyba));

xlabel('Epocha');
ylabel('MSE');
title(sprintf('Baseline: konvergence XOR site (%d behu)', pocet_behu));
grid on;
set(gca, 'YScale', 'log');
legend('Location', 'northeast');
saveas(gcf, '../vysledky/grafy/baseline_konvergence.png');
close;

fprintf('\nUlozeno: vysledky/baseline.mat, vysledky/grafy/baseline_konvergence.png\n');
