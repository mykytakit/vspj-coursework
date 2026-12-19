% WUMPUS_SIMULACE - Faze agenta + porovnani hrac vs. agent
%
% Pouziti:
% 1) Nejdriv spustte wumpus_hra.m (ulozi stat_hrac_wumpus.mat)
% 2) Potom spustte tento skript pro agenta na stejnem svete

clear; clc; close all;

% =============================================
% NACTENI ZADANI A STATISTIK HRACE
% =============================================
if exist('stat_hrac_wumpus.mat', 'file')
    data = load('stat_hrac_wumpus.mat');
    if isfield(data, 'svet_zadani')
        svet = data.svet_zadani;
    else
        svet = init_wumpus_world(5);
    end

    if isfield(data, 'stat_hrac')
        stat_hrac = data.stat_hrac;
    else
        stat_hrac = struct();
    end
else
    fprintf('Soubor stat_hrac_wumpus.mat nebyl nalezen.\n');
    fprintf('Spoustim jen agentskou fazi na novem svete.\n\n');
    svet = init_wumpus_world(5);
    stat_hrac = struct();
end

% Reset do pocatecniho stavu (stejne zadani)
svet.agent_pozice = [1, 1];
svet.agent_smer = 'vychod';
svet.zlato_vzato = false;
svet.wumpus_ziv = true;

N = svet.N;
max_kroku = 100;

% =============================================
% INICIALIZACE KB AGENTA
% =============================================
kb.navstivena = false(N, N);
kb.bezpecna = false(N, N);
kb.mozny_wumpus = false(N, N);
kb.mozna_jama = false(N, N);

kb.navstivena(1, 1) = true;
kb.bezpecna(1, 1) = true;

stat_agent.kroky = 0;
stat_agent.vysledek = 'Limit kroku';
stat_agent.nasel_zlato = false;
stat_agent.prezil = true;

fprintf('=== WUMPUS SIMULACE: AGENT ===\n');
fprintf('Wumpus: [%d,%d], Zlato: [%d,%d]\n', ...
    svet.wumpus_pozice(1), svet.wumpus_pozice(2), svet.zlato_pozice(1), svet.zlato_pozice(2));

figure('Name', 'Wumpus World - Agent', 'NumberTitle', 'off', 'Position', [100, 100, 650, 650]);
vizualizuj_wumpus(svet, kb, false);
title('Agent - zacatek');
saveas(gcf, 'screenshot_agent_zacatek.png');

% =============================================
% FAZE 2: AGENT
% =============================================
tic;
for krok = 1:max_kroku
    poz = svet.agent_pozice;
    percept = vnimej(svet, poz);

    % Aktualizace KB z aktualniho vjemu
    kb = aktualizuj_kb(kb, poz, percept);

    % Naplanovat akci
    akce = naplanov_akci(svet, kb);

    fprintf('Krok %d: Pozice [%d,%d], smer=%s | percept(z=%d,v=%d,l=%d) | akce=%s\n', ...
        krok, poz(1), poz(2), svet.agent_smer, percept.zapach, percept.vanek, percept.lesk, akce);

    % Provedeni akce
    switch akce
        case 'VZIT_ZLATO'
            if ~svet.zlato_vzato && isequal(svet.agent_pozice, svet.zlato_pozice)
                svet.zlato_vzato = true;
                stat_agent.nasel_zlato = true;
                stat_agent.vysledek = 'Nasel zlato';
                stat_agent.kroky = krok;
                break;
            end

        case 'VLEVO'
            svet.agent_smer = otoc_vlevo(svet.agent_smer);

        case 'VPRAVO'
            svet.agent_smer = otoc_vpravo(svet.agent_smer);

        otherwise % DOPREDU
            nova_poz = krok_dopredu(svet.agent_pozice, svet.agent_smer);

            if nova_poz(1) < 1 || nova_poz(1) > N || nova_poz(2) < 1 || nova_poz(2) > N
                % NARAZ - zustava na miste
            else
                svet.agent_pozice = nova_poz;

                % Smrt na nebezpecnem poli
                if isequal(nova_poz, svet.wumpus_pozice) && svet.wumpus_ziv
                    stat_agent.prezil = false;
                    stat_agent.vysledek = 'Smrt (Wumpus)';
                    stat_agent.kroky = krok;
                    break;
                end
                if svet.jamy(nova_poz(1), nova_poz(2))
                    stat_agent.prezil = false;
                    stat_agent.vysledek = 'Smrt (Jama)';
                    stat_agent.kroky = krok;
                    break;
                end
            end
    end

    stat_agent.kroky = krok;

    if mod(krok, 5) == 0 || strcmp(akce, 'VZIT_ZLATO')
        vizualizuj_wumpus(svet, kb, false);
        title(sprintf('Agent - krok %d', krok));
        drawnow;
    end
