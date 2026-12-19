% TEST_QLEARNING Hlavni trenovaci skript pro Q-Learning.
%
% Workflow:
%   1) rng(42) pro reprodukovatelnost
%   2) Vytvor prostredi 10x10
%   3) Nastav hyperparametry
%   4) Trenuj Q-Learning, mer cas POUZE treninku (tic/toc)
%   5) Vykresli graf konvergence (odmeny + kroky, RAW + klouzavy prumer)
%   6) Vykresli heatmapu max(Q) pres akce
%   7) Uloz statistiky.txt a qtabulka.mat

clear; close all; clc;
rng(42);

fprintf('=== Q-Learning trenink ===\n');

% Pripoji slozku s prostredim, abychom mohli volat funkce prostredi.
% PROC: vytvor_prostredi.m a proved_akci.m jsou v sousedni slozce
addpath(fullfile('..', 'environment'));

% Vytvoreni prostredi.
R = 10;
S = 10;
prostredi = vytvor_prostredi(R, S);
fprintf('Prostredi %dx%d, start=[%d,%d], cil=[%d,%d], pasti=%d\n', ...
    R, S, prostredi.start(1), prostredi.start(2), ...
    prostredi.cil(1), prostredi.cil(2), size(prostredi.pasti, 1));

% Hyperparametry.
% PROC: standardni hodnoty doporucene v zadani
pocet_epizod = 1000;
alpha = 0.1;     % learning rate - opatrne ucenia, stabilita
gamma = 0.9;     % discount - stredne dlouhy horizont planovani
eps_start = 1.0; % na zacatku 100% exploration
eps_end = 0.01;  % na konci 1% exploration

fprintf('Hyperparametry: epizody=%d, alpha=%.2f, gamma=%.2f, eps=%.2f->%.2f\n', ...
    pocet_epizod, alpha, gamma, eps_start, eps_end);

% TRENINK - meri se POUZE cas vlastniho ucenia.
% PROC: bez vykreslovani uvnitr, jinak by mereni bylo zkreslene
fprintf('\n=== Spousteni treninku ===\n');
tic;
[Q, odmeny_epizod, kroky_epizod] = qlearning(prostredi, pocet_epizod, ...
                                              alpha, gamma, eps_start, eps_end);
trenovaci_cas = toc;
fprintf('=== Trenink dokoncen za %.2f s ===\n', trenovaci_cas);

% Statistiky poslednich 100 epizod.
posledni = max(1, pocet_epizod-99):pocet_epizod;
prum_odmena = mean(odmeny_epizod(posledni));
prum_kroky = mean(kroky_epizod(posledni));
max_odmena = max(odmeny_epizod);
min_odmena = min(odmeny_epizod);

fprintf('\n=== Statistiky ===\n');
fprintf('Cas treninku: %.2f s\n', trenovaci_cas);
fprintf('Prumerna odmena (poslednich 100 ep.): %+.2f\n', prum_odmena);
fprintf('Prumerne kroky (poslednich 100 ep.):  %.1f\n', prum_kroky);
fprintf('Max odmena: %+.2f\n', max_odmena);
fprintf('Min odmena: %+.2f\n', min_odmena);

% Graf konvergence.
% PROC: subplot 1x2 - vlevo odmeny, vpravo kroky; vzdy RAW + movmean(50)
okno = 50;
fig1 = figure('Position', [100, 100, 1200, 480]);

subplot(1, 2, 1);
plot(odmeny_epizod, 'Color', [0.7 0.85 1.0], 'LineWidth', 0.7);
hold on;
plot(movmean(odmeny_epizod, okno), 'Color', [0.0 0.3 0.8], 'LineWidth', 2.2);
xlabel('Epizoda');
ylabel('Kumulativni odmena');
title(sprintf('Konvergence odmen (movmean okno=%d)', okno));
legend({'RAW', sprintf('Klouzavy prumer (%d)', okno)}, 'Location', 'southeast');
grid on;

subplot(1, 2, 2);
plot(kroky_epizod, 'Color', [1.0 0.8 0.7], 'LineWidth', 0.7);
hold on;
plot(movmean(kroky_epizod, okno), 'Color', [0.85 0.3 0.1], 'LineWidth', 2.2);
xlabel('Epizoda');
ylabel('Pocet kroku');
title(sprintf('Pocet kroku na epizodu (movmean okno=%d)', okno));
legend({'RAW', sprintf('Klouzavy prumer (%d)', okno)}, 'Location', 'northeast');
grid on;

