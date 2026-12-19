function svet = init_wumpus_world(N)
% INIT_WUMPUS_WORLD - Inicializace sveta Wumpus World
%
% Vstup:  N    - velikost mrizky (NxN)
% Vystup: svet - struktura obsahujici:
%           .N              - rozmer
%           .wumpus_pozice  - [i, j]
%           .jamy           - logicka matice NxN (true = jama)
%           .zlato_pozice   - [i, j]
%           .agent_pozice   - [i, j] (zacina na [1,1])
%           .agent_smer     - 'vychod' | 'sever' | 'zapad' | 'jih'
%           .zlato_vzato    - false
%           .wumpus_ziv     - true

    svet.N = N;
    svet.agent_pozice = [1, 1];
    svet.agent_smer = 'vychod';
    svet.zlato_vzato = false;
    svet.wumpus_ziv = true;

    % Vsechna pole krome [1,1] jsou kandidati pro rozmisteni
    vsechna_pole = [];
    for i = 1:N
        for j = 1:N
            if ~(i == 1 && j == 1)
                vsechna_pole = [vsechna_pole; i, j];
            end
        end
    end

    % Nahodne poradi
    poradi = randperm(size(vsechna_pole, 1));

    % Umisteni Wumpuse
    wump_idx = poradi(1);
    svet.wumpus_pozice = vsechna_pole(wump_idx, :);

    % Umisteni zlata (jine pole nez Wumpus)
    zlato_idx = poradi(2);
    svet.zlato_pozice = vsechna_pole(zlato_idx, :);

    % Umisteni jam (cca 20% poli, ne na [1,1])
    svet.jamy = false(N, N);
    pocet_jam = max(1, round(0.2 * N * N));
    jam_count = 0;
    idx = 3;  % Zacit za Wumpusem a zlatem
    while jam_count < pocet_jam && idx <= length(poradi)
        ji = vsechna_pole(poradi(idx), 1);
        jj = vsechna_pole(poradi(idx), 2);
        % Neklast jamu na pozici zlata (volitelne)
        svet.jamy(ji, jj) = true;
        jam_count = jam_count + 1;
        idx = idx + 1;
    end
end
