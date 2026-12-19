% RUN_15PUZZLE Rozsireni A* na 15-puzzle (4x4)
% Porovnani slozitosti: 8-puzzle vs 15-puzzle
% Casovy limit: 60 sekund na instanci

clear; clc;
rng(42);

CASOVY_LIMIT = 60;  % sekund
cilovy_stav = [1,2,3,4, 5,6,7,8, 9,10,11,12, 13,14,15,0];

fprintf('============================================================\n');
fprintf(' A* na 15-puzzle (4x4 mrízka)\n');
fprintf(' Casovy limit: %d sekund na instanci\n', CASOVY_LIMIT);
fprintf('============================================================\n\n');

fprintf('Cilovy stav:\n');
disp(reshape(cilovy_stav, 4, 4)');

% -------------------------------------------------------
% Generuj 3 instance a resis
N = 3;
instance15 = cell(N, 1);
vysledky15 = zeros(N, 3);  % [delka, expandovane, cas]
timeouty   = false(N, 1);

fprintf('\nGeneruji a resim %d instance 15-puzzle...\n\n', N);

for i = 1:N
    fprintf('--- Instance %d ---\n', i);
    [poc, cil] = generuj_puzzle15();
    instance15{i} = poc;

    fprintf('Pocatecni stav:\n');
    disp(reshape(poc, 4, 4)');

    fprintf('Spoustim A* (Manhattan, limit %ds)...\n', CASOVY_LIMIT);
    [res, exp, t, tout] = astar_puzzle15(poc, cilovy_stav, CASOVY_LIMIT);

    timeouty(i) = tout;
    vysledky15(i, 2) = exp;
    vysledky15(i, 3) = t;

    if tout
        vysledky15(i, 1) = NaN;
        fprintf('  Vysledek:    TIMEOUT (> %ds)\n', CASOVY_LIMIT);
    else
        vysledky15(i, 1) = length(res) - 1;
        fprintf('  Delka reseni:    %d tahu\n', vysledky15(i,1));
    end
    fprintf('  Expandovano:     %d uzlu\n', exp);
    fprintf('  Cas:             %.3f s\n\n', t);
end

% -------------------------------------------------------
% Srovnani 8-puzzle vs 15-puzzle
fprintf('============================================================\n');
fprintf(' SROVNANI SLOZITOSTI\n');
fprintf('============================================================\n\n');

fprintf('Stavovy prostor:\n');
fprintf('  8-puzzle  (3x3):  9!/2  = %d stavu\n', factorial(9)/2);
fprintf('  15-puzzle (4x4): 16!/2  = %.2e stavu\n', factorial(16)/2);
fprintf('  Pomer:           %.0fx vice stavu\n\n', (factorial(16)/2) / (factorial(9)/2));

fprintf('Vysledky 15-puzzle (tato sada instanci):\n');
fprintf('%-10s | %-15s | %-18s | %-10s\n', 'Instance', 'Delka reseni', 'Expandovano uzlu', 'Cas (s)');
fprintf('%s\n', repmat('-', 1, 62));
for i = 1:N
    if timeouty(i)
        fprintf('%-10d | %-15s | %-18d | %-10.3f  [TIMEOUT]\n', ...
            i, 'TIMEOUT', vysledky15(i,2), vysledky15(i,3));
    else
        fprintf('%-10d | %-15d | %-18d | %-10.3f\n', ...
            i, vysledky15(i,1), vysledky15(i,2), vysledky15(i,3));
    end
end

% -------------------------------------------------------
% Vizualizace pocatecniho stavu prvni instance
figure('Position', [100 100 500 500]);
poc = instance15{1};
mat = reshape(poc, 4, 4)';
hold on; axis off; axis equal;
title('15-puzzle: pocatecni stav instance 1', 'FontSize', 13, 'FontWeight', 'bold');

for r = 1:4
    for s = 1:4
        val = mat(r, s);
        fc = [0.3 0.3 0.3];
        if val ~= 0; fc = [0.93 0.93 0.93]; end
        rectangle('Position', [s-1, 4-r, 1, 1], ...
            'FaceColor', fc, 'EdgeColor', [0.2 0.2 0.2], 'LineWidth', 2);
        if val ~= 0
            text(s-0.5, 4-r+0.5, num2str(val), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                'FontSize', 18, 'FontWeight', 'bold', 'Color', [0.1 0.1 0.1]);
        end
    end
end
xlim([0 4]); ylim([0 4]);
saveas(gcf, 'vysledky/15puzzle_stav.png');
fprintf('\nGraf ulozen: vysledky/15puzzle_stav.png\n');

% -------------------------------------------------------
fprintf('\n============================================================\n');
fprintf(' DISKUZE: Proc je 15-puzzle dramaticky tezsi?\n');
fprintf('============================================================\n\n');
fprintf('1) VELIKOST STAVOVEHO PROSTORU:\n');
fprintf('   8-puzzle:  181 440 dosazitelnych stavu\n');
fprintf('   15-puzzle: ~10^13 dosazitelnych stavu\n');
fprintf('   To je ~55 milionu-krat vice stavu.\n\n');
fprintf('2) VETVENNI FAKTOR:\n');
fprintf('   8-puzzle:  prumerne ~2.67 nasledovniku na uzel\n');
fprintf('   15-puzzle: prumerne ~3    nasledovniku na uzel\n');
fprintf('   Zdanlive maly rozdil, ale pri hloubce 50 tahu:\n');
fprintf('   8-puzzle:  2.67^50 ~ 2*10^20 uzlu v nejhorsim pripade\n');
fprintf('   15-puzzle: 3^50   ~ 7*10^23 uzlu v nejhorsim pripade\n\n');
fprintf('3) DELKA OPTIMALNIHO RESENI:\n');
fprintf('   8-puzzle:  max ~31 tahu\n');
fprintf('   15-puzzle: max ~80 tahu (Ratner & Warmuth, 1986)\n');
fprintf('   Delsi cesta -> A* musi prozkoumavat vetsi hloubku stromu.\n\n');
fprintf('4) ROLE HEURISTIKY:\n');
fprintf('   Manhattan distance je stale pripustna, ale mene presna\n');
fprintf('   relativne k 15-puzzle. Pro 15-puzzle by silnejsi heuristika\n');
fprintf('   (napr. Walking Distance nebo Pattern Database) dramaticky\n');
fprintf('   snizila pocet expandovanych uzlu.\n');
fprintf('   Silnejsi h(n) -> mene uzlu expandovano -> rychlejsi reseni.\n\n');
fprintf('Dokonceno.\n');
