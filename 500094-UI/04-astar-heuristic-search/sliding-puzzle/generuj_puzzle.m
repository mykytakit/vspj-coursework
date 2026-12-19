function [pocatecni_stav, cilovy_stav] = generuj_puzzle()
% GENERUJ_PUZZLE Vygeneruje resitelny nahodny pocatecni stav 8-puzzle
% Vystup:
%   pocatecni_stav - vektor 1x9 (0 = prazdne pole)
%   cilovy_stav    - vektor 1x9 ciloveho stavu

cilovy_stav = [1, 2, 3, 4, 5, 6, 7, 8, 0];

resitelny = false;
while ~resitelny
    % Nahodna permutace cisel 0-8
    pocatecni_stav = randperm(9) - 1;  % hodnoty 0..8
    resitelny = je_resitelny(pocatecni_stav);
end
end

function vysledek = je_resitelny(stav)
% Spocita pocet inverzi (bez prazdneho pole 0)
% Puzzle je resitelne prave kdyz pocet inverzi je sudy

cisla = stav(stav ~= 0);  % odebrat prazdne pole
n = length(cisla);
pocet_inverzi = 0;
for i = 1:n
    for j = i+1:n
        if cisla(i) > cisla(j)
            pocet_inverzi = pocet_inverzi + 1;
        end
    end
end
vysledek = mod(pocet_inverzi, 2) == 0;
end
