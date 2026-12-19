function [pocatecni_stav, cilovy_stav] = generuj_puzzle15()
% GENERUJ_PUZZLE15 Vygeneruje resitelny nahodny pocatecni stav 15-puzzle
% Pro 15-puzzle (4x4) je pravidlo resitelnosti slozitejsi nez pro 8-puzzle:
%   - Spocitame pocet inverzi
%   - Zjistime radek prazdneho pole od spodu (1 = posledni radek)
%   - Puzzle je resitelne kdyz:
%       (pocet_inverzi je sudy) XOR (prazdne pole je na liche radce od spodu)
% Vystup:
%   pocatecni_stav - vektor 1x16 (0 = prazdne pole)
%   cilovy_stav    - vektor 1x16

cilovy_stav = [1,2,3,4, 5,6,7,8, 9,10,11,12, 13,14,15,0];

resitelny = false;
while ~resitelny
    pocatecni_stav = randperm(16) - 1;  % hodnoty 0..15
    resitelny = je_resitelny15(pocatecni_stav);
end
end

function vysledek = je_resitelny15(stav)
% Resitelnost 15-puzzle:
%   Najdi pozici prazdneho pole (0), spocitej inverze bez prazdneho
%   Radek prazdneho od spodu (1-indexovany): blank_row_from_bottom
%   Resitelne kdyz: mod(inverze + blank_row_from_bottom, 2) == 0

cisla = stav(stav ~= 0);
n = length(cisla);
pocet_inverzi = 0;
for i = 1:n
    for j = i+1:n
        if cisla(i) > cisla(j)
            pocet_inverzi = pocet_inverzi + 1;
        end
    end
end

pos_prazdne = find(stav == 0);  % 1-indexed linearni pozice
radek_od_shora = ceil(pos_prazdne / 4);  % 1=prvni radek, 4=posledni
radek_od_spodu = 4 - radek_od_shora + 1;

vysledek = mod(pocet_inverzi + radek_od_spodu, 2) == 0;
end
