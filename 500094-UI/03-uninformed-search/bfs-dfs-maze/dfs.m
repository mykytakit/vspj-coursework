function [cesta, pocet_kroku, navstivene] = dfs(bludiste, start, cil)
% DFS - Prohledavani do hloubky (Depth-First Search)
%
% Pouziva zasobnik (LIFO) - vzdy odebira POSLEDNI prvek.
% NEGARANTUJE nejkratsi cestu - muze najit delsi cestu nez BFS.
%
% Vstup:
%   bludiste  - matice n x n (0 = volno, 1 = prekazka)
%   start     - [radek, sloupec] startovni pozice
%   cil       - [radek, sloupec] cilova pozice
%
% Vystup:
%   cesta        - Kx2 matice souradnic cesty (prazdna = cesta nenalezena)
%   pocet_kroku  - pocet prozkoumanych uzlu (kroky algoritmu)
%   navstivene   - logicka matice n x n (true = uzel byl prozkouman)

n = size(bludiste, 1);

% Inicializace vystupnich promennych
cesta = [];
pocet_kroku = 0;
navstivene = false(n, n);

% Matice rodichu: rodic(r,c,1) = radek rodice, rodic(r,c,2) = sloupec rodice
rodic = zeros(n, n, 2);

% Zasobnik: kazdy radek je jeden uzel [radek, sloupec]
zasobnik = start;

% Oznac startovni uzel jako navstiveny
navstivene(start(1), start(2)) = true;

% 4 smery pohybu: nahoru, dolu, vlevo, vpravo
smery = [-1 0; 1 0; 0 -1; 0 1];

% Hlavni smycka DFS
while ~isempty(zasobnik)
    % Odeber POSLEDNI prvek ze zasobniku (LIFO)
    aktualni = zasobnik(end, :);
    zasobnik(end, :) = [];
    pocet_kroku = pocet_kroku + 1;

    % Zkontroluj, zda jsme dosahli cile
    if isequal(aktualni, cil)
        % Rekonstrukce cesty zpetnym pruchodem pres rodice
        cesta = cil;
        uzel = cil;
        while ~isequal(uzel, start)
            r_rod = rodic(uzel(1), uzel(2), 1);
            c_rod = rodic(uzel(1), uzel(2), 2);
            uzel = [r_rod, c_rod];
            cesta = [uzel; cesta]; % pridej na zacatek cesty
        end
        return;
    end

    % Prozkoumej vsechny 4 sousedy
    for i = 1:4
        soused = aktualni + smery(i, :);
        sr = soused(1);
        sc = soused(2);

        % Zkontroluj hranice mrizky
        if sr < 1 || sr > n || sc < 1 || sc > n
            continue;
        end

        % Preskoc prekazky a uz navstivene uzly
        if bludiste(sr, sc) == 1 || navstivene(sr, sc)
            continue;
        end

        % Oznac souseda jako navstiveneho a zaznamenej rodice
        navstivene(sr, sc) = true;
        rodic(sr, sc, 1) = aktualni(1);
        rodic(sr, sc, 2) = aktualni(2);

        % Pridej souseda na KONEC zasobniku (LIFO - vrchol zasobniku)
        zasobnik = [zasobnik; soused];
    end
end

% Zasobnik je prazdny a cil nebyl nalezen - cesta neexistuje
% cesta zustava prazdna []

end