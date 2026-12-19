% run_gradient_descent.m
data_a_ztrata; % Nacteni x, y
alphas = [0.001, 0.01, 0.05, 0.5];
max_iter = 2000;

% Analyticke reseni
n = length(x);
a_exact = (n * sum(x .* y) - sum(x) * sum(y)) / (n * sum(x.^2) - sum(x)^2);
b_exact = mean(y) - a_exact * mean(x);

fprintf('Alpha\t| a\t\t| b\t\t| Finalni MSE\t| Iteraci do konvergence\n');
fprintf('----------------------------------------------------------------------\n');

figure(1); hold on;
best_alpha = 0.01;
best_a = 0; best_b = 0;

for i = 1:length(alphas)
    alpha = alphas(i);
    [a, b, loss_hist] = gradient_descent(x, y, alpha, max_iter);
    
    % Hrubý odhad konvergence (změna MSE < 1e-5)
    diffs = abs(diff(loss_hist));
    conv_idx = find(diffs < 1e-5, 1);
    if isempty(conv_idx), conv_idx = max_iter; end
    if isnan(loss_hist(end)), conv_idx = NaN; end % Pro divergenci
    
    fprintf('%.3f\t| %.4f\t| %.4f\t| %.4f\t| %d\n', alpha, a, b, loss_hist(end), conv_idx);
    
    plot(1:max_iter, loss_hist, 'DisplayName', sprintf('alpha = %.3f', alpha), 'LineWidth', 1.5);
    
    if alpha == best_alpha
        best_a = a; best_b = b;
    end
end

% Vizualizace: Konvergence MSE
set(gca, 'YScale', 'log');
xlabel('Cislo iterace');
ylabel('Hodnota MSE (logaritmicka skala)');
title('Graf konvergence ztratove funkce');
legend('Location', 'best');
grid on;
if ~exist('vysledky', 'dir'), mkdir('vysledky'); end
saveas(gcf, 'vysledky/konvergence_1r.png');

% Vizualizace: Regresni primka (pro alpha=0.01)
figure(2); hold on;
plot(x, y, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Data');
y_pred = best_a .* x + best_b;
plot(x, y_pred, 'b-', 'LineWidth', 2, 'DisplayName', 'Nalezena primka');
title(sprintf('Regrese (alpha=0.01): a = %.4f, b = %.4f', best_a, best_b));
legend('Location', 'best');
grid on;
saveas(gcf, 'vysledky/regrese_primka.png');

fprintf('\nAnalyticke reseni:\na = %.4f, b = %.4f\n', a_exact, b_exact);