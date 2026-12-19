function stav = hitori_agent(mrizka)
% HITORI_AGENT - Logicky agent pro Hitori s propagaci omezeni
%
% Vstup:  mrizka - puvodni mrizka s cisly (NxN)
% Vystup: stav   - matice NxN: 0 = nerozhodnuto, 1 = urcite bile, -1 = urcite cerne
%
% Agent aplikuje logicka pravidla pred backtrackingem:
% Pravidlo 1: unikatni cislo v radku/sloupci -> bile
% Pravidlo 2: soused cerneho -> bile (omezeni sousednosti)
% Pravidlo 3: posledni vyskyt -> cerne
% Pravidlo 4: ochrana souvislosti

    N = size(mrizka, 1);
    stav = zeros(N, N);  % 0 = nerozhodnuto, 1 = bile, -1 = cerne
    smery = [-1,0; 1,0; 0,-1; 0,1];

    % Fixpoint smycka
    zmena = true;
    while zmena
        zmena = false;

        % ---- Pravidlo 1: unikatni cislo -> bile ----
        for i = 1:N
            for j = 1:N
                if stav(i, j) ~= 0
                    continue;
                end
                val = mrizka(i, j);

                % Kontrola v radku: vyskytuje se cislo jinde (mezi nerozhodnutymi/bilymi)?
                unikatni_radek = true;
                for k = 1:N
                    if k ~= j && mrizka(i, k) == val && stav(i, k) ~= -1
                        unikatni_radek = false;
                        break;
                    end
                end

                % Kontrola ve sloupci
                unikatni_sloupec = true;
                for k = 1:N
                    if k ~= i && mrizka(k, j) == val && stav(k, j) ~= -1
                        unikatni_sloupec = false;
                        break;
                    end
                end

                % Pokud je cislo unikatni v radku I sloupci -> bile
                if unikatni_radek && unikatni_sloupec
                    stav(i, j) = 1;
                    zmena = true;
                end
            end
        end

        % ---- Pravidlo 2: soused cerneho -> bile ----
        for i = 1:N
            for j = 1:N
                if stav(i, j) ~= 0
                    continue;
                end
                for s = 1:4
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);
                    if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                        if stav(ni, nj) == -1
                            stav(i, j) = 1;  % Musi zustat bile (sousednost)
                            zmena = true;
                            break;
                        end
                    end
                end
            end
        end

        % ---- Pravidlo 3: posledni vyskyt -> cerne ----
        for i = 1:N
            for j = 1:N
                if stav(i, j) ~= 0
                    continue;
                end
                val = mrizka(i, j);

                % Kontrola v radku: existuji jine vyskyty tohoto cisla?
                musi_byt_cerne_radek = false;
                vyskyty_radek = [];
                for k = 1:N
                    if k ~= j && mrizka(i, k) == val && stav(i, k) ~= -1
                        vyskyty_radek = [vyskyty_radek, k];
                    end
                end
                % Pokud vsechny ostatni vyskyty v radku jsou bile
                if ~isempty(vyskyty_radek)
                    vsechny_bile = true;
                    for k = 1:length(vyskyty_radek)
                        if stav(i, vyskyty_radek(k)) ~= 1
                            vsechny_bile = false;
                            break;
                        end
                    end
                    if vsechny_bile
                        musi_byt_cerne_radek = true;
                    end
                end

                % Kontrola ve sloupci
                musi_byt_cerne_sloupec = false;
                vyskyty_sloupec = [];
                for k = 1:N
                    if k ~= i && mrizka(k, j) == val && stav(k, j) ~= -1
                        vyskyty_sloupec = [vyskyty_sloupec, k];
                    end
                end
                if ~isempty(vyskyty_sloupec)
                    vsechny_bile = true;
                    for k = 1:length(vyskyty_sloupec)
                        if stav(vyskyty_sloupec(k), j) ~= 1
                            vsechny_bile = false;
                            break;
                        end
                    end
                    if vsechny_bile
                        musi_byt_cerne_sloupec = true;
                    end
                end

                if musi_byt_cerne_radek || musi_byt_cerne_sloupec
                    stav(i, j) = -1;
                    zmena = true;
                end
            end
        end

        % ---- Pravidlo 4: ochrana souvislosti ----
        for i = 1:N
            for j = 1:N
                if stav(i, j) ~= 0
                    continue;
                end
                % Docasne zacernit a zkontrolovat souvislost
                stav_test = stav;
                stav_test(i, j) = -1;
                bila = (stav_test ~= -1);

                if sum(bila(:)) == 0
                    continue;
                end

                % BFS z prvniho bileho pole
                souvisle = kontrola_souvislosti(bila, N, smery);

                if ~souvisle
                    stav(i, j) = 1;  % Musi zustat bile
                    zmena = true;
                end
            end
        end
    end
end

function souvisle = kontrola_souvislosti(bila, N, smery)
% Pomocna funkce pro kontrolu souvislosti bilych poli
    navstiveno = false(N, N);
    start_r = 0; start_s = 0;
    nalezeno = false;

    for i = 1:N
        for j = 1:N
            if bila(i, j)
                start_r = i;
                start_s = j;
                nalezeno = true;
                break;
            end
        end
        if nalezeno
            break;
        end
    end

    if ~nalezeno
        souvisle = true;
        return;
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

    souvisle = all(navstiveno(bila));
end
