% TEST_PROSTREDI Testovaci skript pro GridWorld.
%
% Workflow:
%   1) Reset prostredi a nastaveni seedu pro reprodukovatelnost
%   2) Vytvoreni mapy 10x10
%   3) Vykresleni mapy + heatmapa odmen (subplot 1x2)
%   4) Simulace 10 nahodnych kroku + logging
%   5) Vykresleni trajektorie pres mapu
%
% PROC: Tento skript overuje funkcnost prostredi pred trenovanim agenta.

clear; close all; clc;
% Pevny seed pro reprodukovatelnost.
% PROC: stejny seed = stejna mapa = porovnatelne vysledky
rng(42);

% Vytvoreni prostredi.
fprintf('=== GridWorld - test prostredi ===\n');
R = 10;
S = 10;
prostredi = vytvor_prostredi(R, S);

% Vypis informaci.
fprintf('Velikost mapy: %d x %d\n', R, S);
fprintf('Start: [%d, %d]\n', prostredi.start(1), prostredi.start(2));
fprintf('Cil:   [%d, %d]\n', prostredi.cil(1), prostredi.cil(2));
fprintf('Pocet pasti: %d\n', size(prostredi.pasti, 1));
fprintf('Pocet zdi: %d (%.1f%% pokryti)\n', ...
    sum(prostredi.mapa(:) == 1), ...
    100 * sum(prostredi.mapa(:) == 1) / (R*S));

% Vykresleni mapy a odmen (subplot 1x2).
% PROC: vedle sebe vidime strukturu sveta a hodnoty odmen
fig1 = figure('Position', [100, 100, 1100, 480]);
subplot(1, 2, 1);
vizualizuj_prostredi(prostredi);
title('Mapa prostredi (S=start, G=cil)');

subplot(1, 2, 2);
imagesc(prostredi.odmeny);
colormap(gca, parula);
colorbar;
axis equal tight;
set(gca, 'YDir', 'reverse');
xlabel('sloupec (s)');
ylabel('radek (r)');
title('Mapa odmen (step=-0.1, cil=+10, past=-10)');
% Cislene popisky odmen pro kazde pole.
for i = 1:R
    for j = 1:S
        if prostredi.mapa(i, j) ~= 1
            txt = sprintf('%.1f', prostredi.odmeny(i, j));
            text(j, i, txt, 'HorizontalAlignment', 'center', ...
                'FontSize', 7, 'Color', 'k');
        end
    end
end

saveas(fig1, fullfile('vysledky', 'gridworld_mapa.png'));
fprintf('Ulozeno: vysledky/gridworld_mapa.png\n');

% Take samostatne mapy pro pripad zvlast.
fig_mapa = figure('Position', [100, 100, 600, 500]);
vizualizuj_prostredi(prostredi);
saveas(fig_mapa, fullfile('vysledky', 'gridworld_odmeny.png'));
% Druha verze - jen heatmapa odmen.
fig_odm = figure('Position', [100, 100, 600, 500]);
imagesc(prostredi.odmeny);
colormap(gca, parula);
colorbar;
axis equal tight;
set(gca, 'YDir', 'reverse');
xlabel('sloupec (s)');
ylabel('radek (r)');
title('Mapa odmen');
saveas(fig_odm, fullfile('vysledky', 'gridworld_odmeny.png'));
fprintf('Ulozeno: vysledky/gridworld_odmeny.png\n');

% Simulace 10 nahodnych kroku.
% PROC: overime ze proved_akci spravne reaguje na akce
fprintf('\n=== Simulace 10 nahodnych kroku ===\n');
stav = prostredi.start;
trajektorie = zeros(11, 2);
trajektorie(1, :) = stav;
nazvy_akci = {'nahoru', 'dolu', 'doleva', 'doprava'};
celkova_odmena = 0;

for krok = 1:10
    akce = randi(4);
    [novy_stav, odmena, je_terminal] = proved_akci(prostredi, stav, akce);
    celkova_odmena = celkova_odmena + odmena;
    fprintf('Krok %2d: stav [%d,%d] -> akce=%-7s -> novy [%d,%d], r=%+.2f, term=%d\n', ...
        krok, stav(1), stav(2), nazvy_akci{akce}, ...
        novy_stav(1), novy_stav(2), odmena, je_terminal);
    stav = novy_stav;
    trajektorie(krok+1, :) = stav;
    if je_terminal
        fprintf('Dosazen terminalni stav v kroku %d.\n', krok);
        trajektorie = trajektorie(1:krok+1, :);
        break;
    end
end
fprintf('Celkova odmena za nahodnou trajektorii: %.2f\n', celkova_odmena);

% Vykresleni trajektorie pres mapu.
fig2 = figure('Position', [200, 200, 600, 550]);
vizualizuj_prostredi(prostredi);
hold on;
% Trajektorie jako linka.
plot(trajektorie(:, 2), trajektorie(:, 1), '-', ...
    'Color', [0.1 0.4 0.9], 'LineWidth', 2);
% Body trajektorie.
plot(trajektorie(:, 2), trajektorie(:, 1), 'o', ...
    'MarkerSize', 6, 'MarkerFaceColor', [0.1 0.4 0.9], ...
    'MarkerEdgeColor', 'k');
% Cislo kazdeho kroku.
for k = 1:size(trajektorie, 1)
    text(trajektorie(k, 2)+0.25, trajektorie(k, 1)-0.25, ...
        num2str(k-1), 'FontSize', 8, 'Color', [0 0 0.6]);
end
title('Trajektorie nahodne politiky (10 kroku)');
hold off;
saveas(fig2, fullfile('vysledky', 'test_pohyb.png'));
fprintf('Ulozeno: vysledky/test_pohyb.png\n');

fprintf('\n=== Hotovo. ===\n');
