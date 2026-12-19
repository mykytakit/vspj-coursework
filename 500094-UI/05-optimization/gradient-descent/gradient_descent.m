% gradient_descent.m
function [a, b, loss_history] = gradient_descent(x, y, alpha, max_iter)
    % Inicializace parametru
    a = 0;
    b = 0;
    n = length(x);
    loss_history = zeros(1, max_iter);
    
    for i = 1:max_iter
        % 1. Vypocet predikce a chyb
        y_pred = a .* x + b;
        e = y - y_pred;
        
        % 2. Zaznam hodnoty ztratove funkce
        loss_history(i) = mean(e.^2);
        
        % 3. Vypocet gradientu dL/da a dL/db
        dL_da = -(2/n) * sum(x .* e);
        dL_db = -(2/n) * sum(e);
        
        % 4. Aktualizace parametru (zaporny gradient)
        a = a - alpha * dL_da;
        b = b - alpha * dL_db;
    end
end