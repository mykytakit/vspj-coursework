function percept = vnimej(svet, pozice)
% VNIMEJ - Vraci percepce agenta na dane pozici ve svete Wumpus
%
% Vstup:  svet    - struktura sveta
%         pozice  - [i, j]
% Vystup: percept - struktura:
%           .zapach - true pokud Wumpus sousedi s pozici
%           .vanek  - true pokud jama sousedi s pozici
%           .lesk   - true pokud zlato je na pozici
%           .naraz  - true (planuje se pro budouci pohyb)

    N = svet.N;
    percept.zapach = false;
    percept.vanek = false;
    percept.lesk = false;
    percept.naraz = false;

    % 4 smery sousedu
    smery = [-1,0; 1,0; 0,-1; 0,1];

    for s = 1:4
        ni = pozice(1) + smery(s, 1);
        nj = pozice(2) + smery(s, 2);

        if ni >= 1 && ni <= N && nj >= 1 && nj <= N
            % Zapach - Wumpus je v sousednim poli
            if svet.wumpus_ziv && isequal([ni, nj], svet.wumpus_pozice)
                percept.zapach = true;
            end

            % Vanek - jama je v sousednim poli
            if svet.jamy(ni, nj)
                percept.vanek = true;
            end
        end
    end

    % Lesk - zlato je na aktualni pozici
    if ~svet.zlato_vzato && isequal(pozice, svet.zlato_pozice)
        percept.lesk = true;
    end
end
