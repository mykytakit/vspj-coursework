% TEST_EKVIVALENCE - Test naucene site pro EKVIVALENCI + vizualizace
%
% Spusti uceni, otestuje sit, vykresli graf a rozhodovaci hranici

%% 1. Spustit uceni
fprintf('Spoustim uceni backpropagation...\n\n');
uceni_backprop;

%% 2. Nacist naucene vahy
load('naucena_sit.mat', 'W', 'b', 'mse_historie');

%% 3. Testovani vsech 4 vstupu
X = [0 0; 0 1; 1 0; 1 1];
T = [1; 0; 0; 1];

fprintf('\n=== TEST SITE PRO EKVIVALENCI ===\n\n');
fprintf('x1  x2  | vystup (y) | zaokrouhleno | ocekavano | spravne?\n');
fprintf('--------------------------------------------------------------\n');

pocet_spravne = 0;

for i = 1:4
    x1 = X(i, 1);
    x2 = X(i, 2);
    
    y = sit_ekvivalence(x1, x2, W, b);
    y_round = round(y);
    
    spravne = (y_round == T(i));
    if spravne
        pocet_spravne = pocet_spravne + 1;
        stav = 'ANO';
    else
        stav = 'NE ';
    end
    
    fprintf(' %d   %d  |   %.4f   |      %d       |     %d     |  %s\n', ...
        x1, x2, y, y_round, T(i), stav);
end

fprintf('\nUspesnost: %d/4 (%.0f%%)\n', pocet_spravne, pocet_spravne/4*100);

%% 4. Graf prubeh uceni (ulozi se v uceni_backprop.m)
fprintf('\nGraf prubeh_uceni.png uz byl ulozen behem uceni.\n');

%% 5. Rozhodovaci hranice
fprintf('Vykresluji rozhodovaci hranici...\n');

% Mrizka 100x100 bodu v rozsahu [-0.5, 1.5]
[xx, yy] = meshgrid(linspace(-0.5, 1.5, 100), linspace(-0.5, 1.5, 100));
zz = zeros(size(xx));

% Vypocet vystupu site pro kazdy bod mrizky
for k = 1:numel(xx)
    zz(k) = sit_ekvivalence(xx(k), yy(k), W, b);
end

figure('Visible', 'off');
contourf(xx, yy, zz, 20, 'LineStyle', 'none');
colorbar;
colormap(flipud(colormap('cool')));
hold on;

% Trenovaci body: kolecka pro tridu 1, krizky pro tridu 0
trida1 = T == 1;  % EKVIVALENCE = 1: (0,0) a (1,1)
trida0 = T == 0;  % EKVIVALENCE = 0: (0,1) a (1,0)

scatter(X(trida1, 1), X(trida1, 2), 120, 'wo', ...
    'LineWidth', 2.5, 'DisplayName', 'EKVI = 1');
scatter(X(trida0, 1), X(trida0, 2), 120, 'wx', ...
    'LineWidth', 2.5, 'DisplayName', 'EKVI = 0');

% Popisky bodu
for i = 1:4
    text(X(i,1) + 0.07, X(i,2) + 0.07, ...
        sprintf('(%d,%d)=%d', X(i,1), X(i,2), T(i)), ...
        'Color', 'white', 'FontSize', 10, 'FontWeight', 'bold');
end

xlabel('x1');
ylabel('x2');
title('Rozhodovaci hranice - EKVIVALENCE (XNOR)');
legend('Location', 'northeast');
contour(xx, yy, zz, [0.5 0.5], 'k-', 'LineWidth', 2);  % hranice pri 0.5

saveas(gcf, 'vysledky/rozhodovaci_hranice.png');
fprintf('Graf rozhodovaci_hranice.png ulozen.\n');

fprintf('\nHotovo! Vsechny soubory jsou ulozeny ve vysledky/\n');