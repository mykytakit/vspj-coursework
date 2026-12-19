% UCENI_BACKPROP - Uceni site backpropagation pro EKVIVALENCI (XNOR)
%
% Postup:
%   1. Inicializace vah nahodne
%   2. Trenovaci smycka (epochy)
%   3. Pro kazdy vzor: dopredny pruchod + backpropagation + aktualizace vah
%   4. Zobrazeni vysledku

rng(42);  % fixni seed pro reprodukovatelnost

%% --- Parametry uceni ---
lr        = 1.0;     % learning rate (rychlost uceni)
max_epoch = 20000;   % maximalni pocet epoch
cil_chyba = 0.01;    % cilova MSE

%% --- Trenovaci data: EKVIVALENCE (XNOR) ---
X = [0 0; 0 1; 1 0; 1 1];  % vstupy (4 x 2)
T = [1; 0; 0; 1];           % cilove vystupy

%% --- Inicializace vah (male nahodne hodnoty) ---
W.ih = randn(2, 2) * 0.5;  % vahy vstup -> skryta vrstva (2x2)
W.ho = randn(2, 1) * 0.5;  % vahy skryta vrstva -> vystup (2x1)
b.h  = randn(2, 1) * 0.5;  % biasy skrytych neuronu (2x1)
b.o  = randn(1, 1) * 0.5;  % bias vystupniho neuronu (skalar)

%% --- Hlavni trenovaci smycka ---
mse_historie = zeros(max_epoch, 1);

for epoch = 1:max_epoch
    
    % Vnitřní smycka přes 4 trenovaci vzory
    for i = 1:4
        x1 = X(i, 1);
        x2 = X(i, 2);
        t  = T(i);
        
        %-- DOPREDNY PRUCHOD --
        [y, h1, h2] = sit_ekvivalence(x1, x2, W, b);
        
        %-- ZPETNY PRUCHOD (Backpropagation) --
        % Chyba vystupniho neuronu
        delta_o = (y - t) * y * (1 - y);
        
        % Chyba skrytych neuronu (propagace zpet pres vahy W.ho)
        delta_h1 = delta_o * W.ho(1) * h1 * (1 - h1);
        delta_h2 = delta_o * W.ho(2) * h2 * (1 - h2);
        
        %-- AKTUALIZACE VAH (gradient descent) --
        % Vahy skryta -> vystup
        W.ho(1) = W.ho(1) - lr * delta_o * h1;
        W.ho(2) = W.ho(2) - lr * delta_o * h2;
        b.o     = b.o     - lr * delta_o;
        
        % Vahy vstup -> skryta (H1)
        W.ih(1,1) = W.ih(1,1) - lr * delta_h1 * x1;
        W.ih(2,1) = W.ih(2,1) - lr * delta_h1 * x2;
        b.h(1)    = b.h(1)    - lr * delta_h1;
        
        % Vahy vstup -> skryta (H2)
        W.ih(1,2) = W.ih(1,2) - lr * delta_h2 * x1;
        W.ih(2,2) = W.ih(2,2) - lr * delta_h2 * x2;
        b.h(2)    = b.h(2)    - lr * delta_h2;
    end
    
    % Vypocet celkove chyby MSE pres vsechny vzory
    mse = 0;
    for i = 1:4
        y_i = sit_ekvivalence(X(i,1), X(i,2), W, b);
        mse = mse + (y_i - T(i))^2;
    end
    mse = mse / 4;
    mse_historie(epoch) = mse;
    
    % Vypis stavu kazdych 1000 epoch
    if mod(epoch, 1000) == 0
        fprintf('Epocha %5d | MSE = %.6f\n', epoch, mse);
    end
    
    % Ukonceni pri dosazeni cilove chyby
    if mse < cil_chyba
        fprintf('\nKonvergence dosazena v epoche %d (MSE = %.6f)\n', epoch, mse);
        mse_historie = mse_historie(1:epoch);
        break;
    end
end

%% --- Ulozeni naucene site do workspace pro test_ekvivalence.m ---
save('naucena_sit.mat', 'W', 'b', 'mse_historie');
fprintf('\nNaucena sit ulozena do naucena_sit.mat\n');

%% --- Graf prubeh uceni ---
% Vytvorit slozku vysledky pokud neexistuje
if ~exist('vysledky', 'dir')
    mkdir('vysledky');
end

figure('Visible', 'off');
plot(1:length(mse_historie), mse_historie, 'b-', 'LineWidth', 1.5);
xlabel('Epocha');
ylabel('MSE (Mean Squared Error)');
title('Prubeh uceni site - EKVIVALENCE');
grid on;
yline(cil_chyba, 'r--', 'LineWidth', 1.5, 'Label', sprintf('Cilova chyba %.2f', cil_chyba));
saveas(gcf, 'vysledky/prubeh_uceni.png');
fprintf('Graf prubeh_uceni.png ulozen.\n');