saveas(fig1, fullfile('vysledky', 'konvergence.png'));
fprintf('\nUlozeno: vysledky/konvergence.png\n');

% Heatmapa max(Q) pres akce.
% PROC: ukazuje hodnotu nejlepsi akce v kazdem stavu - mela by byt
% nejvyssi u cile a klesat se vzdalenosti
fig2 = figure('Position', [200, 200, 700, 600]);
Q_max = max(Q, [], 3);
imagesc(Q_max);
colormap(parula);
colorbar;
axis equal tight;
set(gca, 'YDir', 'reverse');
xlabel('sloupec (s)');
ylabel('radek (r)');
title('Heatmapa max_a Q(s, a) - hodnota nejlepsi akce');
hold on;
% Oznacit zdi cernou.
[zr, zs] = find(prostredi.mapa == 1);
plot(zs, zr, 's', 'MarkerSize', 28, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
% Cislene hodnoty.
for i = 1:R
    for j = 1:S
        if prostredi.mapa(i, j) ~= 1
            text(j, i, sprintf('%.1f', Q_max(i, j)), ...
                'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', 'w');
        end
    end
end
hold off;
saveas(fig2, fullfile('vysledky', 'q_max_heatmap.png'));
fprintf('Ulozeno: vysledky/q_max_heatmap.png\n');

% Statistiky do souboru.
% PROC: dokumentace parametru a vysledku pro reprodukci a hodnoceni
fid = fopen(fullfile('vysledky', 'statistiky.txt'), 'w');
fprintf(fid, '=== Q-Learning trenink - statistiky ===\n');
fprintf(fid, 'Datum: %s\n\n', datestr(now));
fprintf(fid, 'Prostredi: %dx%d\n', R, S);
fprintf(fid, 'Pocet pasti: %d\n', size(prostredi.pasti, 1));
fprintf(fid, 'Pocet zdi:   %d\n', sum(prostredi.mapa(:) == 1));
fprintf(fid, 'Seed: rng(42)\n\n');
fprintf(fid, 'Hyperparametry:\n');
fprintf(fid, '  pocet_epizod = %d\n', pocet_epizod);
fprintf(fid, '  alpha        = %.4f\n', alpha);
fprintf(fid, '  gamma        = %.4f\n', gamma);
fprintf(fid, '  eps_start    = %.4f\n', eps_start);
fprintf(fid, '  eps_end      = %.4f\n', eps_end);
fprintf(fid, '  decay        = exponencialni, tau = pocet_epizod/5\n');
fprintf(fid, '  max_kroky    = 500\n\n');
fprintf(fid, 'Vysledky:\n');
fprintf(fid, '  Cas treninku: %.2f s\n', trenovaci_cas);
fprintf(fid, '  Prum. odmena (poslednich 100 ep.): %+.4f\n', prum_odmena);
fprintf(fid, '  Prum. kroky  (poslednich 100 ep.): %.2f\n', prum_kroky);
fprintf(fid, '  Max odmena: %+.4f\n', max_odmena);
fprintf(fid, '  Min odmena: %+.4f\n', min_odmena);
fprintf(fid, '\nInterpretace:\n');
fprintf(fid, '  Optimalni odmena pro 10x10 + step -0.1 + cil +10:\n');
fprintf(fid, '  pri minimalni ceste 18 kroku = 18*(-0.1) + 10 = +8.20\n');
fprintf(fid, '  Dosazene hodnoty kolem +%.1f znamenaji uspesnou konvergenci.\n', prum_odmena);
fclose(fid);
fprintf('Ulozeno: vysledky/statistiky.txt\n');

% Uloz natrenovanou Q-tabulku pro vizualizaci.
% PROC: vizualizace a porovnani se SARSA potrebuji nactenou Q
save(fullfile('vysledky', 'qtabulka.mat'), 'Q', 'prostredi', ...
    'alpha', 'gamma', 'eps_start', 'eps_end', 'pocet_epizod', ...
    'odmeny_epizod', 'kroky_epizod', 'trenovaci_cas');
fprintf('Ulozeno: vysledky/qtabulka.mat\n');

fprintf('\n=== Hotovo. ===\n');
