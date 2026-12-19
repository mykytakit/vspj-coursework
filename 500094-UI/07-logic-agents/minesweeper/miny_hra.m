% MINY_HRA - Hlavni skript pro hru Miny (Minesweeper)
%
% Faze 1: Hrac hraje rucne pres GUI (ginput)
% Faze 2: Agent hraje na stejnem zadani
% Faze 3: Porovnani statistik hrace a agenta
%
% Ovladani:
%   Levy klik (button 1): odkryj pole
%   Pravy klik (button 3): pridej/odeber vlajku

clear; clc; close all;

% =============================================
% INICIALIZACE
% =============================================
N = 9; M = 9; pocet_min = 10;
fprintf('=== MINY (Minesweeper) %dx%d, %d min ===\n', N, M, pocet_min);

% Vygenerovani hry - ulozit zadani pro pozdejsi prehrani agentem
miny_zadani = generuj_miny(N, M, pocet_min);
miny = miny_zadani;  % Kopie pro hrace

% Zapnuti logu
diary('vystup.txt');
fprintf('Hra Miny zahajena: %s\n', datestr(now));
fprintf('Mrizka: %dx%d, Pocet min: %d\n\n', N, M, pocet_min);

% =============================================
% FAZE 1: HRAC
% =============================================
fprintf('--- FAZE 1: HRAC ---\n');
figure('Name', 'Miny - Hrac', 'NumberTitle', 'off', 'Position', [100, 100, 600, 600]);
vizualizuj_miny(miny);

% Ulozeni screenshotu zacatku
saveas(gcf, 'screenshot_zacatek.png');

% Statistiky hrace
stat_hrac.tahy = 0;
stat_hrac.flood_fill = 0;
stat_hrac.vysledek = 'Nedokonceno';

tic;  % Spusteni casovace

hra_bezi = true;
while hra_bezi
    try
        [x, y, button] = ginput(1);
    catch
        % Okno zavreno
        break;
    end

    % Prevod souradnic (ginput vraci [sloupec, radek])
    sloupec = round(x);
    radek = round(y);

    % Kontrola hranic
    if radek < 1 || radek > N || sloupec < 1 || sloupec > M
        continue;
    end

    if button == 1
        % Levy klik - odkryj pole
        odkrytych_pred = sum(miny.odkryto(:));
        [miny, vysledek] = odkryj_pole(miny, radek, sloupec);
        odkrytych_po = sum(miny.odkryto(:));
        novy_odkryty = odkrytych_po - odkrytych_pred;

        stat_hrac.tahy = stat_hrac.tahy + 1;

        if novy_odkryty > 1
            stat_hrac.flood_fill = stat_hrac.flood_fill + novy_odkryty;
            fprintf('Tah %d: odkryto pole [%d,%d], hodnota = %d (flood-fill: %d poli)\n', ...
                stat_hrac.tahy, radek, sloupec, miny.pole(radek, sloupec), novy_odkryty);
        else
            fprintf('Tah %d: odkryto pole [%d,%d], hodnota = %d\n', ...
                stat_hrac.tahy, radek, sloupec, miny.pole(radek, sloupec));
        end

        % Aktualizace vizualizace
        vizualizuj_miny(miny);

        if vysledek == -1
            title('PROHRA! Mina!');
            stat_hrac.vysledek = 'Prohra';
            hra_bezi = false;
        elseif vysledek == 1
            title('VYHRA! Vse odkryto!');
            stat_hrac.vysledek = 'Vyhra';
            hra_bezi = false;
        end

    elseif button == 3
        % Pravy klik - vlajka
        if ~miny.odkryto(radek, sloupec)
            miny.vlajky(radek, sloupec) = ~miny.vlajky(radek, sloupec);
            if miny.vlajky(radek, sloupec)
                fprintf('Vlajka pridana na [%d,%d]\n', radek, sloupec);
            else
                fprintf('Vlajka odebrana z [%d,%d]\n', radek, sloupec);
            end
            vizualizuj_miny(miny);
        end
    end
end

stat_hrac.cas = toc;

% Spocitat spravne vlajky
spravne_vlajky = sum(miny.vlajky(:) & (miny_zadani.pole(:) == -1));

% Ulozeni screenshotu prubeh a konec
saveas(gcf, 'screenshot_prubeh.png');
vizualizuj_miny(miny);
saveas(gcf, 'screenshot_konec.png');

fprintf('\nHrac dokoncil: %s, tahy: %d, cas: %.2f s\n', ...
    stat_hrac.vysledek, stat_hrac.tahy, stat_hrac.cas);
fprintf('Spravne vlajky: %d/%d\n\n', spravne_vlajky, pocet_min);

% =============================================
% FAZE 2: AGENT
% =============================================
fprintf('--- FAZE 2: AGENT ---\n');

% Obnovit zadani do pocatecniho stavu
miny_ag = miny_zadani;
miny_ag.odkryto = false(N, M);
miny_ag.vlajky = false(N, M);

figure('Name', 'Miny - Agent', 'NumberTitle', 'off', 'Position', [750, 100, 600, 600]);

stat_agent.tahy = 0;
stat_agent.flood_fill = 0;
stat_agent.vysledek = 'Nedokonceno';

tic;  % Spusteni casovace agenta

% Prvni tah - nahodny bezpecny vyber (pole bez miny)
bezpecne_pole = find(miny_ag.pole(:) ~= -1);
prvni = bezpecne_pole(randi(length(bezpecne_pole)));
[pr, ps] = ind2sub([N, M], prvni);

odkrytych_pred = sum(miny_ag.odkryto(:));
[miny_ag, ~] = odkryj_pole(miny_ag, pr, ps);
odkrytych_po = sum(miny_ag.odkryto(:));

