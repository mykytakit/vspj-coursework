% EXPERIMENT_03_INICIALIZACE - Vliv strategie inicializace vah
%
% HYPOTEZA (sepsana pred spustenim):
%   H3a: Nulova inicializace selze ve 100 % pripadu. Pri vsech vahach
%        = 0 maji vsechny skryte neurony stejny gradient -> updatuji se
%        identicky -> sit degraduje na 1 neuron (viz H2a, 0 % uspesnost).
%   H3b: Xavier vyhraje pro sigmoid (na to byl navrzen) -- vyssi %
%        konvergence a stabilnejsi median epoch nez ostatni.
%   H3c: He bude horsi nez Xavier pro sigmoid -- He skaluje pro ReLU
%        (vetsi variance), coz pro sigmoid znamena saturaci.
%   H3d: Mala nahodna U(-0.5, 0.5) bude fungovat, ale s vyssi varianci
%        nez Xavier -- nema teoreticke skalovani.
%
% PROVEDENI:
%   - 30 behu (seed 1..30) na kazdou strategii
%   - architektura 2-2-1, sigmoid, lr 1.0, max 10000 epoch
%   - architektura 2-2-1 zamerne (pri 2-4-1 vse skoro fungovalo)
%
% VYSTUPY:
%   - konzole: tabulka pres 4 strategie
%   - graf:    vysledky/grafy/e3_uspesnost.png  (bar chart)
%              vysledky/grafy/e3_konvergence.png (krivky)
%   - data:    vysledky/e3_inicializace.mat

clear; close all; clc;
addpath('pomocne_funkce');

%% Konfigurace
init_seznam = {'nulova', 'mala_nahodna', 'xavier', 'he'};
pocet_behu  = 30;

cfg_zaklad = struct();
cfg_zaklad.aktivace        = 'sigmoid';
cfg_zaklad.aktivace_vystup = 'sigmoid';
cfg_zaklad.n_skryta        = 2;
cfg_zaklad.lr              = 1.0;
cfg_zaklad.max_epoch       = 10000;
cfg_zaklad.cil_chyba       = 0.01;

%% Akumulator
n_var = length(init_seznam);
souhrn = struct();
souhrn.strategie       = init_seznam(:);
souhrn.pct_konvergence = nan(n_var, 1);
souhrn.median_epoch    = nan(n_var, 1);
souhrn.std_epoch       = nan(n_var, 1);
souhrn.mean_mse        = nan(n_var, 1);
souhrn.std_mse         = nan(n_var, 1);
souhrn.mean_uspesnost  = nan(n_var, 1);
souhrn.mean_cas        = nan(n_var, 1);

detail = cell(n_var, 1);

%% Hlavni smycka
fprintf('=== E3: STRATEGIE INICIALIZACE VAH ===\n');
fprintf('Behu na variantu: %d, 2-2-1, sigmoid, lr = %.2f\n\n', ...
    pocet_behu, cfg_zaklad.lr);

for v = 1:n_var
    nazev = init_seznam{v};
    fprintf('--- Strategie: %s ---\n', nazev);

    epochy      = nan(pocet_behu, 1);
    finalni_mse = nan(pocet_behu, 1);
    uspesnosti  = nan(pocet_behu, 1);
    casy        = nan(pocet_behu, 1);
    konvergoval = false(pocet_behu, 1);
    historie    = cell(pocet_behu, 1);

    for k = 1:pocet_behu
        cfg = cfg_zaklad;
        cfg.init = nazev;
        cfg.seed = k;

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

    detail{v} = struct('epochy', epochy, 'finalni_mse', finalni_mse, ...
        'uspesnosti', uspesnosti, 'casy', casy, ...
        'konvergoval', konvergoval, 'historie', {historie});
end

%% Ulozeni
if ~exist('../vysledky', 'dir'); mkdir('../vysledky'); end
save('../vysledky/e3_inicializace.mat', 'souhrn', 'detail', 'cfg_zaklad', 'init_seznam');

