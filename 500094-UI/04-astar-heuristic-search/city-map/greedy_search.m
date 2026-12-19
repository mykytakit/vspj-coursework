function [cesta, delka_cesty, pocet_navstivenych] = greedy_search(matice_vzdalenosti, letecke_vzdalenosti, start, cil)
% GREEDY_SEARCH Greedy Best-First Search
% Priorita: f(n) = h(n) -- jen heuristicky odhad do cile
% NEGARANTUJE optimalni cestu!
% Vstup:
%   matice_vzdalenosti  - NxN matice vzdalenosti silnicemi
%   letecke_vzdalenosti - vektor N (heuristika h(n))
%   start, cil          - indexy mest
% Vystup:
%   cesta               - vektor indexu mest
%   delka_cesty         - delka nalezene cesty v km
%   pocet_navstivenych  - pocet navstivenych uzlu

n = size(matice_vzdalenosti, 1);
INF = inf;

open  = [start];    % OPEN list (indexy uzlu)
open_h = [letecke_vzdalenosti(start)];
g = zeros(1, n);    % skutecna vzdalenost (pro vypocet delky cesty)
g(1:n) = INF;
g(start) = 0;
predchudce = zeros(1, n);
closed = false(1, n);
pocet_navstivenych = 0;

while ~isempty(open)
    % Vyber uzel s nejnizsim h(n)
    [~, idx] = min(open_h);
    u = open(idx);
    open(idx) = [];
    open_h(idx) = [];

    if closed(u)
        continue;
    end
    closed(u) = true;
    pocet_navstivenych = pocet_navstivenych + 1;

    if u == cil
        break;
    end

    % Pridej sousedy do OPEN
    for v = 1:n
        if matice_vzdalenosti(u,v) > 0 && ~closed(v)
            g_nove = g(u) + matice_vzdalenosti(u,v);
            if g_nove < g(v)
                g(v) = g_nove;
                predchudce(v) = u;
            end
            open(end+1) = v;
            open_h(end+1) = letecke_vzdalenosti(v);
        end
    end
end

% Rekonstrukce cesty
if g(cil) == INF || ~closed(cil)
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
