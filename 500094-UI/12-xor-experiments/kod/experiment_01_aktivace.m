% EXPERIMENT_01_AKTIVACE - Srovnani 4 aktivacnich funkci na XOR
%
% HYPOTEZA (sepsana pred spustenim):
%   H1a: tanh konverguje rychleji nez sigmoid (median epoch nizsi o >= 30 %)
%        -- gradient kolem nuly je 4x silnejsi (tanh' = 1 vs sigmoid' = 0.25).
%   H1b: ReLU dosahne vyssi uspesnosti nez sigmoid -- mene saturace,
%        ale obcas "mrtvy neuron" zpusobi selhani.
%   H1c: Prahova funkce nedosahne konvergence v zadnem behu, protoze jeji
%        derivace je nulova a backprop nema co aktualizovat.
%
% PROVEDENI:
%   - 30 behu (seed 1..30) na kazdou aktivaci
%   - architektura 2-2-1, init Xavier, lr 1.0, max 20000 epoch
%   - vystupni vrstva ZUSTAVA sigmoid (porovnavame jen skrytou vrstvu)
%
% VYSTUPY:
%   - konzole: tabulka pres 4 aktivace
%   - graf:    vysledky/grafy/e1_konvergence.png  (krivky konvergence)
%              vysledky/grafy/e1_boxplot.png       (rozptyl epoch)
%   - data:    vysledky/e1_aktivace.mat

clear; close all; clc;
addpath('pomocne_funkce');

%% Konfigurace experimentu
aktivace_seznam = {'sigmoid', 'tanh', 'relu', 'prahova'};
pocet_behu      = 30;

cfg_zaklad = struct();
cfg_zaklad.aktivace_vystup = 'sigmoid';   % vystup vzdy sigmoid (klasifikace)
cfg_zaklad.n_skryta        = 2;
cfg_zaklad.init            = 'xavier';
cfg_zaklad.lr              = 1.0;
cfg_zaklad.max_epoch       = 10000;
cfg_zaklad.cil_chyba       = 0.01;

%% Akumulator: jeden radek na variantu
n_var = length(aktivace_seznam);
souhrn = struct();
souhrn.aktivace          = cell(n_var, 1);
souhrn.pct_konvergence   = nan(n_var, 1);
souhrn.median_epoch      = nan(n_var, 1);
souhrn.std_epoch         = nan(n_var, 1);
souhrn.mean_mse          = nan(n_var, 1);
souhrn.std_mse           = nan(n_var, 1);
souhrn.mean_uspesnost    = nan(n_var, 1);
souhrn.mean_cas          = nan(n_var, 1);

% Detailni data pro grafy
detail = cell(n_var, 1);

%% Hlavni smycka pres aktivace
fprintf('=== E1: AKTIVACNI FUNKCE ===\n');
fprintf('Behu na variantu: %d, architektura 2-2-1, init xavier, lr = %.2f\n\n', ...
    pocet_behu, cfg_zaklad.lr);

for v = 1:n_var
    aktivace_nazev = aktivace_seznam{v};
    fprintf('--- Aktivace: %s ---\n', aktivace_nazev);

    epochy      = nan(pocet_behu, 1);
    finalni_mse = nan(pocet_behu, 1);
    uspesnosti  = nan(pocet_behu, 1);
    casy        = nan(pocet_behu, 1);
    konvergoval = false(pocet_behu, 1);
    historie    = cell(pocet_behu, 1);

    for k = 1:pocet_behu
        cfg = cfg_zaklad;
        cfg.aktivace = aktivace_nazev;
        cfg.seed     = k;

        % Pro He init by se hodilo s ReLU, ale ferove srovnani -> vsechny xavier
        vr = trenuj_sit(cfg);

        epochy(k)      = vr.epocha_konvergence;
        finalni_mse(k) = vr.finalni_mse;
        uspesnosti(k)  = vr.uspesnost;
        casy(k)        = vr.cas;
        konvergoval(k) = vr.konvergoval;
        historie{k}    = vr.mse_historie;
    end

    % Statistiky -- median + std pocitan jen z konvergovanych behu
    pct_konv = 100 * mean(konvergoval);
    if any(konvergoval)
        med_ep = median(epochy(konvergoval));
        std_ep = std(epochy(konvergoval));
    else
        med_ep = NaN;
        std_ep = NaN;
    end

    fprintf('  Konvergence:  %d/%d (%.1f %%)\n', sum(konvergoval), pocet_behu, pct_konv);
    fprintf('  Median epoch: %.0f (std %.0f)\n', med_ep, std_ep);
    fprintf('  Finalni MSE:  %.4f +- %.4f\n', mean(finalni_mse), std(finalni_mse));
    fprintf('  Uspesnost:    %.2f / 4\n', mean(uspesnosti));
    fprintf('  Cas:          %.2f +- %.2f s\n\n', mean(casy), std(casy));

    souhrn.aktivace{v}        = aktivace_nazev;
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

%% Ulozeni dat
if ~exist('../vysledky', 'dir'); mkdir('../vysledky'); end
save('../vysledky/e1_aktivace.mat', 'souhrn', 'detail', 'cfg_zaklad', 'aktivace_seznam');

