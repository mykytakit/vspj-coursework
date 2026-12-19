function [cesta, delka_cesty, pocet_navstivenych] = astar_mapa(matice_vzdalenosti, letecke_vzdalenosti, start, cil)
% ASTAR_MAPA A* algoritmus na mape mest
% Priorita: f(n) = g(n) + h(n)
% Najde optimalni cestu pokud je heuristika pripustna
% Vstup:
%   matice_vzdalenosti  - NxN matice vzdalenosti silnicemi
%   letecke_vzdalenosti - vektor N (heuristika h(n) - letecke vzdalenosti do cile)
%   start, cil          - indexy mest
% Vystup:
%   cesta               - vektor indexu mest
%   delka_cesty         - celkova delka optimalni cesty v km
%   pocet_navstivenych  - pocet navstivenych (expandovanych) uzlu

n = size(matice_vzdalenosti, 1);
INF = inf;

g = INF * ones(1, n);
g(start) = 0;
f = INF * ones(1, n);
f(start) = letecke_vzdalenosti(start);
predchudce = zeros(1, n);
closed = false(1, n);
pocet_navstivenych = 0;

open = [start];  % OPEN list

while ~isempty(open)
    % Vyber uzel s nejnizsim f z OPEN
    f_open = f(open);
    [~, idx] = min(f_open);
    u = open(idx);
    open(idx) = [];

    if closed(u)
        continue;
    end
    closed(u) = true;
    pocet_navstivenych = pocet_navstivenych + 1;

    if u == cil
        break;
    end

    % Expanduj sousedy
    for v = 1:n
        if matice_vzdalenosti(u,v) > 0 && ~closed(v)
            g_nove = g(u) + matice_vzdalenosti(u,v);
            if g_nove < g(v)
                g(v) = g_nove;
                f(v) = g_nove + letecke_vzdalenosti(v);
                predchudce(v) = u;
                open(end+1) = v;
            end
        end
    end
end

% Rekonstrukce cesty
if g(cil) == INF
    cesta = [];
    delka_cesty = INF;
else
    cesta = [];
    u = cil;
    while u ~= 0
        cesta = [u, cesta];
        if u == start; break; end
        u = predchudce(u);
    end
    delka_cesty = g(cil);
end
end
