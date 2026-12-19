function h = heuristika_puzzle(stav, cilovy_stav, typ)
% HEURISTIKA_PUZZLE Vypocita heuristiku pro 8-puzzle
% Vstup:
%   stav        - vektor 1x9 aktualniho stavu (0 = prazdne)
%   cilovy_stav - vektor 1x9 ciloveho stavu
%   typ         - string: 'manhattan', 'hamming', 'linearni'
% Vystup:
%   h - hodnota heuristiky

switch lower(typ)
    case 'manhattan'
        h = manhattan(stav, cilovy_stav);
    case 'hamming'
        h = hamming_dist(stav, cilovy_stav);
    case 'linearni'
        h = linearni_konflikt(stav, cilovy_stav);
    otherwise
        error('Neznamy typ heuristiky: %s', typ);
end
end

% -------------------------------------------------------
function h = manhattan(stav, cilovy_stav)
% Soucet Manhattan vzdalenosti kazdeho dilku od cilove pozice
h = 0;
for dilku = 1:8  % ignorujeme prazdne pole (0)
    pos_akt = find(stav == dilku);
    pos_cil = find(cilovy_stav == dilku);
    % Prevod linearniho indexu na radek/sloupec (matice 3x3)
    [r_akt, s_akt] = ind2rc(pos_akt);
    [r_cil, s_cil] = ind2rc(pos_cil);
    h = h + abs(r_akt - r_cil) + abs(s_akt - s_cil);
end
end

% -------------------------------------------------------
function h = hamming_dist(stav, cilovy_stav)
% Pocet spatne umistenych dilku (bez prazdneho pole)
h = 0;
for i = 1:9
    if stav(i) ~= 0 && stav(i) ~= cilovy_stav(i)
        h = h + 1;
    end
end
end

% -------------------------------------------------------
function h = linearni_konflikt(stav, cilovy_stav)
% Manhattan distance + 2 za kazdy linearni konflikt
h = manhattan(stav, cilovy_stav);

% Preved na matice 3x3
mat_akt = reshape(stav, 3, 3);
mat_cil = reshape(cilovy_stav, 3, 3);

% Zkontroluj konflikty v radcich
for r = 1:3
    radek = mat_akt(r, :);
    for i = 1:3
        for j = i+1:3
            ti = radek(i);
            tj = radek(j);
            if ti ~= 0 && tj ~= 0
                % Oba dilky musi byt ve spravnem radku
                cil_r_ti = find(mat_cil == ti);
                cil_r_tj = find(mat_cil == tj);
                [r_cil_ti, ~] = ind2rc(cil_r_ti);
                [r_cil_tj, ~] = ind2rc(cil_r_tj);
                if r_cil_ti == r && r_cil_tj == r
                    % Oba ve spravnem radku - zkontroluj poradi
                    cil_col_ti = find(mat_cil(r,:) == ti);
                    cil_col_tj = find(mat_cil(r,:) == tj);
                    if ~isempty(cil_col_ti) && ~isempty(cil_col_tj)
                        if cil_col_ti > cil_col_tj  % opacne poradi -> konflikt
                            h = h + 2;
                        end
                    end
                end
            end
        end
    end
end

% Zkontroluj konflikty ve sloupcich
for s = 1:3
    sloupec = mat_akt(:, s);
    for i = 1:3
        for j = i+1:3
            ti = sloupec(i);
            tj = sloupec(j);
            if ti ~= 0 && tj ~= 0
                cil_ti = find(mat_cil == ti);
                cil_tj = find(mat_cil == tj);
                [~, s_cil_ti] = ind2rc(cil_ti);
                [~, s_cil_tj] = ind2rc(cil_tj);
                if s_cil_ti == s && s_cil_tj == s
                    cil_row_ti = find(mat_cil(:,s) == ti);
                    cil_row_tj = find(mat_cil(:,s) == tj);
                    if ~isempty(cil_row_ti) && ~isempty(cil_row_tj)
                        if cil_row_ti > cil_row_tj
                            h = h + 2;
                        end
                    end
                end
            end
        end
    end
end
end

% -------------------------------------------------------
function [r, s] = ind2rc(idx)
% Prevod linearniho indexu (1-9) na radek/sloupec v matici 3x3
r = ceil(idx / 3);
s = mod(idx - 1, 3) + 1;
end
