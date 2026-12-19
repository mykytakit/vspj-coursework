% data_a_ztrata.m
% Definuje trenovaci data
x = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
y = [2.1, 4.0, 5.8, 8.2, 9.9, 12.1, 14.0, 15.9, 18.1, 20.0];

function L = mse_loss(a, b, x, y)
    % Vypocte predikci
    y_pred = a .* x + b;
    % Vypocte chybu
    e = y - y_pred;
    % Vrati hodnotu MSE ztratove funkce
    L = mean(e.^2);
end