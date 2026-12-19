function prostredi = vytvor_prostredi(R, S)
% VYTVOR_PROSTREDI Vytvori GridWorld prostredi pro Q-Learning.
%
% Vstup:
%   R - pocet radku mapy
%   S - pocet sloupcu mapy
%
% Vystup: prostredi - struktura s poli:
%   .mapa   [RxS] 0 = volno, 1 = zed
%   .odmeny [RxS] odmena za vstup do daneho pole
%   .start  [r, s] startovni pozice (radek, sloupec)
%   .cil    [r, s] cilova pozice
%   .pasti  [Kx2] souradnice pasti
%
% PROC: Mapa odmen je navrzena tak, aby agent mel kladny signal za
% dosazeni cile (8.2 pro minimalni cestu 18 kroku) a zaroven motivaci
% hledat kratsi trasu (kazdy krok stoji -0.1).

    % Inicializace mapy a odmen.
    % PROC: zacinajme s prazdnou mapou a vsude step penalty -0.1
    mapa = zeros(R, S);
    odmeny = -0.1 * ones(R, S);

    % Definice startu a cile.
    % PROC: konvenci cviceni je [1,1] -> [R,S], tedy levy horni -> pravy dolni roh
    start = [1, 1];
    cil = [R, S];

    % Generuj nahodne zdi cca 15% pokryti.
    % PROC: hustota 0.15 je kompromis - dost prekazek, ale stale resitelne
    zed_maska = rand(R, S) < 0.15;
    mapa(zed_maska) = 1;

    % Zajisti volne start a cil.
    mapa(start(1), start(2)) = 0;
    mapa(cil(1), cil(2)) = 0;

    % Generuj 2 pasti mimo start, cil a zdi.
    % PROC: pasti musi byt na volnem poli a ne na startu/cili
    pasti = zeros(2, 2);
    pocet_pasti = 0;
    max_pokusu_past = 100;
    pokus = 0;
    while pocet_pasti < 2 && pokus < max_pokusu_past
        pokus = pokus + 1;
        rr = randi(R);
        ss = randi(S);
        % Past nesmi byt na startu, cili ani na zdi.
        je_volno = (mapa(rr, ss) == 0);
        je_start = (rr == start(1) && ss == start(2));
        je_cil = (rr == cil(1) && ss == cil(2));
        je_duplicitni = false;
        for k = 1:pocet_pasti
            if pasti(k,1) == rr && pasti(k,2) == ss
                je_duplicitni = true;
                break;
            end
        end
        if je_volno && ~je_start && ~je_cil && ~je_duplicitni
            pocet_pasti = pocet_pasti + 1;
            pasti(pocet_pasti, :) = [rr, ss];
            % Zapis odmenu pasti.
            odmeny(rr, ss) = -10;
        end
    end

    % Zapis odmenu cile.
    odmeny(cil(1), cil(2)) = 10;

    % Overeni existence cesty start -> cil pomoci BFS (4-konektivita).
    % PROC: bez cesty by agent nemohl nikdy najit cil
    if ~existuje_cesta(mapa, start, cil)
        % Pokud cesta neexistuje, vygeneruj mapu znovu (rekurze).
        prostredi = vytvor_prostredi(R, S);
        return;
    end

    % Sestaveni vystupni struktury.
    prostredi.mapa = mapa;
    prostredi.odmeny = odmeny;
    prostredi.start = start;
    prostredi.cil = cil;
    prostredi.pasti = pasti;
end


function ok = existuje_cesta(mapa, start, cil)
% EXISTUJE_CESTA Overi pomoci BFS, zda existuje cesta z startu do cile.
%
% PROC: BFS prohledava do sirky, garantuje nalezeni cesty pokud existuje.
% 4-konektivita (nahoru, dolu, doleva, doprava) - stejne smery jako agent.

    [R, S] = size(mapa);
    navstiveno = false(R, S);
    fronta = zeros(R*S, 2);
    hlava = 1;
    konec = 1;
    fronta(konec, :) = start;
    navstiveno(start(1), start(2)) = true;

    % Smery: nahoru, dolu, doleva, doprava
    smery = [-1, 0; 1, 0; 0, -1; 0, 1];

    while hlava <= konec
        aktualni = fronta(hlava, :);
        hlava = hlava + 1;
        if aktualni(1) == cil(1) && aktualni(2) == cil(2)
            ok = true;
            return;
        end
        for d = 1:4
            nr = aktualni(1) + smery(d, 1);
            ns = aktualni(2) + smery(d, 2);
            if nr >= 1 && nr <= R && ns >= 1 && ns <= S
                if ~navstiveno(nr, ns) && mapa(nr, ns) == 0
                    navstiveno(nr, ns) = true;
                    konec = konec + 1;
                    fronta(konec, :) = [nr, ns];
                end
            end
        end
    end
    ok = false;
end
