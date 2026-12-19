% MAPA_MEST Definice mapy mest
% Mapa: Alpov -> Hradec
% Mesta: 1=Alpov, 2=Borkov, 3=Dolany, 4=Grunov, 5=Hradec, 6=Filipov, 7=Edlov, 8=Cedrov

mesta = {'Alpov', 'Borkov', 'Dolany', 'Grunov', 'Hradec', 'Filipov', 'Edlov', 'Cedrov'};
% Indexy:    1        2         3        4         5          6          7        8

% Matice vzdalenosti silnicemi (symetricka), 0 = neni silnice
n = 8;
matice_vzdalenosti = zeros(n, n);

% Horni vetev: Alpov-Borkov-Dolany-Grunov-Hradec
matice_vzdalenosti(1,2) = 70;  matice_vzdalenosti(2,1) = 70;   % Alpov-Borkov
matice_vzdalenosti(2,3) = 170; matice_vzdalenosti(3,2) = 170;  % Borkov-Dolany
matice_vzdalenosti(3,4) = 60;  matice_vzdalenosti(4,3) = 60;   % Dolany-Grunov
matice_vzdalenosti(4,5) = 140; matice_vzdalenosti(5,4) = 140;  % Grunov-Hradec

% Dolni vetev: Alpov-Cedrov-Edlov-Filipov-Hradec
matice_vzdalenosti(1,8) = 95;  matice_vzdalenosti(8,1) = 95;   % Alpov-Cedrov
matice_vzdalenosti(8,7) = 85;  matice_vzdalenosti(7,8) = 85;   % Cedrov-Edlov
matice_vzdalenosti(7,6) = 110; matice_vzdalenosti(6,7) = 110;  % Edlov-Filipov
matice_vzdalenosti(6,5) = 60;  matice_vzdalenosti(5,6) = 60;   % Filipov-Hradec

% Letecke vzdalenosti do cile (Hradec = index 5)
% h = letecka vzdalenost z daneho mesta do Hradce
letecke_vzdalenosti = [250, 200, 120, 110, 0, 50, 140, 205];
% Alpov=250, Borkov=200, Dolany=120, Grunov=110, Hradec=0,
% Filipov=50, Edlov=140, Cedrov=205

start = 1;  % Alpov
cil   = 5;  % Hradec
