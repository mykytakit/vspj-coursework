function kb = aktualizuj_kb(kb, pozice, percept)
% AKTUALIZUJ_KB - Aktualizuje bazi znalosti agenta na zaklade percepci
%
% Vstup:  kb      - aktualni baze znalosti (struct)
%         pozice  - aktualni pozice agenta [i, j]
%         percept - vystup z vnimej()
% Vystup: kb      - aktualizovana baze znalosti
%
% Baze znalosti obsahuje:
%   .navstivena   - logicka matice (navstivena pole)
%   .bezpecna     - logicka matice (overena bezpecna pole)
%   .mozny_wumpus - logicka matice (zde by mohl byt Wumpus)
%   .mozna_jama   - logicka matice (zde by mohla byt jama)

    N = size(kb.navstivena, 1);
    smery = [-1,0; 1,0; 0,-1; 0,1];

    % Aktualni pozice je navstivena a bezpecna
    kb.navstivena(pozice(1), pozice(2)) = true;
    kb.bezpecna(pozice(1), pozice(2)) = true;
    kb.mozny_wumpus(pozice(1), pozice(2)) = false;
    kb.mozna_jama(pozice(1), pozice(2)) = false;

    % Najdi sousedy aktualni pozice
    sousede = [];
    for s = 1:4
        ni = pozice(1) + smery(s, 1);
        nj = pozice(2) + smery(s, 2);
        if ni >= 1 && ni <= N && nj >= 1 && nj <= N
            sousede = [sousede; ni, nj];
        end
    end

    % ---- Pravidla pro zapach ----
    if ~percept.zapach
        % Zadny zapach -> sousede jsou bez Wumpuse
        for k = 1:size(sousede, 1)
            si = sousede(k, 1);
            sj = sousede(k, 2);
            kb.mozny_wumpus(si, sj) = false;
            % Pokud neni mozna jama -> bezpecne
            if ~kb.mozna_jama(si, sj)
                kb.bezpecna(si, sj) = true;
            end
        end
    else
        % Zapach -> Wumpus v jednom ze sousedu
        for k = 1:size(sousede, 1)
            si = sousede(k, 1);
            sj = sousede(k, 2);
            if ~kb.bezpecna(si, sj) && ~kb.navstivena(si, sj)
                kb.mozny_wumpus(si, sj) = true;
            end
        end
    end

    % ---- Pravidla pro vanek ----
    if ~percept.vanek
        % Zadny vanek -> sousede jsou bez jamy
        for k = 1:size(sousede, 1)
            si = sousede(k, 1);
            sj = sousede(k, 2);
            kb.mozna_jama(si, sj) = false;
            % Pokud neni mozny wumpus -> bezpecne
            if ~kb.mozny_wumpus(si, sj)
                kb.bezpecna(si, sj) = true;
            end
        end
    else
        % Vanek -> jama v jednom ze sousedu
        for k = 1:size(sousede, 1)
            si = sousede(k, 1);
            sj = sousede(k, 2);
            if ~kb.bezpecna(si, sj) && ~kb.navstivena(si, sj)
                kb.mozna_jama(si, sj) = true;
            end
        end
    end

    % ---- Pokrocila inference ----
    % Pokud Wumpus muze byt jen na jednom miste -> oznacit ostatni jako bezpecne
    mozne_wumpus_pozice = find(kb.mozny_wumpus);
    if length(mozne_wumpus_pozice) == 1
        % Wumpus je presne na jednom miste; ostatni pole bez rizika jsou bezpecna.
        % Vsechna ostatni pole s mozny_wumpus = false uz byly nastaveny
        % Oznacime pole kde neni wumpus jako bezpecne (pokud neni mozna jama)
        for i = 1:N
            for j = 1:N
                if ~kb.bezpecna(i, j) && ~kb.mozna_jama(i, j) && ~kb.mozny_wumpus(i, j)
                    kb.bezpecna(i, j) = true;
                end
            end
        end
    end
end
