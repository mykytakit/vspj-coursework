% RUN_8PUZZLE Porovnani heuristik A* na 8-puzzle
% Generuje 20 resitelnych instanci a porovna 3 heuristiky

clear; clc;
rng(42);  % reproducibilita

cilovy_stav = [1, 2, 3, 4, 5, 6, 7, 8, 0];
N = 20;
heuristiky = {'manhattan', 'hamming', 'linearni'};

% Ulozeni vysledku: [delka, expandovane, cas] pro kazdy [instance x heuristika]
vysledky = zeros(N, 3, 3);  % [instance, heuristika, {delka,expand,cas}]
instance = cell(N, 1);

fprintf('Generuji a resim %d instanci 8-puzzle...\n\n', N);

for i = 1:N
    [poc, cil] = generuj_puzzle();
    instance{i} = poc;
    for h = 1:3
        [res, exp, t] = astar_puzzle(poc, cilovy_stav, heuristiky{h});
        if isempty(res)
            delka = NaN;
        else
            delka = length(res) - 1;
        end
        vysledky(i, h, 1) = delka;
        vysledky(i, h, 2) = exp;
        vysledky(i, h, 3) = t;
    end
    fprintf('Instance %2d: Manhattan=%d tahů, Hamming=%d tahů, Linearni=%d tahů\n', ...
        i, vysledky(i,1,1), vysledky(i,2,1), vysledky(i,3,1));
end

% -------------------------------------------------------
fprintf('\n========== STATISTIKY ==========\n');
nazvy = {'Manhattan', 'Hamming  ', 'Linearni '};
fprintf('%-12s | %8s %8s %8s | %10s %10s %10s | %10s\n', ...
    'Heuristika','Min(t)','Avg(t)','Max(t)', ...
    'Min(exp)','Avg(exp)','Max(exp)', 'Avg(cas)');
fprintf('%s\n', repmat('-', 1, 85));
for h = 1:3
    delky = vysledky(:,h,1);
    exps  = vysledky(:,h,2);
    casy  = vysledky(:,h,3);
    fprintf('%-12s | %8.1f %8.1f %8.1f | %10.1f %10.1f %10.1f | %10.4f s\n', ...
        nazvy{h}, min(delky), mean(delky), max(delky), ...
        min(exps), mean(exps), max(exps), mean(casy));
end

% -------------------------------------------------------
fprintf('\n=== Tabulka prvnich 5 instanci ===\n');
fprintf('%-4s | %-12s %-8s %-8s | %-12s %-8s %-8s | %-12s %-8s %-8s\n', ...
    'Inst', 'Manh(tah)', 'exp', 'cas', ...
              'Hamm(tah)', 'exp', 'cas', ...
              'Lin(tah)', 'exp', 'cas');
fprintf('%s\n', repmat('-',1,90));
for i = 1:min(5,N)
    fprintf('%-4d | %-12d %-8d %-8.4f | %-12d %-8d %-8.4f | %-12d %-8d %-8.4f\n', i, ...
        vysledky(i,1,1), vysledky(i,1,2), vysledky(i,1,3), ...
        vysledky(i,2,1), vysledky(i,2,2), vysledky(i,2,3), ...
        vysledky(i,3,1), vysledky(i,3,2), vysledky(i,3,3));
end

% -------------------------------------------------------
% VIZUALIZACE 1: Sloupcovy graf expandovanych uzlu
mkdir('vysledky');
figure('Position', [100 100 1100 500]);
data_exp = squeeze(vysledky(:,:,2));  % [20 x 3]
bar(data_exp);
xlabel('Instance');
ylabel('Pocet expandovanych uzlu');
title('Porovnani heuristik A* – expandovane uzly (20 instanci 8-puzzle)');
legend({'Manhattan','Hamming','Linearni konflikt'}, 'Location','northwest');
grid on;
set(gca, 'FontSize', 11);
saveas(gcf, 'vysledky/porovnani_heuristik_puzzle.png');
fprintf('\nGraf ulozen: vysledky/porovnani_heuristik_puzzle.png\n');

% -------------------------------------------------------
% VIZUALIZACE 2: Reseni prvni instance (manhattan)
[res1, ~, ~] = astar_puzzle(instance{1}, cilovy_stav, 'manhattan');
if ~isempty(res1)
    % Vyber pocatecni, 3 mezikroky, cilovy
    n_kroky = length(res1);
    if n_kroky >= 6
        idx_zobr = [1, round(n_kroky*0.25), round(n_kroky*0.5), round(n_kroky*0.75), n_kroky];
    elseif n_kroky >= 3
        idx_zobr = unique([1, round(linspace(1, n_kroky, 5))]);
    else
        idx_zobr = 1:n_kroky;
    end
    idx_zobr = unique(idx_zobr);
    n_panels = length(idx_zobr);

    figure('Position', [100 100 n_panels*220 320]);
    for k = 1:n_panels
        subplot(1, n_panels, k);
        hold on;

        stav_k = res1{idx_zobr(k)};
        % reshape s transponovanim - MATLAB je column-major
        mat_k = reshape(stav_k, 3, 3)';

        % Nakresli mrízku pomoci rectangle - zadne imagesc
        for r = 1:3
            for s = 1:3
                val = mat_k(r, s);
                if val == 0
                    % Prazdne pole - tmave
                    fc = [0.3 0.3 0.3];
                    txt = '';
                    clr = [1 1 1];
                else
                    fc = [0.95 0.95 0.95];
                    txt = num2str(val);
                    clr = [0.1 0.1 0.1];
                end
                % x = sloupec, y = (4 - radek) aby radek 1 byl nahore
                rectangle('Position', [s-1, 3-r, 1, 1], ...
                    'FaceColor', fc, 'EdgeColor', [0.2 0.2 0.2], 'LineWidth', 1.5);
                if ~isempty(txt)
                    text(s-0.5, 3-r+0.5, txt, ...
                        'HorizontalAlignment', 'center', ...
                        'VerticalAlignment', 'middle', ...
                        'FontSize', 20, 'FontWeight', 'bold', 'Color', clr);
                end
            end
        end

        xlim([0 3]); ylim([0 3]);
        axis equal; axis off;

        if k == 1
            title(sprintf('Pocatecni\n(krok 0)'), 'FontSize', 10, 'FontWeight', 'bold');
        elseif k == n_panels
            title(sprintf('Cilovy\n(krok %d)', idx_zobr(k)-1), 'FontSize', 10, 'FontWeight', 'bold');
        else
            title(sprintf('Krok %d', idx_zobr(k)-1), 'FontSize', 10);
        end
        hold off;
    end
    sgtitle('Vizualizace reseni 8-puzzle (Manhattan heuristika)', 'FontSize', 13, 'FontWeight', 'bold');
    saveas(gcf, 'vysledky/reseni_puzzle.png');
    fprintf('Graf ulozen: vysledky/reseni_puzzle.png\n');
end

fprintf('\nDokonceno.\n');
