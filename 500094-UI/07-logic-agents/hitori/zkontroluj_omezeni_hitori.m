function ok = zkontroluj_omezeni_hitori(mrizka, zacernene)
% ZKONTROLUJ_OMEZENI_HITORI - Overi vsechna 3 omezeni Hitori
%
% Vstup:  mrizka    - puvodni mrizka s cisly (NxN matice)
%         zacernene - logicka matice NxN (true = zacernene pole)
% Vystup: ok        - true pokud jsou splnena vsechna 3 omezeni

    N = size(mrizka, 1);
    ok = true;

    % ---- Omezeni 1: Unikatnost ----
    % V kazdem radku a sloupci: z nezacernenych poli nesmi existovat
    % dve stejna cisla
    for i = 1:N
        % Radek
        cisla_radek = mrizka(i, ~zacernene(i, :));
        if length(cisla_radek) ~= length(unique(cisla_radek))
            ok = false;
            return;
        end
        % Sloupec
        cisla_sloupec = mrizka(~zacernene(:, i), i);
        if length(cisla_sloupec) ~= length(unique(cisla_sloupec))
            ok = false;
            return;
        end
    end

    % ---- Omezeni 2: Sousednost ----
    % Dve zacernena pole se nesmi vzajemne dotykat (4 smery)
    smery = [-1,0; 1,0; 0,-1; 0,1];
    for i = 1:N
        for j = 1:N
            if zacernene(i, j)
                for s = 1:4
                    ni = i + smery(s, 1);
                    nj = j + smery(s, 2);
                    if ni >= 1 && ni <= N && nj >= 1 && nj <= N
                        if zacernene(ni, nj)
                            ok = false;
                            return;
                        end
                    end
                end
            end
        end
    end

    % ---- Omezeni 3: Souvislost ----
    % Vsechna nezacernena (bila) pole musi tvorit jedinou souvislou oblast
    bila = ~zacernene;
    if ~any(bila(:))
        ok = false;
        return;
    end

    % Najdi prvni bile pole pro start BFS
    navstiveno = false(N, N);
    start_nalezen = false;
    start_r = 0; start_s = 0;
    for i = 1:N
        for j = 1:N
            if bila(i, j)
                start_r = i;
                start_s = j;
                start_nalezen = true;
                break;
            end
        end
        if start_nalezen
            break;
        end
    end

    % BFS z prvniho bileho pole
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

    % Vsechna bila pole musi byt navstivena
    if ~all(navstiveno(bila))
        ok = false;
        return;
    end
end
