% EXPERIMENT_04_LEARNING_RATE - Vliv learning rate na konvergenci XOR
%
% HYPOTEZA (sepsana pred spustenim):
%   H4a: lr = 0.01 bude velmi pomale -- vetsina behu nedojde do MSE < 0.01
%        v ramci 10000 epoch.
%   H4b: lr = 0.1 je rozumny kompromis -- konverguje spolehlive, ale
%        pomaleji nez lr = 1.0.
%   H4c: lr = 1.0 (baseline) je optimalni pro tuto ulohu.
%   H4d: lr = 3.0 povede k divergenci/oscilacim ve >= 50 % behu -- krok
%        je prilis velky, prekoci minimum, MSE muze vyletet.
%
% POZNAMKA k upravam zadani po prvnim spusteni:
%   Pri lr = 3.0 sit nedivergovala (vyvraceno H4d). Pridavame proto
%   diagnosticky bonus lr = 10.0 pro overeni, kde je realna hranice
%   divergence. Tuto upravu transparentne uvadime v LLM_Audit.
%
% PROVEDENI:
%   - 30 behu (seed 1..30) na kazdou hodnotu lr
%   - lr: 0.01, 0.1, 1.0, 3.0
%   - architektura 2-2-1, sigmoid, Xavier, max 10000 epoch
%   - sledujeme tez % divergence (NaN/Inf v MSE)
%
% VYSTUPY:
%   - konzole: tabulka pres 4 hodnoty lr
%   - graf:    vysledky/grafy/e4_uspesnost.png   (bar chart konv. + div.)
%              vysledky/grafy/e4_konvergence.png  (krivky pres lr)
%   - data:    vysledky/e4_learning_rate.mat

clear; close all; clc;
addpath('pomocne_funkce');

%% Konfigurace
lr_seznam  = [0.01, 0.1, 1.0, 3.0, 10.0];
pocet_behu = 30;

cfg_zaklad = struct();
cfg_zaklad.aktivace        = 'sigmoid';
cfg_zaklad.aktivace_vystup = 'sigmoid';
cfg_zaklad.n_skryta        = 2;
cfg_zaklad.init            = 'xavier';
cfg_zaklad.max_epoch       = 10000;
cfg_zaklad.cil_chyba       = 0.01;

%% Akumulator
n_var = length(lr_seznam);
souhrn = struct();
souhrn.lr               = lr_seznam(:);
souhrn.pct_konvergence  = nan(n_var, 1);
souhrn.pct_divergence   = nan(n_var, 1);
souhrn.median_epoch     = nan(n_var, 1);
souhrn.std_epoch        = nan(n_var, 1);
souhrn.mean_mse         = nan(n_var, 1);
souhrn.std_mse          = nan(n_var, 1);
souhrn.mean_uspesnost   = nan(n_var, 1);
souhrn.mean_cas         = nan(n_var, 1);

detail = cell(n_var, 1);

%% Hlavni smycka
fprintf('=== E4: LEARNING RATE ===\n');
fprintf('Behu na variantu: %d, 2-2-1, sigmoid, Xavier\n\n', pocet_behu);

for v = 1:n_var
    lr_hodnota = lr_seznam(v);
    fprintf('--- lr = %.3f ---\n', lr_hodnota);

    epochy      = nan(pocet_behu, 1);
    finalni_mse = nan(pocet_behu, 1);
    uspesnosti  = nan(pocet_behu, 1);
    casy        = nan(pocet_behu, 1);
    konvergoval = false(pocet_behu, 1);
    divergoval  = false(pocet_behu, 1);
    historie    = cell(pocet_behu, 1);

    for k = 1:pocet_behu
        cfg = cfg_zaklad;
        cfg.lr   = lr_hodnota;
        cfg.seed = k;

        vr = trenuj_sit(cfg);

        epochy(k)      = vr.epocha_konvergence;
        finalni_mse(k) = vr.finalni_mse;
        uspesnosti(k)  = vr.uspesnost;
        casy(k)        = vr.cas;
        konvergoval(k) = vr.konvergoval;
        divergoval(k)  = vr.divergoval;
        historie{k}    = vr.mse_historie;
    end

    pct_konv = 100 * mean(konvergoval);
    pct_div  = 100 * mean(divergoval);
    if any(konvergoval)
        med_ep = median(epochy(konvergoval));
        std_ep = std(epochy(konvergoval));
    else
        med_ep = NaN;  std_ep = NaN;
    end

    fprintf('  Konvergence:  %d/%d (%.1f %%)\n', sum(konvergoval), pocet_behu, pct_konv);
    fprintf('  Divergence:   %d/%d (%.1f %%)\n', sum(divergoval), pocet_behu, pct_div);
    fprintf('  Median epoch: %.0f (std %.0f)\n', med_ep, std_ep);
    % MSE -- ignorujeme NaN/Inf (z divergovanych behu) pri prumeru
    valid_mse = finalni_mse(isfinite(finalni_mse));
    fprintf('  Finalni MSE:  %.4f +- %.4f (z %d platnych)\n', ...
        mean(valid_mse), std(valid_mse), length(valid_mse));
    fprintf('  Uspesnost:    %.2f / 4\n', mean(uspesnosti));
    fprintf('  Cas:          %.2f +- %.2f s\n\n', mean(casy), std(casy));

    souhrn.pct_konvergence(v) = pct_konv;
    souhrn.pct_divergence(v)  = pct_div;
    souhrn.median_epoch(v)    = med_ep;
    souhrn.std_epoch(v)       = std_ep;
    souhrn.mean_mse(v)        = mean(valid_mse);
    souhrn.std_mse(v)         = std(valid_mse);
    souhrn.mean_uspesnost(v)  = mean(uspesnosti);
    souhrn.mean_cas(v)        = mean(casy);

    detail{v} = struct('epochy', epochy, 'finalni_mse', finalni_mse, ...
        'uspesnosti', uspesnosti, 'casy', casy, ...
        'konvergoval', konvergoval, 'divergoval', divergoval, ...
        'historie', {historie});
