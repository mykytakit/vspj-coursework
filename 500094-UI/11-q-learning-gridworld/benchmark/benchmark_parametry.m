% BENCHMARK_PARAMETRY Srovnani vlivu alpha, gamma, epsilon na konvergenci.
%
% Workflow:
%   1) Vytvor jedno spolecne prostredi 10x10
%   2) Pro kazdy parametr cykli pres hodnoty, RESETUJ rng(42) pred kazdym behem
%   3) Mer cas (tic/toc), prum. odmenu poslednich 100 epizod
%   4) Vykresli 3 grafy + uloz srovnani.txt
%
% PROC: Reset seedu pred kazdym behem zarucuje, ze jediny rozdil mezi
% experimenty je studovany hyperparametr, nikoli pocatecni stav RNG.

clear; close all; clc;
rng(42);

fprintf('=== Benchmark hyperparametru ===\n');

% Pripojeni cest.
addpath(fullfile('..', 'environment'));
addpath(fullfile('..', 'q-learning'));

% Spolecne prostredi.
% PROC: vsechny experimenty na stejnem prostredi - feverni srovnani
prostredi = vytvor_prostredi(10, 10);
pocet_epizod = 1000;
okno = 50;

% =========================================================================
% Experiment 1: alpha (learning rate)
% =========================================================================
fprintf('\n--- Experiment 1: ALPHA ---\n');
hodnoty_alpha = [0.01, 0.1, 0.5, 0.9];
prum_odmena_alpha = zeros(1, length(hodnoty_alpha));
cas_alpha = zeros(1, length(hodnoty_alpha));
odmeny_alpha = cell(1, length(hodnoty_alpha));

for i = 1:length(hodnoty_alpha)
    a = hodnoty_alpha(i);
    fprintf('  alpha = %.2f ... ', a);
    rng(42); % RESET pred kazdym behem
    tic;
    [~, om, ~] = qlearning(prostredi, pocet_epizod, a, 0.9, 1.0, 0.01);
    cas_alpha(i) = toc;
    odmeny_alpha{i} = om;
    prum_odmena_alpha(i) = mean(om(end-99:end));
    fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_alpha(i), prum_odmena_alpha(i));
end

% Graf vlivu alpha.
fig1 = figure('Position', [100, 100, 900, 500]);
hold on;
barvy = lines(length(hodnoty_alpha));
for i = 1:length(hodnoty_alpha)
    plot(movmean(odmeny_alpha{i}, okno), 'Color', barvy(i, :), 'LineWidth', 1.8);
end
xlabel('Epizoda');
ylabel('Kumulativni odmena (movmean okno=50)');
title('Vliv learning rate (alpha) na konvergenci');
legendy = arrayfun(@(x) sprintf('alpha = %.2f', x), hodnoty_alpha, 'UniformOutput', false);
legend(legendy, 'Location', 'southeast');
grid on;
hold off;
saveas(fig1, fullfile('vysledky', 'vliv_alpha.png'));
fprintf('Ulozeno: vysledky/vliv_alpha.png\n');

% =========================================================================
% Experiment 2: gamma (discount factor)
% =========================================================================
fprintf('\n--- Experiment 2: GAMMA ---\n');
hodnoty_gamma = [0.5, 0.7, 0.9, 0.99];
prum_odmena_gamma = zeros(1, length(hodnoty_gamma));
cas_gamma = zeros(1, length(hodnoty_gamma));
odmeny_gamma = cell(1, length(hodnoty_gamma));

for i = 1:length(hodnoty_gamma)
    g = hodnoty_gamma(i);
    fprintf('  gamma = %.2f ... ', g);
    rng(42);
    tic;
    [~, om, ~] = qlearning(prostredi, pocet_epizod, 0.1, g, 1.0, 0.01);
    cas_gamma(i) = toc;
    odmeny_gamma{i} = om;
    prum_odmena_gamma(i) = mean(om(end-99:end));
    fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_gamma(i), prum_odmena_gamma(i));
end

fig2 = figure('Position', [100, 100, 900, 500]);
hold on;
barvy = lines(length(hodnoty_gamma));
for i = 1:length(hodnoty_gamma)
    plot(movmean(odmeny_gamma{i}, okno), 'Color', barvy(i, :), 'LineWidth', 1.8);
end
xlabel('Epizoda');
ylabel('Kumulativni odmena (movmean okno=50)');
title('Vliv discount faktoru (gamma) na konvergenci');
legendy = arrayfun(@(x) sprintf('gamma = %.2f', x), hodnoty_gamma, 'UniformOutput', false);
legend(legendy, 'Location', 'southeast');
grid on;
hold off;
saveas(fig2, fullfile('vysledky', 'vliv_gamma.png'));
fprintf('Ulozeno: vysledky/vliv_gamma.png\n');

% =========================================================================
% Experiment 3: epsilon strategie (konstantni vs. decay)
% =========================================================================
fprintf('\n--- Experiment 3: EPSILON STRATEGIE ---\n');

