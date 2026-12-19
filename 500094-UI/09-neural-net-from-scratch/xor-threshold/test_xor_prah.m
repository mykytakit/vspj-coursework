% TEST_XOR_PRAH - Testovaci skript pro XOR sit s prahovou funkci

fprintf('=== TEST XOR SITE S PRAHOVOU FUNKCI ===\n\n');
fprintf('x1  x2  | skryty (h) | vystup (y) | ocekavano | spravne?\n');
fprintf('---------------------------------------------------------\n');

% Pravdivostni tabulka XOR
vstupy = [0 0; 0 1; 1 0; 1 1];
ocekavano = [0; 1; 1; 0];

pocet_spravne = 0;

for i = 1:4
    x1 = vstupy(i, 1);
    x2 = vstupy(i, 2);
    
    % Skryty neuron
    h = perceptron_prah([x1, x2], [0.3, 0.3], 0.5);
    
    % Vystupni neuron
    y = xor_sit_prah(x1, x2);
    
    % Porovnani
    spravne = (y == ocekavano(i));
    if spravne
        pocet_spravne = pocet_spravne + 1;
        stav = 'ANO';
    else
        stav = 'NE ';
    end
    
    fprintf(' %d   %d  |     %d      |     %d      |     %d     |  %s\n', ...
        x1, x2, h, y, ocekavano(i), stav);
end

fprintf('\nUspesnost: %d/4 (%.0f%%)\n', pocet_spravne, pocet_spravne/4*100);