stat_agent.tahy = stat_agent.tahy + 1;
stat_agent.flood_fill = stat_agent.flood_fill + max(0, odkrytych_po - odkrytych_pred - 1);
fprintf('Agent tah %d: odkryto pole [%d,%d]\n', stat_agent.tahy, pr, ps);

agent_hra_bezi = true;
while agent_hra_bezi
    % Spustit logickeho agenta
    [bezpecna, miny_nalezene] = miny_agent(miny_ag);

    % Oznacit nalezene miny vlajkami
    if ~isempty(miny_nalezene)
        for k = 1:size(miny_nalezene, 1)
            mi = miny_nalezene(k, 1);
            mj = miny_nalezene(k, 2);
            if ~miny_ag.vlajky(mi, mj)
                miny_ag.vlajky(mi, mj) = true;
                fprintf('Agent: mina nalezena na [%d,%d]\n', mi, mj);
            end
        end
    end

    % Odkryt bezpecna pole
    neco_odkryto = false;
    if ~isempty(bezpecna)
        for k = 1:size(bezpecna, 1)
            bi = bezpecna(k, 1);
            bj = bezpecna(k, 2);
            if ~miny_ag.odkryto(bi, bj) && ~miny_ag.vlajky(bi, bj)
                odkrytych_pred = sum(miny_ag.odkryto(:));
                [miny_ag, vysledek] = odkryj_pole(miny_ag, bi, bj);
                odkrytych_po = sum(miny_ag.odkryto(:));
                ff = max(0, odkrytych_po - odkrytych_pred - 1);
                stat_agent.flood_fill = stat_agent.flood_fill + ff;
                stat_agent.tahy = stat_agent.tahy + 1;
                neco_odkryto = true;

                fprintf('Agent tah %d: bezpecne pole [%d,%d]', stat_agent.tahy, bi, bj);
                if ff > 0
                    fprintf(' (flood-fill: %d poli)', ff + 1);
                end
                fprintf('\n');

                if vysledek == 1
                    stat_agent.vysledek = 'Vyhra';
                    agent_hra_bezi = false;
                    break;
                elseif vysledek == -1
                    stat_agent.vysledek = 'Prohra';
                    agent_hra_bezi = false;
                    break;
                end
            end
        end
    end

    if ~agent_hra_bezi
        break;
    end

    % Pokud agent nema jisty tah - nahodny vyber
    if ~neco_odkryto
        neodkryte = find(~miny_ag.odkryto(:) & ~miny_ag.vlajky(:));
        if isempty(neodkryte)
            % Vsechna pole odkryta nebo oznacena
            pole_bez_min = miny_ag.pole ~= -1;
            if all(miny_ag.odkryto(pole_bez_min))
                stat_agent.vysledek = 'Vyhra';
            end
            agent_hra_bezi = false;
            break;
        end

        % Nahodny vyber
        nahodny = neodkryte(randi(length(neodkryte)));
        [nr, ns] = ind2sub([N, M], nahodny);
        fprintf('Agent tah %d: NAHODNY vyber [%d,%d] (zadna jista dedukce)\n', ...
            stat_agent.tahy + 1, nr, ns);

        odkrytych_pred = sum(miny_ag.odkryto(:));
        [miny_ag, vysledek] = odkryj_pole(miny_ag, nr, ns);
        odkrytych_po = sum(miny_ag.odkryto(:));
        ff = max(0, odkrytych_po - odkrytych_pred - 1);

        stat_agent.tahy = stat_agent.tahy + 1;
        stat_agent.flood_fill = stat_agent.flood_fill + ff;

        if vysledek == -1
            stat_agent.vysledek = 'Prohra';
            agent_hra_bezi = false;
        elseif vysledek == 1
            stat_agent.vysledek = 'Vyhra';
            agent_hra_bezi = false;
        end
    end

    % Kontrola vyhry
    pole_bez_min = miny_ag.pole ~= -1;
    if all(miny_ag.odkryto(pole_bez_min))
        stat_agent.vysledek = 'Vyhra';
        agent_hra_bezi = false;
    end
end

stat_agent.cas = toc;

% Spravne vlajky agenta
agent_spravne_vlajky = sum(miny_ag.vlajky(:) & (miny_zadani.pole(:) == -1));

vizualizuj_miny(miny_ag);
title(sprintf('Agent: %s', stat_agent.vysledek));
saveas(gcf, 'screenshot_agent_konec.png');

fprintf('\nAgent dokoncil: %s, tahy: %d, cas: %.4f s\n', ...
    stat_agent.vysledek, stat_agent.tahy, stat_agent.cas);
fprintf('Spravne vlajky: %d/%d\n\n', agent_spravne_vlajky, pocet_min);

% =============================================
% FAZE 3: POROVNANI
% =============================================
fprintf('============================================\n');
fprintf('       POROVNANI: HRAC vs. AGENT\n');
fprintf('============================================\n');
fprintf('                 | Hrac       | Agent\n');
fprintf('--------------------------------------------\n');
fprintf('Pocet tahu       | %-10d | %d\n', stat_hrac.tahy, stat_agent.tahy);
fprintf('Cas (s)          | %-10.2f | %.4f\n', stat_hrac.cas, stat_agent.cas);
fprintf('Vysledek         | %-10s | %s\n', stat_hrac.vysledek, stat_agent.vysledek);
fprintf('Flood-fill odkryti| %-10d | %d\n', stat_hrac.flood_fill, stat_agent.flood_fill);
fprintf('Vlajky spravne   | %-10s | %d/%d\n', ...
    sprintf('%d/%d', spravne_vlajky, pocet_min), agent_spravne_vlajky, pocet_min);
fprintf('============================================\n');

diary off;
fprintf('\nVystupy ulozeny: screenshot_*.png, vystup.txt\n');
