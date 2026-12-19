function [reseni, nalezeno] = resit_hitori(mrizka)
% RESIT_HITORI - Resi Hitori puzzle kombinaci logickeho agenta a backtrackingu
%
% Vstup:  mrizka   - puvodni mrizka s cisly (NxN)
% Vystup: reseni   - logicka matice NxN (true = zacernene)
%         nalezeno - true pokud reseni existuje

    N = size(mrizka, 1);

    % 1. Nejdrive spustit logickeho agenta pro pocatecni propagaci
    stav = hitori_agent(mrizka);

    % 2. Backtracking pres nerozhodnuta pole (stav == 0)
    [stav_final, nalezeno] = backtrack_hitori(mrizka, stav, N);

    if nalezeno
        reseni = (stav_final == -1);
    else
        reseni = false(N, N);
    end
end

function [stav, uspech] = backtrack_hitori(mrizka, stav, N)
% BACKTRACK_HITORI - Rekurzivni backtracking pro Hitori
    smery = [-1,0; 1,0; 0,-1; 0,1];

    % Najdi prvni nerozhodnute pole
    nerozhodnute_i = 0;
    nerozhodnute_j = 0;
    nalezeno = false;
    for i = 1:N
        for j = 1:N
            if stav(i, j) == 0
                nerozhodnute_i = i;
                nerozhodnute_j = j;
                nalezeno = true;
                break;
            end
        end
        if nalezeno
            break;
        end
    end

    % Pokud neni zadne nerozhodnute pole -> zkontroluj reseni
    if ~nalezeno
        zacernene = (stav == -1);
        ok = zkontroluj_omezeni_hitori(mrizka, zacernene);
        uspech = ok;
        return;
    end

    r = nerozhodnute_i;
    s = nerozhodnute_j;

    % Zkus BILE (stav = 1)
    stav_kopie = stav;
    stav_kopie(r, s) = 1;

    % Rychla kontrola validity - unikatnost
    if je_validni_castecne(mrizka, stav_kopie, N, smery)
        % Propaguj omezeni
        stav_prop = propaguj(mrizka, stav_kopie, N, smery);
        if ~isempty(stav_prop)
            [stav_vysl, uspech] = backtrack_hitori(mrizka, stav_prop, N);
            if uspech
                stav = stav_vysl;
                return;
            end
        end
    end

    % Zkus CERNE (stav = -1)
    stav_kopie = stav;
    stav_kopie(r, s) = -1;

    % Kontrola sousednosti pred backtrackingem
    if je_validni_castecne(mrizka, stav_kopie, N, smery)
        stav_prop = propaguj(mrizka, stav_kopie, N, smery);
        if ~isempty(stav_prop)
            [stav_vysl, uspech] = backtrack_hitori(mrizka, stav_prop, N);
            if uspech
                stav = stav_vysl;
                return;
            end
        end
    end

    % Backtrack - ani jedna moznost nevede k reseni
    uspech = false;
end

function platny = je_validni_castecne(mrizka, stav, N, smery)
% Rychla castecna kontrola validity
    platny = true;

    % Kontrola sousednosti cernych poli
    for i = 1:N
        for j = 1:N
            if stav(i, j) == -1
                for s = 1:4
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);
                    if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                        if stav(ni, nj) == -1
                            platny = false;
                            return;
                        end
                    end
                end
            end
        end
    end

    % Kontrola unikatnosti (jen pro rozhodnuta pole)
    for i = 1:N
        % Radek: bila pole
        cisla = [];
        for j = 1:N
            if stav(i, j) == 1
                cisla = [cisla, mrizka(i, j)];
            end
        end
        if length(cisla) ~= length(unique(cisla))
            platny = false;
            return;
        end

        % Sloupec: bila pole
        cisla = [];
        for j = 1:N
            if stav(j, i) == 1
                cisla = [cisla, mrizka(j, i)];
            end
        end
        if length(cisla) ~= length(unique(cisla))
            platny = false;
            return;
        end
    end

    % Kontrola souvislosti bilych poli (vcetne nerozhodnutych)
    bila = (stav ~= -1);
    if sum(bila(:)) > 0
        navstiveno = false(N, N);
        start_r = 0; start_s = 0;
        for i = 1:N
            for j = 1:N
                if bila(i, j)
                    start_r = i; start_s = j;
                    break;
                end
            end
            if start_r > 0, break; end
        end

        fronta = [start_r, start_s];
        navstiveno(start_r, start_s) = true;
        while ~isempty(fronta)
            akt = fronta(1, :);
            fronta(1, :) = [];
            for s = 1:4
                ni = akt(1) + smery(s, 1);
                nj = akt(2) + smery(s, 2);
                if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                    if bila(ni, nj) && ~navstiveno(ni, nj)
                        navstiveno(ni, nj) = true;
                        fronta = [fronta; ni, nj];
                    end
                end
            end
        end
        if ~all(navstiveno(bila))
            platny = false;
            return;
        end
    end
end

function stav_out = propaguj(mrizka, stav, N, smery)
% Jednoducha propagace omezeni po prislusnem kroku
    stav_out = stav;
    zmena = true;
    while zmena
        zmena = false;

        for i = 1:N
            for j = 1:N
                if stav_out(i, j) ~= 0
                    continue;
                end

                % Pravidlo 2: soused cerneho -> bile
                for s = 1:4
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);
                    if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                        if stav_out(ni, nj) == -1
                            stav_out(i, j) = 1;
                            zmena = true;
                            break;
                        end
                    end
                end

                if stav_out(i, j) ~= 0
                    continue;
                end

                % Pravidlo 1: unikatni cislo
                val = mrizka(i, j);
                unik_r = true;
                for k = 1:N
                    if k ~= j && mrizka(i, k) == val && stav_out(i, k) ~= -1
                        unik_r = false;
                        break;
                    end
                end
                unik_s = true;
                for k = 1:N
                    if k ~= i && mrizka(k, j) == val && stav_out(k, j) ~= -1
                        unik_s = false;
                        break;
                    end
                end
                if unik_r && unik_s
                    stav_out(i, j) = 1;
                    zmena = true;
                end
            end
        end

        % Overeni validity propagace
        if ~je_validni_castecne(mrizka, stav_out, N, smery)
            stav_out = [];
            return;
        end
    end
end