%% Graf 1: bar chart uspesnosti
if ~exist('../vysledky/grafy', 'dir'); mkdir('../vysledky/grafy'); end

popisky = {'nulova', 'U(-0.5, 0.5)', 'Xavier', 'He'};

figure('Visible', 'off', 'Position', [100 100 800 500]);
% Octave/gnuplot vykresluje bary spolehlive jen se sjednocenou FaceColor.
% Pro odliseni jednotlivych sloupcu pridame manualne barevny okraj.
b = bar(1:n_var, souhrn.pct_konvergence, 0.6, ...
    'FaceColor', [0.55 0.75 0.95], 'EdgeColor', [0.15 0.35 0.65], 'LineWidth', 1.5);
set(gca, 'XTick', 1:n_var, 'XTickLabel', popisky);
xlabel('Strategie inicializace');
ylabel('Konvergence [%]');
title('E3: Uspesnost konvergence pro ruzne strategie inicializace vah');
ylim([0 105]);
grid on;
for v = 1:n_var
    text(v, souhrn.pct_konvergence(v) + 3, ...
        sprintf('%.1f %%', souhrn.pct_konvergence(v)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
saveas(gcf, '../vysledky/grafy/e3_uspesnost.png');
close;

%% Graf 2: konvergencni krivky (sub-osy)
figure('Visible', 'off', 'Position', [100 100 1000 700]);
barvy_c = {[0.8 0.2 0.2], [0.9 0.6 0.1], [0.2 0.5 0.8], [0.4 0.7 0.4]};

for v = 1:n_var
    subplot(2, 2, v);
    hold on;
    h = detail{v}.historie;
    max_ep = 0;
    for k = 1:pocet_behu
        n = length(h{k});
        if n > max_ep; max_ep = n; end
        plot(1:n, h{k}, 'Color', barvy_c{v}, 'LineWidth', 0.6);
    end
    xl = [1 max(max_ep, 100)];
    plot(xl, [cfg_zaklad.cil_chyba cfg_zaklad.cil_chyba], 'k--', 'LineWidth', 1.2);
    xlabel('Epocha');
    ylabel('MSE');
    title(sprintf('%s (konv. %.0f %%)', popisky{v}, souhrn.pct_konvergence(v)));
    grid on;
    set(gca, 'YScale', 'log');
    xlim(xl);
    ylim([1e-3 1]);
end
annotation('textbox', [0 0.95 1 0.05], 'String', ...
    'E3: Konvergence pro ruzne strategie inicializace', ...
    'HorizontalAlignment', 'center', 'EdgeColor', 'none', ...
    'FontSize', 13, 'FontWeight', 'bold');
saveas(gcf, '../vysledky/grafy/e3_konvergence.png');
close;

%% Souhrnna tabulka
fid = fopen('../vysledky/tabulky/e3_souhrn.txt', 'w');
fprintf(fid, 'E3: Inicializace vah -- souhrn pres 30 behu\n');
fprintf(fid, '==========================================\n\n');
fprintf(fid, '%-14s | %7s | %12s | %10s | %10s | %8s\n', ...
    'Strategie', '%konv', 'medianEpoch', 'meanMSE', 'uspesnost', 'cas[s]');
fprintf(fid, '%s\n', repmat('-', 1, 82));
for v = 1:n_var
    fprintf(fid, '%-14s | %6.1f%% | %12.0f | %10.4f | %8.2f/4 | %7.2f\n', ...
        popisky{v}, souhrn.pct_konvergence(v), souhrn.median_epoch(v), ...
        souhrn.mean_mse(v), souhrn.mean_uspesnost(v), souhrn.mean_cas(v));
end
fclose(fid);

fprintf('Ulozeno:\n');
fprintf('  vysledky/e3_inicializace.mat\n');
fprintf('  vysledky/grafy/e3_uspesnost.png\n');
fprintf('  vysledky/grafy/e3_konvergence.png\n');
fprintf('  vysledky/tabulky/e3_souhrn.txt\n');
