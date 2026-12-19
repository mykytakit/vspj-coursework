% RUN_SARSA_STOCHASTIC Spousti obe rozsireni:
%   Varianta A: Stochasticke prostredi - srovnani deterministickeho a 20% selhani
%   Varianta B: Q-Learning vs. SARSA
%
% Workflow:
%   1) Stejne prostredi pro vsechny experimenty
%   2) Trenink: deterministicky Q-L, stochasticky Q-L, SARSA
%   3) Grafy konvergence + srovnani naucenych politik

clear; close all; clc;
rng(42);

fprintf('=== Stochastika + SARSA ===\n');

% Pripojeni cest.
addpath(fullfile('..', 'environment'));
addpath(fullfile('..', 'q-learning'));
addpath(fullfile('..', 'visualization'));

% Spolecne prostredi.
prostredi = vytvor_prostredi(10, 10);
pocet_epizod = 1000;
alpha = 0.1;
gamma = 0.9;
eps_start = 1.0;
eps_end = 0.01;
okno = 50;

% =========================================================================
% VARIANTA A: Stochasticke prostredi
% =========================================================================
fprintf('\n--- Varianta A: stochasticke prostredi ---\n');

% Reference: deterministicky Q-Learning na stejnem prostredi.
fprintf('  Deterministicke Q-L ... ');
rng(42);
tic;
[Q_det, om_det, kr_det] = qlearning(prostredi, pocet_epizod, ...
                                    alpha, gamma, eps_start, eps_end);
cas_det = toc;
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_det, mean(om_det(end-99:end)));

% Stochasticky Q-Learning, p_selhani = 0.2.
fprintf('  Stochasticky Q-L (p=0.2) ... ');
rng(42);
tic;
[Q_stoch, om_stoch, kr_stoch] = qlearning_stoch(prostredi, pocet_epizod, ...
                                                alpha, gamma, eps_start, eps_end, 0.2);
cas_stoch = toc;
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_stoch, mean(om_stoch(end-99:end)));

% Graf srovnani konvergence.
fig1 = figure('Position', [100, 100, 1100, 480]);
subplot(1, 2, 1);
hold on;
plot(movmean(om_det, okno), 'Color', [0.0 0.4 0.8], 'LineWidth', 1.8);
plot(movmean(om_stoch, okno), 'Color', [0.85 0.3 0.1], 'LineWidth', 1.8);
xlabel('Epizoda');
ylabel('Kumulativni odmena (movmean okno=50)');
title('Konvergence: deterministicke vs. stochasticke');
legend({'Deterministicke', 'Stochasticke (p=0.2)'}, 'Location', 'southeast');
grid on;
hold off;

subplot(1, 2, 2);
hold on;
plot(movmean(kr_det, okno), 'Color', [0.0 0.4 0.8], 'LineWidth', 1.8);
plot(movmean(kr_stoch, okno), 'Color', [0.85 0.3 0.1], 'LineWidth', 1.8);
xlabel('Epizoda');
ylabel('Pocet kroku (movmean okno=50)');
title('Pocet kroku: deterministicke vs. stochasticke');
legend({'Deterministicke', 'Stochasticke (p=0.2)'}, 'Location', 'northeast');
grid on;
hold off;
saveas(fig1, fullfile('vysledky', 'srovnani_stochastika.png'));
fprintf('Ulozeno: vysledky/srovnani_stochastika.png\n');

% Vizualizace politik vedle sebe.
fig2 = figure('Position', [100, 100, 1300, 600]);
subplot(1, 2, 1);
vizualizuj_policy(prostredi, Q_det);
title('Politika - deterministicke prostredi');
subplot(1, 2, 2);
vizualizuj_policy(prostredi, Q_stoch);
title('Politika - stochasticke prostredi (p=0.2)');
saveas(fig2, fullfile('vysledky', 'politika_stochastika.png'));
fprintf('Ulozeno: vysledky/politika_stochastika.png\n');

% =========================================================================
% VARIANTA B: Q-Learning vs. SARSA
% =========================================================================
fprintf('\n--- Varianta B: Q-Learning vs. SARSA ---\n');

% Q-Learning - jiz mame jako Q_det, om_det.
fprintf('  Q-Learning (znovu pro porovnani) ... ');
rng(42);
tic;
[Q_ql, om_ql, kr_ql] = qlearning(prostredi, pocet_epizod, ...
                                  alpha, gamma, eps_start, eps_end);
cas_ql = toc;
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_ql, mean(om_ql(end-99:end)));

% SARSA.
fprintf('  SARSA ... ');
rng(42);
tic;
[Q_sarsa, om_sarsa, kr_sarsa] = sarsa(prostredi, pocet_epizod, ...
                                       alpha, gamma, eps_start, eps_end);