% Konstantni epsilon = 0.1: dosadime eps_start = eps_end = 0.1
fprintf('  konstantni eps=0.1 ... ');
rng(42);
tic;
[~, om_const, ~] = qlearning(prostredi, pocet_epizod, 0.1, 0.9, 0.1, 0.1);
cas_eps_const = toc;
prum_eps_const = mean(om_const(end-99:end));
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_eps_const, prum_eps_const);

% Decay 1.0 -> 0.01
fprintf('  decay eps 1.0 -> 0.01 ... ');
rng(42);
tic;
[~, om_decay, ~] = qlearning(prostredi, pocet_epizod, 0.1, 0.9, 1.0, 0.01);
cas_eps_decay = toc;
prum_eps_decay = mean(om_decay(end-99:end));
fprintf('cas=%.2fs, prum_odmena_100=%+.2f\n', cas_eps_decay, prum_eps_decay);

fig3 = figure('Position', [100, 100, 900, 500]);
hold on;
plot(movmean(om_const, okno), 'Color', [0.85 0.3 0.1], 'LineWidth', 1.8);
plot(movmean(om_decay, okno), 'Color', [0.0 0.4 0.8], 'LineWidth', 1.8);
xlabel('Epizoda');
ylabel('Kumulativni odmena (movmean okno=50)');
title('Vliv epsilon strategie na konvergenci');
legend({'konstantni eps=0.1', 'decay 1.0 -> 0.01'}, 'Location', 'southeast');
grid on;
hold off;
saveas(fig3, fullfile('vysledky', 'vliv_epsilon.png'));
fprintf('Ulozeno: vysledky/vliv_epsilon.png\n');

% =========================================================================
% Tabulka vysledku do textu
% =========================================================================
fid = fopen(fullfile('vysledky', 'srovnani.txt'), 'w');
fprintf(fid, '=== Benchmark hyperparametru - srovnani ===\n');
fprintf(fid, 'Datum: %s\n', datestr(now));
fprintf(fid, 'Prostredi: 10x10, seed=42, %d epizod, klouzavy prumer = %d\n\n', ...
    pocet_epizod, okno);

fprintf(fid, '--- Experiment 1: ALPHA (gamma=0.9, decay 1.0->0.01) ---\n');
fprintf(fid, '%-10s %-15s %-10s\n', 'alpha', 'odmena_100', 'cas [s]');
fprintf(fid, '%s\n', repmat('-', 1, 38));
for i = 1:length(hodnoty_alpha)
    fprintf(fid, '%-10.2f %-+15.2f %-10.2f\n', ...
        hodnoty_alpha(i), prum_odmena_alpha(i), cas_alpha(i));
end

fprintf(fid, '\n--- Experiment 2: GAMMA (alpha=0.1, decay 1.0->0.01) ---\n');
fprintf(fid, '%-10s %-15s %-10s\n', 'gamma', 'odmena_100', 'cas [s]');
fprintf(fid, '%s\n', repmat('-', 1, 38));
for i = 1:length(hodnoty_gamma)
    fprintf(fid, '%-10.2f %-+15.2f %-10.2f\n', ...
        hodnoty_gamma(i), prum_odmena_gamma(i), cas_gamma(i));
end

fprintf(fid, '\n--- Experiment 3: EPSILON STRATEGIE (alpha=0.1, gamma=0.9) ---\n');
fprintf(fid, '%-22s %-15s %-10s\n', 'strategie', 'odmena_100', 'cas [s]');
fprintf(fid, '%s\n', repmat('-', 1, 50));
fprintf(fid, '%-22s %-+15.2f %-10.2f\n', 'konstantni 0.1', prum_eps_const, cas_eps_const);
fprintf(fid, '%-22s %-+15.2f %-10.2f\n', 'decay 1.0 -> 0.01', prum_eps_decay, cas_eps_decay);

% Shrnuti / interpretace v souboru.
fprintf(fid, '\n=== Strucna interpretace ===\n');
fprintf(fid, '- ALPHA: prilis nizka (0.01) = pomale ucenia, prilis vysoka (0.9) = nestabilita.\n');
fprintf(fid, '         Optimum kolem 0.1 - 0.5.\n');
fprintf(fid, '- GAMMA: nizka (0.5) = kratkozraky agent, slabe planovani; vysoka (0.99) =\n');
fprintf(fid, '         dalekozraky, ale pomalejsi konvergence. 0.9 je rozumny kompromis.\n');
fprintf(fid, '- EPS:   konstantni 0.1 = porad bloudi, nikdy nevyuzije naucene plne;\n');
fprintf(fid, '         decay = na zacatku exploruje, pak vyuziva - typicky vyhravala.\n');
fclose(fid);
fprintf('Ulozeno: vysledky/srovnani.txt\n');

fprintf('\n=== Hotovo. ===\n');
