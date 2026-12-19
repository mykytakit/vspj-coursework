function h = heuristika_puzzle15(stav, cilovy_stav)
% HEURISTIKA_PUZZLE15 Manhattan distance pro 15-puzzle (4x4)
% Vstup:
%   stav        - vektor 1x16 (0 = prazdne pole)
%   cilovy_stav - vektor 1x16
% Vystup:
%   h - Manhattan distance (suma vzdalenosti vsech dilku 1-15)

h = 0;
for dilku = 1:15  % ignorujeme prazdne pole (0)
    pos_akt = find(stav == dilku);
    pos_cil = find(cilovy_stav == dilku);
    r_akt = ceil(pos_akt / 4);
    s_akt = mod(pos_akt - 1, 4) + 1;
    r_cil = ceil(pos_cil / 4);
    s_cil = mod(pos_cil - 1, 4) + 1;
    h = h + abs(r_akt - r_cil) + abs(s_akt - s_cil);
end
end