end

stat_agent.cas = toc;
stat_agent.prozkoumana = sum(kb.navstivena(:));

vizualizuj_wumpus(svet, kb, true);
title(sprintf('Agent - konec (%s)', stat_agent.vysledek));
saveas(gcf, 'screenshot_agent_konec.png');

% =============================================
% POROVNANI HRAC VS AGENT
% =============================================
fprintf('\n============================================\n');
fprintf('      POROVNANI: HRAC vs. AGENT\n');
fprintf('============================================\n');
fprintf('                 | Hrac       | Agent\n');
fprintf('--------------------------------------------\n');
fprintf('Pocet kroku      | %10s | %10d\n', hodnota_hrace(stat_hrac, 'kroky'), stat_agent.kroky);
fprintf('Cas (s)          | %10s | %10.2f\n', hodnota_hrace(stat_hrac, 'cas'), stat_agent.cas);
fprintf('Nasel zlato      | %10s | %10s\n', ano_ne(hodnota_logicka(stat_hrac, 'nasel_zlato')), ano_ne(stat_agent.nasel_zlato));
fprintf('Prezil           | %10s | %10s\n', ano_ne(hodnota_logicka(stat_hrac, 'prezil')), ano_ne(stat_agent.prezil));
fprintf('Prozkoumana pole | %10s | %10d\n', hodnota_hrace(stat_hrac, 'prozkoumana'), stat_agent.prozkoumana);
fprintf('Vysledek         | %10s | %10s\n', hodnota_hrace(stat_hrac, 'vysledek'), stat_agent.vysledek);
fprintf('============================================\n');

save('stat_agent_wumpus.mat', 'stat_agent', 'kb', 'svet');
fprintf('Ulozeno: stat_agent_wumpus.mat, screenshot_agent_zacatek.png, screenshot_agent_konec.png\n');

% =============================================
% LOKALNI FUNKCE
% =============================================
function smer2 = otoc_vlevo(smer)
    switch smer
        case 'sever', smer2 = 'zapad';
        case 'zapad', smer2 = 'jih';
        case 'jih', smer2 = 'vychod';
        otherwise, smer2 = 'sever'; % vychod
    end
end

function smer2 = otoc_vpravo(smer)
    switch smer
        case 'sever', smer2 = 'vychod';
        case 'vychod', smer2 = 'jih';
        case 'jih', smer2 = 'zapad';
        otherwise, smer2 = 'sever'; % zapad
    end
end

function nova_poz = krok_dopredu(poz, smer)
    nova_poz = poz;
    switch smer
        case 'sever', nova_poz(1) = poz(1) - 1;
        case 'jih', nova_poz(1) = poz(1) + 1;
        case 'vychod', nova_poz(2) = poz(2) + 1;
        case 'zapad', nova_poz(2) = poz(2) - 1;
    end
end

function out = hodnota_hrace(stat, pole)
    if isstruct(stat) && isfield(stat, pole)
        v = stat.(pole);
        if isnumeric(v)
            out = num2str(v);
        else
            out = char(v);
        end
    else
        out = '--';
    end
end

function out = hodnota_logicka(stat, pole)
    if isstruct(stat) && isfield(stat, pole)
        out = logical(stat.(pole));
    else
        out = false;
    end
end

function txt = ano_ne(hodnota)
    if hodnota
        txt = 'Ano';
    else
        txt = 'Ne';
    end
end
