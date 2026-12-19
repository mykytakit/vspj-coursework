function vizualizuj_prostredi(prostredi, agent_pozice)
% VIZUALIZUJ_PROSTREDI Vykresli mapu GridWorldu s legendou.
%
% Vstup:
%   prostredi    - struktura z vytvor_prostredi
%   agent_pozice - (volitelne) [r, s] pozice agenta pro vykresleni modreho kruhu
%
% Barvy: bila=volno, cerna=zed, zelena=cil, cervena=past, modry kruh=agent.
%
% PROC: Pomoci imagesc + vlastni colormap zobrazime stavy mapy. Agent je
% vykreslen pres mapu pomoci plot, aby byl viditelny.

    if nargin < 2
        agent_pozice = [];
    end

    [R, S] = size(prostredi.mapa);

    % Pomocna matice pro barvy.
    % PROC: kodujeme typ pole cislem 0-3 a pripojime colormap
    M = zeros(R, S);          % 0 = volno (bila)
    M(prostredi.mapa == 1) = 1; % 1 = zed (cerna)
    M(prostredi.cil(1), prostredi.cil(2)) = 2; % 2 = cil (zelena)
    for k = 1:size(prostredi.pasti, 1)
        M(prostredi.pasti(k,1), prostredi.pasti(k,2)) = 3; % 3 = past (cervena)
    end

    % Vlastni 4-barevny colormap.
    % PROC: jednoznacne barvy pro kazdy typ pole
    cmap = [1.0 1.0 1.0;   % bila - volno
            0.1 0.1 0.1;   % cerna - zed
            0.2 0.7 0.2;   % zelena - cil
            0.85 0.15 0.15]; % cervena - past

    imagesc(M);
    colormap(gca, cmap);
    caxis([0 3]);

    hold on;
    % Mrizka pro lepsi orientaci.
    for i = 0.5:1:R+0.5
        plot([0.5, S+0.5], [i, i], 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
    end
    for j = 0.5:1:S+0.5
        plot([j, j], [0.5, R+0.5], 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
    end

    % Popisky startu a cile.
    text(prostredi.start(2), prostredi.start(1), 'S', ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', ...
        'FontSize', 12, 'Color', [0 0 0.8]);
    text(prostredi.cil(2), prostredi.cil(1), 'G', ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', ...
        'FontSize', 12, 'Color', 'white');

    % Vykresleni agenta jako modry kruh.
    if ~isempty(agent_pozice)
        plot(agent_pozice(2), agent_pozice(1), 'o', ...
            'MarkerSize', 14, 'MarkerFaceColor', [0.1 0.4 0.9], ...
            'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
    end

    axis equal tight;
    set(gca, 'YDir', 'reverse');
    xlabel('sloupec (s)');
    ylabel('radek (r)');
    title('GridWorld prostredi (S=start, G=cil)');
    hold off;
end
