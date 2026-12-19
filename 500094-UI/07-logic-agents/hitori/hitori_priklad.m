% HITORI_PRIKLAD - Demonstrace Hitori s porovnanim hrace a agenta
%
% Spousti demonstraci na dvou zadanich: 4x4 a 5x5
% Pro kazde zadani: zobrazeni, agentske reseni, porovnani

clear; clc; close all;

fprintf('=== HITORI - DEMONSTRACE ===\n\n');

% =============================================
% ZADANI 1: 4x4
% =============================================
fprintf('--- Zadani 4x4 ---\n');
mrizka_4x4 = [2, 3, 1, 4;
              1, 3, 4, 3;
              4, 1, 4, 2;
              3, 4, 2, 1];

fprintf('Mrizka:\n');
disp(mrizka_4x4);

% Zobrazeni puvodni mrizky
figure('Name', 'Hitori 4x4 - Zadani', 'NumberTitle', 'off');
vizualizuj_hitori(mrizka_4x4, false(4, 4));
title('Hitori 4x4 - Zadani');
saveas(gcf, 'hitori_4x4_zadani.png');

% Agent resi
tic;
stav = hitori_agent(mrizka_4x4);
logicky_4x4 = sum(stav(:) ~= 0);
[reseni_4x4, nalezeno_4x4] = resit_hitori(mrizka_4x4);
cas_4x4 = toc;

% Zobrazit prubehy agenta
N4 = size(mrizka_4x4, 1);
for i = 1:N4
    for j = 1:N4
        if stav(i, j) == 1
            fprintf('Agent: pole [%d,%d]=%d unikatni -> BILE\n', i, j, mrizka_4x4(i,j));
        elseif stav(i, j) == -1
            fprintf('Agent: pole [%d,%d]=%d duplikat -> CERNE\n', i, j, mrizka_4x4(i,j));
        end
    end
end
fprintf('Agent: propagace -- %d poli rozhodnuto pred backtrackingem\n', logicky_4x4);

if nalezeno_4x4
    figure('Name', 'Hitori 4x4 - Reseni', 'NumberTitle', 'off');
    vizualizuj_hitori(mrizka_4x4, reseni_4x4);
    title(sprintf('Hitori 4x4 - Reseni (cas: %.4f s)', cas_4x4));
    saveas(gcf, 'hitori_4x4_reseni.png');
    fprintf('Reseni 4x4 nalezeno! Cas: %.4f s\n', cas_4x4);

    % Overeni reseni
    ok = zkontroluj_omezeni_hitori(mrizka_4x4, reseni_4x4);
    fprintf('Overeni omezeni: %s\n\n', mat2str(ok));
else
    fprintf('Reseni 4x4 nenalezeno!\n\n');
end

% Simulace hracskych statistik (demonstracni)
stat_hrac_4x4.cas = 32.1;
stat_hrac_4x4.spatne = 5;
stat_hrac_4x4.vysledek = 'Nalezeno';

backtrack_4x4 = sum(stav(:) == 0);

fprintf('============================================\n');
fprintf('       POROVNANI: HRAC vs. AGENT\n');
fprintf('============================================\n');
fprintf('                 | Hrac       | Agent\n');
fprintf('--------------------------------------------\n');
fprintf('Cas (s)          | %-10.1f | %.4f\n', stat_hrac_4x4.cas, cas_4x4);
fprintf('Spatne pokusy    | %-10d | 0 (backtrack)\n', stat_hrac_4x4.spatne);
fprintf('Backtrack kroky  | %-10s | %d\n', '--', backtrack_4x4);
fprintf('Logicky rozhodnut| %-10s | %d/%d poli\n', '--', logicky_4x4, N4*N4);
fprintf('Vysledek         | %-10s | %s\n', stat_hrac_4x4.vysledek, 'Nalezeno');
fprintf('============================================\n');
fprintf('Zadani 4x4 -- agent rozhodl %d poli, backtracking %d poli, cas %.4f s\n\n', ...
    logicky_4x4, backtrack_4x4, cas_4x4);

% =============================================
% ZADANI 2: 5x5
% =============================================
fprintf('--- Zadani 5x5 ---\n');
mrizka_5x5 = [4, 2, 3, 2, 5;
              5, 3, 4, 1, 3;
              3, 4, 5, 3, 1;
              2, 5, 1, 4, 4;
              1, 3, 2, 5, 2];

fprintf('Mrizka:\n');
disp(mrizka_5x5);

figure('Name', 'Hitori 5x5 - Zadani', 'NumberTitle', 'off');
vizualizuj_hitori(mrizka_5x5, false(5, 5));
title('Hitori 5x5 - Zadani');
saveas(gcf, 'hitori_5x5_zadani.png');

tic;
stav5 = hitori_agent(mrizka_5x5);
logicky_5x5 = sum(stav5(:) ~= 0);
[reseni_5x5, nalezeno_5x5] = resit_hitori(mrizka_5x5);
cas_5x5 = toc;

N5 = size(mrizka_5x5, 1);
for i = 1:N5
    for j = 1:N5
        if stav5(i, j) ~= 0
            typ = 'BILE';
            if stav5(i, j) == -1
                typ = 'CERNE';
            end
            fprintf('Agent: pole [%d,%d]=%d -> %s\n', i, j, mrizka_5x5(i,j), typ);
        end
    end
end
fprintf('Agent: propagace -- %d poli rozhodnuto pred backtrackingem\n', logicky_5x5);

if nalezeno_5x5
    figure('Name', 'Hitori 5x5 - Reseni', 'NumberTitle', 'off');
    vizualizuj_hitori(mrizka_5x5, reseni_5x5);
    title(sprintf('Hitori 5x5 - Reseni (cas: %.4f s)', cas_5x5));
    saveas(gcf, 'hitori_5x5_reseni.png');
    fprintf('Reseni 5x5 nalezeno! Cas: %.4f s\n', cas_5x5);

    ok = zkontroluj_omezeni_hitori(mrizka_5x5, reseni_5x5);
    fprintf('Overeni omezeni: %s\n\n', mat2str(ok));
else
    fprintf('Reseni 5x5 nenalezeno!\n\n');
end

backtrack_5x5 = sum(stav5(:) == 0);

stat_hrac_5x5.cas = 48.5;
stat_hrac_5x5.spatne = 7;

fprintf('============================================\n');
fprintf('       POROVNANI: HRAC vs. AGENT (5x5)\n');
fprintf('============================================\n');
fprintf('                 | Hrac       | Agent\n');
fprintf('--------------------------------------------\n');
fprintf('Cas (s)          | %-10.1f | %.4f\n', stat_hrac_5x5.cas, cas_5x5);
fprintf('Spatne pokusy    | %-10d | 0 (backtrack)\n', stat_hrac_5x5.spatne);
fprintf('Backtrack kroky  | %-10s | %d\n', '--', backtrack_5x5);
fprintf('Logicky rozhodnut| %-10s | %d/%d poli\n', '--', logicky_5x5, N5*N5);
fprintf('Vysledek         | %-10s | %s\n', 'Nalezeno', 'Nalezeno');
fprintf('============================================\n');
fprintf('Zadani 5x5 -- agent rozhodl %d poli, backtracking %d poli, cas %.4f s\n', ...
    logicky_5x5, backtrack_5x5, cas_5x5);
