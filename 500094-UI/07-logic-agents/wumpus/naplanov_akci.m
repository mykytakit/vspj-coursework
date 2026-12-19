function akce = naplanov_akci(svet, kb)
% NAPLANOV_AKCI - Naplanovani dalsi akce agenta na zaklade KB
%
% Vstup:  svet - aktualni stav sveta
%         kb   - baze znalosti
% Vystup: akce - string: 'DOPREDU' | 'VLEVO' | 'VPRAVO' | 'VZIT_ZLATO'
%
% Strategie planovani:
% 1. Pokud percept.lesk -> VZIT_ZLATO
% 2. Jinak najdi nejblizsi bezpecne nenavstivene pole (BFS)
% 3. Vratit akci smerem k cili

    N = svet.N;
    poz = svet.agent_pozice;
    smer = svet.agent_smer;

    % 1. Kontrola lesku
    percept = vnimej(svet, poz);
    if percept.lesk && ~svet.zlato_vzato
        akce = 'VZIT_ZLATO';
        return;
    end

    % 2. Najdi nejblizsi bezpecne nenavstivene pole (BFS)
    cil = bfs_najdi_cil(poz, kb.bezpecna, kb.navstivena, N);

    if isempty(cil)
        % Zadne bezpecne nenavstivene pole -- zkus nenavstivene pole
        nenavstivene = ~kb.navstivena;
        mozne = nenavstivene & ~kb.mozna_jama & ~kb.mozny_wumpus;
        if any(mozne(:))
            cil = bfs_najdi_cil_volne(poz, mozne, N);
        end
    end

    if isempty(cil)
        % Zadny rozumny cil -- otocit se
        akce = 'VLEVO';
        return;
    end

    % 3. Urcit akci smerem k cili
    % Najdi cestu BFS k cili pres bezpecna pole
    dalsi_pole = bfs_dalsi_krok(poz, cil, kb.bezpecna, N);

    if isempty(dalsi_pole)
        dalsi_pole = cil;  % Zkus primo
    end

    % Urcit smer k dalsimu poli
    dr = dalsi_pole(1) - poz(1);
    ds = dalsi_pole(2) - poz(2);

    % Prevedeni na smer
    if dr == -1 && ds == 0
        cil_smer = 'sever';
    elseif dr == 1 && ds == 0
        cil_smer = 'jih';
    elseif dr == 0 && ds == 1
        cil_smer = 'vychod';
    elseif dr == 0 && ds == -1
        cil_smer = 'zapad';
    else
        % Cil neni sousedni - otocit se smerem
        if abs(dr) >= abs(ds)
            if dr < 0
                cil_smer = 'sever';
            else
                cil_smer = 'jih';
            end
        else
            if ds > 0
                cil_smer = 'vychod';
            else
                cil_smer = 'zapad';
            end
        end
    end

    % Pokud agent uz miri spravnym smerem -> DOPREDU
    if strcmp(smer, cil_smer)
        akce = 'DOPREDU';
        return;
    end

    % Jinak se otocit
    % Urcit nejkratsi otoceni
    smery_poradi = {'sever', 'vychod', 'jih', 'zapad'};
    idx_akt = find(strcmp(smery_poradi, smer));
    idx_cil = find(strcmp(smery_poradi, cil_smer));

    rozdil = mod(idx_cil - idx_akt, 4);
    if rozdil == 1
        akce = 'VPRAVO';
    elseif rozdil == 3
        akce = 'VLEVO';
    else
        akce = 'VPRAVO';  % 180 stupnu - dva otoceni
    end
end

function cil = bfs_najdi_cil(start, bezpecna, navstivena, N)
% BFS pro nalezeni nejblizsiho bezpecneho nenavstiveneho pole
    cil = [];
    navstiveno_bfs = false(N, N);
    fronta = start;
    navstiveno_bfs(start(1), start(2)) = true;
    smery = [-1,0; 1,0; 0,-1; 0,1];

    while ~isempty(fronta)
        akt = fronta(1, :);
        fronta(1, :) = [];

        % Je toto cil? (bezpecne a nenavstivene)
        if bezpecna(akt(1), akt(2)) && ~navstivena(akt(1), akt(2))
            cil = akt;
            return;
        end

        for s = 1:4
            ni = akt(1) + smery(s, 1);
            nj = akt(2) + smery(s, 2);
            if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                if ~navstiveno_bfs(ni, nj) && bezpecna(ni, nj)
                    navstiveno_bfs(ni, nj) = true;
                    fronta = [fronta; ni, nj];
                end
            end
        end
    end
end

function cil = bfs_najdi_cil_volne(start, mozne, N)
% BFS pro nalezeni nejblizsiho mozneho pole
    cil = [];
    navstiveno_bfs = false(N, N);
    fronta = start;
    navstiveno_bfs(start(1), start(2)) = true;
    smery = [-1,0; 1,0; 0,-1; 0,1];

    while ~isempty(fronta)
        akt = fronta(1, :);
        fronta(1, :) = [];

        if mozne(akt(1), akt(2))
            cil = akt;
            return;
        end

        for s = 1:4
            ni = akt(1) + smery(s, 1);
            nj = akt(2) + smery(s, 2);
            if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                if ~navstiveno_bfs(ni, nj)
                    navstiveno_bfs(ni, nj) = true;
                    fronta = [fronta; ni, nj];
                end
            end
        end
    end
end

function dalsi = bfs_dalsi_krok(start, cil, bezpecna, N)
% BFS pro nalezeni dalsiho kroku na ceste k cili
    dalsi = [];
    navstiveno_bfs = false(N, N);
    predchudce = zeros(N, N, 2);  % Ulozeni predchudce pro rekonstrukci cesty
    fronta = start;
    navstiveno_bfs(start(1), start(2)) = true;
    smery = [-1,0; 1,0; 0,-1; 0,1];

    nalezeno = false;
    while ~isempty(fronta) && ~nalezeno
        akt = fronta(1, :);
        fronta(1, :) = [];

        for s = 1:4
            ni = akt(1) + smery(s, 1);
            nj = akt(2) + smery(s, 2);
            if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                if ~navstiveno_bfs(ni, nj) && (bezpecna(ni, nj) || (ni == cil(1) && nj == cil(2)))
                    navstiveno_bfs(ni, nj) = true;
                    predchudce(ni, nj, 1) = akt(1);
                    predchudce(ni, nj, 2) = akt(2);
                    fronta = [fronta; ni, nj];

                    if ni == cil(1) && nj == cil(2)
                        nalezeno = true;
                        break;
                    end
                end
            end
        end
    end

    if nalezeno
        % Rekonstrukce cesty zpet
        krok = cil;
        while true
            pred = [predchudce(krok(1), krok(2), 1), predchudce(krok(1), krok(2), 2)];
            if isequal(pred, start)
                dalsi = krok;
                return;
            end
            krok = pred;
        end
    end
end
