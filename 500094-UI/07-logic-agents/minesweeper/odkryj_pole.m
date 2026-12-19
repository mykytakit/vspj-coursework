function [miny, vysledek] = odkryj_pole(miny, i, j)
% ODKRYJ_POLE - Odkryje pole na pozici [i,j] s flood-fill pro prazdna pole
%
% Vstup:  miny     - struktura hry
%         i, j     - pozice kliku (radek, sloupec)
% Vystup: miny     - aktualizovana struktura
%         vysledek - 0 = ok, -1 = prohra (mina), 1 = vyhra (vse odkryto)

    N = miny.N;
    M = miny.M;

    % Kontrola hranic
    if i < 1 || i > N || j < 1 || j > M
        vysledek = 0;
        return;
    end

    % Pokud je pole uz odkryte nebo oznacene vlajkou, nic se nedeje
    if miny.odkryto(i, j) || miny.vlajky(i, j)
        vysledek = 0;
        return;
    end

    % Kontrola miny - prohra
    if miny.pole(i, j) == -1
        miny.odkryto(i, j) = true;
        % Odkryt vsechny miny pri prohre
        for r = 1:N
            for s = 1:M
                if miny.pole(r, s) == -1
                    miny.odkryto(r, s) = true;
                end
            end
        end
        vysledek = -1;
        return;
    end

    % Odkryti pole - pokud hodnota 0, spustit flood-fill (BFS)
    if miny.pole(i, j) == 0
        % BFS flood-fill pro prazdne oblasti
        fronta = [i, j];
        miny.odkryto(i, j) = true;

        % Smery pro 8 sousedu
        smery = [-1,-1; -1,0; -1,1; 0,-1; 0,1; 1,-1; 1,0; 1,1];

        while ~isempty(fronta)
            % Vyjmuti prvniho prvku z fronty
            akt = fronta(1, :);
            fronta(1, :) = [];
            ar = akt(1);
            as = akt(2);

            % Projdi vsechny sousedy
            for s = 1:size(smery, 1)
                ni = ar + smery(s, 1);
                nj = as + smery(s, 2);

                % Kontrola hranic a zda neni odkryte
                if ni >= 1 && ni <= N && nj >= 1 && nj <= M
                    if ~miny.odkryto(ni, nj) && miny.pole(ni, nj) ~= -1
                        miny.odkryto(ni, nj) = true;
                        % Pokud je soused take prazdny, pridat do fronty
                        if miny.pole(ni, nj) == 0
                            fronta = [fronta; ni, nj];
                        end
                    end
                end
            end
        end
    else
        % Pole s cislem 1-8 - jen odkryt
        miny.odkryto(i, j) = true;
    end

    % Kontrola vyhry: jsou odkryta vsechna pole bez min?
    pole_bez_min = miny.pole ~= -1;
    if all(miny.odkryto(pole_bez_min))
        vysledek = 1;  % Vyhra
    else
        vysledek = 0;  % Hra pokracuje
    end
end
