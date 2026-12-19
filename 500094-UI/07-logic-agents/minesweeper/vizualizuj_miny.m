function vizualizuj_miny(miny)
% VIZUALIZUJ_MINY - Graficke zobrazeni herni mrizky Miny
%
% Vstup:  miny - struktura hry
% Vystup: graficky vystup (imagesc)
%
% Zobrazeni:
%   Neodkryta pole: seda barva
%   Odkryta prazdna pole: bila s cislem (1-8) nebo prazdna
%   Vlajky: cervena barva
%   Miny (po prohre): cerna barva

    N = miny.N;
    M = miny.M;

    % Vytvoreni barevne matice (RGB)
    barvy = zeros(N, M, 3);

    for i = 1:N
        for j = 1:M
            if miny.vlajky(i, j) && ~miny.odkryto(i, j)
                % Vlajka - cervena barva
                barvy(i, j, :) = [0.9, 0.1, 0.1];
            elseif ~miny.odkryto(i, j)
                % Neodkryte pole - seda barva
                barvy(i, j, :) = [0.7, 0.7, 0.7];
            elseif miny.pole(i, j) == -1
                % Mina (odkryta po prohre) - cerna barva
                barvy(i, j, :) = [0.1, 0.1, 0.1];
            else
                % Odkryte pole - bila barva
                barvy(i, j, :) = [1.0, 1.0, 1.0];
            end
        end
    end

    % Zobrazeni mrizky
    image(barvy);
    axis equal tight;
    set(gca, 'XTick', 0.5:1:(M+0.5), 'YTick', 0.5:1:(N+0.5));
    set(gca, 'XTickLabel', [], 'YTickLabel', []);
    grid on;
    set(gca, 'GridColor', [0.3, 0.3, 0.3], 'GridAlpha', 1, 'LineWidth', 1);
    title('Miny (Minesweeper)');
    hold on;

    % Barvy pro cisla 1-8
    barvy_cisel = {[0, 0, 1], [0, 0.5, 0], [1, 0, 0], [0, 0, 0.5], ...
                   [0.5, 0, 0], [0, 0.5, 0.5], [0, 0, 0], [0.5, 0.5, 0.5]};

    % Vykresleni cisel a symbolu
    for i = 1:N
        for j = 1:M
            if miny.odkryto(i, j) && miny.pole(i, j) > 0
                % Zobrazit cislo
                barva = barvy_cisel{miny.pole(i, j)};
                text(j, i, num2str(miny.pole(i, j)), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', 12, 'FontWeight', 'bold', ...
                    'Color', barva);
            elseif miny.odkryto(i, j) && miny.pole(i, j) == -1
                % Zobrazit minu
                text(j, i, '*', ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', 16, 'FontWeight', 'bold', ...
                    'Color', [1, 1, 1]);
            elseif miny.vlajky(i, j) && ~miny.odkryto(i, j)
                % Zobrazit vlajku
                text(j, i, 'F', ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', 12, 'FontWeight', 'bold', ...
                    'Color', [1, 1, 1]);
            end
        end
    end
    hold off;
    drawnow;
end