cas_sarsa = toc;
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_sarsa, mean(om_sarsa(end-99:end)));

% Graf srovnani.
fig3 = figure('Position', [100, 100, 1100, 480]);
subplot(1, 2, 1);
hold on;
plot(movmean(om_ql, okno), 'Color', [0.0 0.4 0.8], 'LineWidth', 1.8);
plot(movmean(om_sarsa, okno), 'Color', [0.6 0.0 0.6], 'LineWidth', 1.8);
xlabel('Epizoda');
ylabel('Kumulativni odmena (movmean okno=50)');
title('Konvergence: Q-Learning vs. SARSA');
legend({'Q-Learning (off-policy)', 'SARSA (on-policy)'}, 'Location', 'southeast');
grid on;
hold off;

subplot(1, 2, 2);
hold on;
plot(movmean(kr_ql, okno), 'Color', [0.0 0.4 0.8], 'LineWidth', 1.8);
plot(movmean(kr_sarsa, okno), 'Color', [0.6 0.0 0.6], 'LineWidth', 1.8);
xlabel('Epizoda');
ylabel('Pocet kroku (movmean okno=50)');
title('Pocet kroku: Q-Learning vs. SARSA');
legend({'Q-Learning', 'SARSA'}, 'Location', 'northeast');
grid on;
hold off;
saveas(fig3, fullfile('vysledky', 'srovnani_sarsa.png'));
fprintf('Ulozeno: vysledky/srovnani_sarsa.png\n');

fig4 = figure('Position', [100, 100, 1300, 600]);
subplot(1, 2, 1);
vizualizuj_policy(prostredi, Q_ql);
title('Politika - Q-Learning');
subplot(1, 2, 2);
vizualizuj_policy(prostredi, Q_sarsa);
title('Politika - SARSA');
saveas(fig4, fullfile('vysledky', 'politika_sarsa.png'));
fprintf('Ulozeno: vysledky/politika_sarsa.png\n');

% Souhrn do textu.
fid = fopen(fullfile('vysledky', 'shrnuti.txt'), 'w');
fprintf(fid, '=== Bonus: Stochastika + SARSA ===\n');
fprintf(fid, 'Datum: %s\n\n', datestr(now));

fprintf(fid, '--- Varianta A: Stochasticke prostredi ---\n');
fprintf(fid, '%-25s %-15s %-12s\n', 'metoda', 'odmena_100', 'cas [s]');
fprintf(fid, '%s\n', repmat('-', 1, 55));
fprintf(fid, '%-25s %-+15.2f %-12.2f\n', 'Deterministicke Q-L', mean(om_det(end-99:end)), cas_det);
fprintf(fid, '%-25s %-+15.2f %-12.2f\n', 'Stochasticke Q-L (p=0.2)', mean(om_stoch(end-99:end)), cas_stoch);
fprintf(fid, '\n');
fprintf(fid, 'Pozorovani: Pri stochastickem prostredi je odmena typicky NIZSI\n');
fprintf(fid, '(klouzaci agent narazi do zdi nebo pasti pri selhani akce).\n');
fprintf(fid, 'Politika je casto opatrnejsi - drzi se dal od pasti.\n\n');

fprintf(fid, '--- Varianta B: Q-Learning vs. SARSA ---\n');
fprintf(fid, '%-25s %-15s %-12s\n', 'metoda', 'odmena_100', 'cas [s]');
fprintf(fid, '%s\n', repmat('-', 1, 55));
fprintf(fid, '%-25s %-+15.2f %-12.2f\n', 'Q-Learning', mean(om_ql(end-99:end)), cas_ql);
fprintf(fid, '%-25s %-+15.2f %-12.2f\n', 'SARSA', mean(om_sarsa(end-99:end)), cas_sarsa);
fprintf(fid, '\n');
fprintf(fid, 'Pozorovani: Q-Learning (off-policy) se uci OPTIMALNI politiku\n');
fprintf(fid, '(predpoklada greedy budouci akce). SARSA (on-policy) se uci\n');
fprintf(fid, 'AKTUALNI politiku (s exploration). V dusledku toho je SARSA\n');
fprintf(fid, 'opatrnejsi v blizkosti pasti - vi, ze obcas explorouje a mohl by\n');
fprintf(fid, 'spadnout. V deterministickem prostredi s nizkym koncovym epsilonem\n');
fprintf(fid, 'jsou rozdily mensi; ve stochastickem nebo s vysokym epsilonem\n');
fprintf(fid, 'SARSA typicky vede k bezpecnejsi politice.\n');
fclose(fid);
fprintf('Ulozeno: vysledky/shrnuti.txt\n');

fprintf('\n=== Hotovo. ===\n');