%% Graf 1: konvergencni krivky (jedna sub-osa na aktivaci)
if ~exist('../vysledky/grafy', 'dir'); mkdir('../vysledky/grafy'); end

figure('Visible', 'off', 'Position', [100 100 1000 700]);
barvy = {[0.0 0.45 0.74], [0.85 0.33 0.10], [0.47 0.67 0.19], [0.49 0.18 0.56]};

for v = 1:n_var
    subplot(2, 2, v);
    hold on;
    h = detail{v}.historie;
    max_ep = 0;
    for k = 1:pocet_behu
        n = length(h{k});
        if n > max_ep; max_ep = n; end
        plot(1:n, h{k}, 'Color', barvy{v}, 'LineWidth', 0.6);
    end
    % Cilova chyba
    xl = [1 max(max_ep, 100)];
    plot(xl, [cfg_zaklad.cil_chyba cfg_zaklad.cil_chyba], 'k--', 'LineWidth', 1.2);

    xlabel('Epocha');
    ylabel('MSE');
    title(sprintf('%s (konv. %.0f %%)', aktivace_seznam{v}, souhrn.pct_konvergence(v)));
    grid on;
    set(gca, 'YScale', 'log');
    xlim(xl);
    ylim([1e-3 1]);
end
% Spolecny nadpis
% (sgtitle existuje od R2018b a Octave 6+, zde robustne pres annotation)
annotation('textbox', [0 0.95 1 0.05], 'String', ...
    'E1: Konvergence pro ruzne aktivacni funkce', ...
    'HorizontalAlignment', 'center', 'EdgeColor', 'none', ...
    'FontSize', 13, 'FontWeight', 'bold');
saveas(gcf, '../vysledky/grafy/e1_konvergence.png');
close;

%% Graf 2: boxplot epoch do konvergence
figure('Visible', 'off', 'Position', [100 100 800 500]);
hold on;

% Sestavim data pro boxplot (jen konvergovane behy)
data_box = [];
group    = [];
for v = 1:n_var
    ep = detail{v}.epochy(detail{v}.konvergoval);
    data_box = [data_box; ep];
    group    = [group;    v * ones(length(ep), 1)];
end

% Boxplot vyzaduje Statistics Toolbox v MATLABU. Pro robustnost
% vytvorime vlastni "mini boxplot" pres percentily.
for v = 1:n_var
    ep = detail{v}.epochy(detail{v}.konvergoval);
    if isempty(ep); continue; end
    q = quantile(ep, [0.25 0.5 0.75]);
    mn = min(ep); mx = max(ep);
    % Box (Q1-Q3). FaceColor svetlejsi varianta barvy (alpha nepodporuje Octave)
    fc = 1 - 0.3 * (1 - barvy{v});  % zesvetlena barva
    rectangle('Position', [v-0.3, q(1), 0.6, q(3)-q(1)], ...
        'EdgeColor', barvy{v}, 'LineWidth', 1.5, 'FaceColor', fc);
    % Medianova cara
    plot([v-0.3 v+0.3], [q(2) q(2)], 'Color', barvy{v}, 'LineWidth', 2.5);
    % Whiskers
    plot([v v], [mn q(1)], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v v], [q(3) mx], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v-0.1 v+0.1], [mn mn], 'Color', barvy{v}, 'LineWidth', 1);
    plot([v-0.1 v+0.1], [mx mx], 'Color', barvy{v}, 'LineWidth', 1);
    % Vsechny body
    plot(v + 0.05*randn(size(ep)), ep, 'o', 'MarkerSize', 4, ...
        'MarkerEdgeColor', barvy{v}, 'MarkerFaceColor', 'w');
end

set(gca, 'XTick', 1:n_var, 'XTickLabel', aktivace_seznam);
xlim([0.4 n_var+0.6]);
xlabel('Aktivacni funkce');
ylabel('Epocha konvergence');
title('E1: Rozptyl epoch do konvergence (30 behu, jen konvergovane)');
grid on;
saveas(gcf, '../vysledky/grafy/e1_boxplot.png');
close;

%% Souhrnna tabulka do TXT
fid = fopen('../vysledky/tabulky/e1_souhrn.txt', 'w');
fprintf(fid, 'E1: Aktivacni funkce -- souhrn pres 30 behu\n');
fprintf(fid, '==========================================\n\n');
fprintf(fid, '%-10s | %8s | %12s | %10s | %10s | %8s\n', ...
    'Aktivace', '%konv', 'medianEpoch', 'meanMSE', 'uspesnost', 'cas[s]');
fprintf(fid, '%s\n', repmat('-', 1, 75));
for v = 1:n_var
    fprintf(fid, '%-10s | %7.1f%% | %12.0f | %10.4f | %8.2f/4 | %7.2f\n', ...
        souhrn.aktivace{v}, souhrn.pct_konvergence(v), souhrn.median_epoch(v), ...
        souhrn.mean_mse(v), souhrn.mean_uspesnost(v), souhrn.mean_cas(v));
end
fclose(fid);

fprintf('Ulozeno:\n');
fprintf('  vysledky/e1_aktivace.mat\n');
fprintf('  vysledky/grafy/e1_konvergence.png\n');
fprintf('  vysledky/grafy/e1_boxplot.png\n');
fprintf('  vysledky/tabulky/e1_souhrn.txt\n');
