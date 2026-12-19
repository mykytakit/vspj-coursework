function [cesta, delka_cesty, pocet_navstivenych] = dijkstra(matice_vzdalenosti, letecke_vzdalenosti, start, cil)
% DIJKSTRA Dijkstruv algoritmus - nejkratsi cesta v ohodnocenem grafu
% Priorita: f(n) = g(n) -- skutecna vzdalenost od startu
% Vstup:
%   matice_vzdalenosti  - NxN matice (0 = neni hrana)
%   letecke_vzdalenosti - vektor N (jen pro jednotne rozhrani, nepouziva se)
%   start, cil          - indexy pocatecniho a ciloveho mesta
% Vystup:
%   cesta               - vektor indexu mest na ceste
%   delka_cesty         - celkova delka v km
%   pocet_navstivenych  - pocet navstivenych uzlu

n = size(matice_vzdalenosti, 1);

g = inf(1, n);
g(start) = 0;
predchudce = zeros(1, n);
navstiveny = false(1, n);
pocet_navstivenych = 0;

for iter = 1:n
    % Najdi nenavstiveny uzel s nejnizsim g
    % Spravny zpusob: maskuj navstivene pomoci if, ne nasobenim
    min_g = inf; u = -1;
    for v = 1:n
        if ~navstiveny(v) && g(v) < min_g
            min_g = g(v);
            u = v;
        end
    end

    if u == -1 || min_g == inf
        break;  % vsechny dosazitelne uzly navstiveny
    end

    navstiveny(u) = true;
    pocet_navstivenych = pocet_navstivenych + 1;

    if u == cil
        break;
    end

    % Aktualizuj sousedy
    for v = 1:n
        if matice_vzdalenosti(u,v) > 0 && ~navstiveny(v)
            g_nove = g(u) + matice_vzdalenosti(u,v);
            if g_nove < g(v)
                g(v) = g_nove;
                predchudce(v) = u;
            end
        end
    end
end

% Rekonstrukce cesty
if isinf(g(cil))
    cesta = []; delka_cesty = inf;
else
    cesta = []; u = cil;
    while u ~= 0
        cesta = [u, cesta];
        if u == start; break; end
        u = predchudce(u);
    end
    delka_cesty = g(cil);
end
end
