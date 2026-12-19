function miny = generuj_miny(N, M, pocet_min)
% GENERUJ_MINY - Vygeneruje herni pole pro Miny (Minesweeper)
%
% Vstup:  N         - pocet radku mrizky
%         M         - pocet sloupcu mrizky
%         pocet_min - pocet min k rozmisteni
% Vystup: miny      - struktura obsahujici:
%           .N, .M    - rozmery mrizky
%           .pole     - matice NxM: -1 = mina, 0-8 = pocet sousednich min
%           .odkryto  - logicka matice NxM (false = skryte pole)
%           .vlajky   - logicka matice NxM (true = hrac oznacil vlajkou)

    % Inicializace struktury
    miny.N = N;
    miny.M = M;
    miny.pole = zeros(N, M);
    miny.odkryto = false(N, M);
    miny.vlajky = false(N, M);

    % Nahodne rozmisteni min
    celkem_poli = N * M;
    if pocet_min >= celkem_poli
        error('Pocet min nesmi byt vetsi nez pocet poli!');
    end

    % Vyber nahodnych pozic pro miny
    pozice = randperm(celkem_poli, pocet_min);
    [radky, sloupce] = ind2sub([N, M], pozice);

    % Umisteni min (hodnota -1)
    for k = 1:pocet_min
        miny.pole(radky(k), sloupce(k)) = -1;
    end

    % Smery pro 8 sousedu
    smery = [-1,-1; -1,0; -1,1; 0,-1; 0,1; 1,-1; 1,0; 1,1];

    % Pro kazde pole bez miny spocitat pocet min v okoli
    for i = 1:N
        for j = 1:M
            if miny.pole(i, j) == -1
                continue;  % Preskocit miny
            end
            pocet = 0;
            for s = 1:size(smery, 1)
                ni = i + smery(s, 1);
                nj = j + smery(s, 2);
                % Kontrola hranic mrizky
                if ni >= 1 && ni <= N && nj >= 1 && nj <= M
                    if miny.pole(ni, nj) == -1
                        pocet = pocet + 1;
                    end
                end
            end
            miny.pole(i, j) = pocet;
        end
    end
end
