function vizualizuj_hitori(mrizka, zacernene)
% VIZUALIZUJ_HITORI - Graficke zobrazeni Hitori mrizky
%
% Vstup:  mrizka    - puvodni mrizka s cisly
%         zacernene - logicka matice reseni
% Vystup: graficky vystup, PNG export
%
% Zobrazeni: zacernena pole maji cerne pozadi (bez cisla),
%            ostatni bile pozadi s cislem

    N = size(mrizka, 1);

    % Vytvoreni barevne matice
    barvy = ones(N, N, 3);  % Bile pozadi
    for i = 1:N
        for j = 1:N
            if zacernene(i, j)
                barvy(i, j, :) = [0.1, 0.1, 0.1];  % Cerne pozadi
            end
        end
    end

    image(barvy);
    axis equal tight;
    set(gca, 'XTick', 0.5:1:(N+0.5), 'YTick', 0.5:1:(N+0.5));
    set(gca, 'XTickLabel', [], 'YTickLabel', []);
    grid on;
    set(gca, 'GridColor', [0, 0, 0], 'GridAlpha', 1, 'LineWidth', 2);
    title('Hitori');
    hold on;

    % Vykresleni cisel (jen na bilych polich)
    for i = 1:N
        for j = 1:N
            if ~zacernene(i, j)
                text(j, i, num2str(mrizka(i, j)), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', 14, 'FontWeight', 'bold', ...
                    'Color', [0, 0, 0]);
            end
        end
    end
    hold off;
    drawnow;
end
