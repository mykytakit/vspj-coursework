% SPUSTENI_VIZUALIZACI Hlavni skript pro vizualizaci naucene politiky.
%
% Workflow:
%   1) Nacti Q-tabulku z Q-learningu
%   2) Vykresli sipky politiky
%   3) Vykresli 4 heatmapy Q-hodnot
%   4) Vytvor GIF animaci epizody

clear; close all; clc;

fprintf('=== Vizualizace naucene politiky ===\n');

% Pripojeni cest k funkcim z ostatnich slozek.
% PROC: vizualizuj_prostredi a proved_akci jsou ve slozce gridworld
addpath(fullfile('..', 'environment'));

% Nacteni naucene Q-tabulky a prostredi.
% PROC: pouzivame stejne prostredi jako pri treninku (zajistuje konzistenci)
qtab_path = fullfile('..', 'q-learning', 'vysledky', 'qtabulka.mat');
if ~exist(qtab_path, 'file')
    error('Soubor %s neexistuje. Spustte nejdrive test_qlearning.m', qtab_path);
end
S_data = load(qtab_path, 'Q', 'prostredi');
Q = S_data.Q;
prostredi = S_data.prostredi;

[R, S] = size(prostredi.mapa);
fprintf('Nactena Q-tabulka [%d x %d x 4] a prostredi.\n', R, S);

% 1) Sipky politiky.
fprintf('\n1) Sipky politiky...\n');
fig1 = figure('Position', [100, 100, 700, 600]);
vizualizuj_policy(prostredi, Q);
saveas(fig1, fullfile('vysledky', 'policy_sipky.png'));
fprintf('   Ulozeno: vysledky/policy_sipky.png\n');

% 2) Heatmapy Q-hodnot per akce.
fprintf('\n2) Heatmapy Q-hodnot per akce...\n');
fig2 = figure('Position', [100, 100, 1100, 900]);
vizualizuj_q_tabulku(Q);
saveas(fig2, fullfile('vysledky', 'q_heatmap_per_akce.png'));
fprintf('   Ulozeno: vysledky/q_heatmap_per_akce.png\n');

% 3) GIF animace.
fprintf('\n3) GIF animace...\n');
gif_path = fullfile('vysledky', 'animace.gif');
animace_epizody(prostredi, Q, gif_path);

fprintf('\n=== Hotovo. ===\n');