end

%% Ulozeni
save('../vysledky/e4_learning_rate.mat', 'souhrn', 'detail', 'cfg_zaklad', 'lr_seznam');

%% Graf 1: bar chart konvergence + divergence (skupinovy)
figure('Visible', 'off', 'Position', [100 100 900 500]);
hold on;
x = 1:n_var;
sirka = 0.35;
b1 = bar(x - sirka/2, souhrn.pct_konvergence, sirka, ...
    'FaceColor', [0.4 0.7 0.4], 'EdgeColor', [0.2 0.5 0.2], 'LineWidth', 1.3);
b2 = bar(x + sirka/2, souhrn.pct_divergence, sirka, ...
    'FaceColor', [0.85 0.33 0.10], 'EdgeColor', [0.5 0.15 0.05], 'LineWidth', 1.3);

set(gca, 'XTick', x, 'XTickLabel', ...
    arrayfun(@(x) sprintf('%.2f', x), lr_seznam, 'UniformOutput', false));
xlabel('Learning rate');
ylabel('Pomerne zastoupeni [%]');
title('E4: Konvergence a divergence pro ruzne learning rate');
legend([b1 b2], {'Konvergovalo', 'Divergovalo'}, 'Location', 'northeast');
ylim([0 105]);
grid on;
for v = 1:n_var
    text(x(v) - sirka/2, souhrn.pct_konvergence(v) + 3, ...
        sprintf('%.0f%%', souhrn.pct_konvergence(v)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
    text(x(v) + sirka/2, souhrn.pct_divergence(v) + 3, ...
        sprintf('%.0f%%', souhrn.pct_divergence(v)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end
saveas(gcf, '../vysledky/grafy/e4_uspesnost.png');
close;

%% Graf 2: konvergencni krivky
figure('Visible', 'off', 'Position', [100 100 1000 700]);
barvy_c = {[0.6 0.3 0.7], [0.2 0.5 0.8], [0.4 0.7 0.4], [0.85 0.33 0.10], [0.6 0.1 0.1]};

for v = 1:n_var
    subplot(2, 3, v);
    hold on;
    h = detail{v}.historie;
    max_ep = 0;
    for k = 1:pocet_behu
        n = length(h{k});
        if n > max_ep; max_ep = n; end
        % Divergentni behy zobrazujeme cervene
        if detail{v}.divergoval(k)
            plot(1:n, h{k}, 'Color', [1 0 0 0.7], 'LineWidth', 0.8);
        else
            plot(1:n, h{k}, 'Color', barvy_c{v}, 'LineWidth', 0.6);
        end
    end
    xl = [1 max(max_ep, 100)];
    plot(xl, [cfg_zaklad.cil_chyba cfg_zaklad.cil_chyba], 'k--', 'LineWidth', 1.2);
    xlabel('Epocha');
    ylabel('MSE');
    title(sprintf('lr = %.2f (konv. %.0f %%, div. %.0f %%)', ...
        lr_seznam(v), souhrn.pct_konvergence(v), souhrn.pct_divergence(v)));
    grid on;
    set(gca, 'YScale', 'log');
    xlim(xl);
    ylim([1e-3 10]);
end
annotation('textbox', [0 0.95 1 0.05], 'String', ...
    'E4: Konvergence pro ruzne learning rate', ...
    'HorizontalAlignment', 'center', 'EdgeColor', 'none', ...
    'FontSize', 13, 'FontWeight', 'bold');
saveas(gcf, '../vysledky/grafy/e4_konvergence.png');
close;

%% Souhrnna tabulka
fid = fopen('../vysledky/tabulky/e4_souhrn.txt', 'w');
fprintf(fid, 'E4: Learning rate -- souhrn pres 30 behu\n');
fprintf(fid, '========================================\n\n');
fprintf(fid, '%-8s | %7s | %7s | %12s | %10s | %10s\n', ...
    'lr', '%konv', '%div', 'medianEpoch', 'meanMSE', 'uspesnost');
fprintf(fid, '%s\n', repmat('-', 1, 76));
for v = 1:n_var
    fprintf(fid, '%-8.3f | %6.1f%% | %6.1f%% | %12.0f | %10.4f | %8.2f/4\n', ...
        lr_seznam(v), souhrn.pct_konvergence(v), souhrn.pct_divergence(v), ...
        souhrn.median_epoch(v), souhrn.mean_mse(v), souhrn.mean_uspesnost(v));
end
fclose(fid);

fprintf('Ulozeno:\n');
fprintf('  vysledky/e4_learning_rate.mat\n');
fprintf('  vysledky/grafy/e4_uspesnost.png\n');
fprintf('  vysledky/grafy/e4_konvergence.png\n');
fprintf('  vysledky/tabulky/e4_souhrn.txt\n');
