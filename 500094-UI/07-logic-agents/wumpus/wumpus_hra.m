% WUMPUS_HRA - Hlavni skript pro hru Wumpus World (hracska faze)
%
% Ovladani klavesnici:
%   W - posun dopredu
%   A - otoceni vlevo
%   D - otoceni vpravo
%   G - vzit zlato
%   Q - vzdat se

clear; clc; close all;

% =============================================
% INICIALIZACE
% =============================================
N = 5;
fprintf('=== WUMPUS WORLD %dx%d ===\n', N, N);

svet = init_wumpus_world(N);
svet_zadani = svet;  % Ulozit pro agenta

fprintf('Svet vygenerovan:\n');
fprintf('Wumpus: [%d,%d]\n', svet.wumpus_pozice(1), svet.wumpus_pozice(2));
fprintf('Zlato: [%d,%d]\n', svet.zlato_pozice(1), svet.zlato_pozice(2));
fprintf('Jamy: ');
[jr, js] = find(svet.jamy);
for k = 1:length(jr)
    fprintf('[%d,%d] ', jr(k), js(k));
end
fprintf('\n\n');

% =============================================
% FAZE 1: HRAC
% =============================================
fprintf('--- FAZE 1: HRAC ---\n');
fprintf('Ovladani: W=dopredu, A=vlevo, D=vpravo, G=vzit zlato, Q=konec\n\n');

fig = figure('Name', 'Wumpus World - Hrac', 'NumberTitle', 'off', 'Position', [100, 100, 600, 600]);

stat_hrac.kroky = 0;
stat_hrac.vysledek = 'Nedokonceno';
stat_hrac.nasel_zlato = false;
stat_hrac.prezil = true;
prozkoumana = false(N, N);
prozkoumana(1, 1) = true;

% Zobrazeni (hrac vidi jen svou pozici)
vizualizuj_wumpus(svet, [], false);
title(sprintf('Hrac na [%d,%d], smer: %s', svet.agent_pozice(1), svet.agent_pozice(2), svet.agent_smer));

% Pocatecni percepce
percept = vnimej(svet, svet.agent_pozice);
fprintf('Pozice [%d,%d]: zapach=%d, vanek=%d, lesk=%d\n', ...
    svet.agent_pozice(1), svet.agent_pozice(2), percept.zapach, percept.vanek, percept.lesk);

saveas(gcf, 'screenshot_zacatek.png');

tic;
hra_bezi = true;

while hra_bezi
    try
        waitforbuttonpress;
        key = get(fig, 'CurrentCharacter');
    catch
        break;
    end

    poz = svet.agent_pozice;
    smer = svet.agent_smer;

    switch lower(key)
        case 'w'
            % Posun dopredu
            nova_poz = poz;
            switch smer
                case 'sever', nova_poz(1) = poz(1) - 1;
                case 'jih',   nova_poz(1) = poz(1) + 1;
                case 'vychod',nova_poz(2) = poz(2) + 1;
                case 'zapad', nova_poz(2) = poz(2) - 1;
            end

            if nova_poz(1) >= 1 && nova_poz(1) <= N && nova_poz(2) >= 1 && nova_poz(2) <= N
                svet.agent_pozice = nova_poz;
                stat_hrac.kroky = stat_hrac.kroky + 1;
                prozkoumana(nova_poz(1), nova_poz(2)) = true;

                % Kontrola nebezpeci
                if isequal(nova_poz, svet.wumpus_pozice) && svet.wumpus_ziv
                    fprintf('Krok %d: DOPREDU -> [%d,%d] - WUMPUS! SMRT!\n', stat_hrac.kroky, nova_poz(1), nova_poz(2));
                    stat_hrac.vysledek = 'Smrt (Wumpus)';
                    stat_hrac.prezil = false;
                    hra_bezi = false;
                elseif svet.jamy(nova_poz(1), nova_poz(2))
                    fprintf('Krok %d: DOPREDU -> [%d,%d] - JAMA! SMRT!\n', stat_hrac.kroky, nova_poz(1), nova_poz(2));
                    stat_hrac.vysledek = 'Smrt (Jama)';
                    stat_hrac.prezil = false;
                    hra_bezi = false;
                else
                    percept = vnimej(svet, nova_poz);
                    fprintf('Krok %d: DOPREDU -> [%d,%d], zapach=%d, vanek=%d, lesk=%d\n', ...
                        stat_hrac.kroky, nova_poz(1), nova_poz(2), percept.zapach, percept.vanek, percept.lesk);
                end
            else
                fprintf('NARAZ do zdi!\n');
            end

        case 'a'
            % Otoceni vlevo
            poradi = {'sever', 'zapad', 'jih', 'vychod'};
            idx = find(strcmp(poradi, smer));
            svet.agent_smer = poradi{mod(idx, 4) + 1};
            fprintf('VLEVO -> smer: %s\n', svet.agent_smer);

        case 'd'
            % Otoceni vpravo
            poradi = {'sever', 'vychod', 'jih', 'zapad'};
            idx = find(strcmp(poradi, smer));
            svet.agent_smer = poradi{mod(idx, 4) + 1};
            fprintf('VPRAVO -> smer: %s\n', svet.agent_smer);

        case 'g'
            % Vzit zlato
            if ~svet.zlato_vzato && isequal(poz, svet.zlato_pozice)
                svet.zlato_vzato = true;
                stat_hrac.nasel_zlato = true;
                stat_hrac.vysledek = 'Nasel zlato!';
                fprintf('ZLATO VZATO na [%d,%d]!\n', poz(1), poz(2));
                hra_bezi = false;
            else
                fprintf('Zadne zlato na teto pozici.\n');
            end

        case 'q'
            fprintf('Hrac se vzdal.\n');
            stat_hrac.vysledek = 'Vzdal se';
            hra_bezi = false;
    end

    vizualizuj_wumpus(svet, [], false);
    title(sprintf('Hrac na [%d,%d], smer: %s', svet.agent_pozice(1), svet.agent_pozice(2), svet.agent_smer));
end

stat_hrac.cas = toc;
stat_hrac.prozkoumana = sum(prozkoumana(:));

saveas(gcf, 'screenshot_hrac_konec.png');
fprintf('\nHrac: kroky=%d, cas=%.2f s, vysledek=%s, prozkoumano=%d/%d\n\n', ...
    stat_hrac.kroky, stat_hrac.cas, stat_hrac.vysledek, stat_hrac.prozkoumana, N*N);

% Ulozit statistiky pro porovnani (pouzije se v wumpus_simulace)
save('stat_hrac_wumpus.mat', 'stat_hrac', 'svet_zadani');
fprintf('Statistiky hrace ulozeny do stat_hrac_wumpus.mat\n');
fprintf('Pro spusteni agenta a porovnani spuste: wumpus_simulace\n');
