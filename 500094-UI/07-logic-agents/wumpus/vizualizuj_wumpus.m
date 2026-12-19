function vizualizuj_wumpus(svet, kb, zobraz_vse)
% VIZUALIZUJ_WUMPUS - Graficke zobrazeni sveta Wumpus World
%
% Vstup:  svet       - struktura sveta
%         kb         - baze znalosti (muze byt [])
%         zobraz_vse - true = zobrazit cely svet, false = jen co agent vi

    N = svet.N;
    barvy = ones(N, N, 3) * 0.5;  % Seda (neznamo)

    for i = 1:N
        for j = 1:N
            if zobraz_vse || (~isempty(kb) && kb.navstivena(i, j))
                barvy(i, j, :) = [0.9, 0.9, 0.8];  % Svetla (navstivene)
            end
            if ~isempty(kb) && kb.bezpecna(i, j) && ~kb.navstivena(i, j)
                barvy(i, j, :) = [0.7, 0.9, 0.7];  % Zelena (bezpecne)
            end
            if ~isempty(kb) && kb.mozny_wumpus(i, j)
                barvy(i, j, :) = [0.9, 0.7, 0.5];  % Oranzova (mozny wumpus)
            end
            if ~isempty(kb) && kb.mozna_jama(i, j)
                barvy(i, j, :) = [0.8, 0.8, 0.5];  % Zluta (mozna jama)
            end
        end
    end

    image(barvy);
    axis equal tight;
    set(gca, 'XTick', 0.5:1:(N+0.5), 'YTick', 0.5:1:(N+0.5));
    set(gca, 'XTickLabel', [], 'YTickLabel', []);
    grid on;
    set(gca, 'GridColor', [0, 0, 0], 'GridAlpha', 1, 'LineWidth', 2);
    hold on;

    for i = 1:N
        for j = 1:N
            popisky = {};
            if zobraz_vse
                if svet.jamy(i, j)
                    popisky{end+1} = 'JAM';
                end
                if isequal([i, j], svet.wumpus_pozice) && svet.wumpus_ziv
                    popisky{end+1} = 'WUM';
                end
                if isequal([i, j], svet.zlato_pozice) && ~svet.zlato_vzato
                    popisky{end+1} = 'ZLA';
                end
            end
            if isequal([i, j], svet.agent_pozice)
                popisky{end+1} = 'AGT';
            end

            if ~isempty(popisky)
                text(j, i, strjoin(popisky, ','), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', 9, 'FontWeight', 'bold');
            end

            % Souradnice
            text(j-0.4, i-0.4, sprintf('[%d,%d]', i, j), ...
                'FontSize', 6, 'Color', [0.4, 0.4, 0.4]);
        end
    end

    hold off;
    title('Wumpus World');
    drawnow;
end
