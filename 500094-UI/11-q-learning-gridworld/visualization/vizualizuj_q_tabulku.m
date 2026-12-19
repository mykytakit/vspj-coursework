function vizualizuj_q_tabulku(Q)
% VIZUALIZUJ_Q_TABULKU Zobrazi 4 heatmapy Q-hodnot - po jedne pro kazdou akci.
%
% Vstup:
%   Q [R x S x 4] naucena Q-tabulka
%
% PROC: Pro kazdou akci samostatna heatmapa ukazuje, jak agent ohodnocuje
% provedeni teto akce v ruznych stavech. Spolecny barevny rozsah by mohl
% pomoci porovnavat - zde necham individualni colorbar pro kazdy subplot.

    nazvy_akci = {'1: nahoru', '2: dolu', '3: doleva', '4: doprava'};

    % Spolecny rozsah barev pro vsechny subploty.
    % PROC: aby barvy byly porovnatelne mezi akcemi
    cmin = min(Q(:));
    cmax = max(Q(:));

    for a = 1:4
        subplot(2, 2, a);
        imagesc(Q(:, :, a));
        colormap(parula);
        caxis([cmin, cmax]);
        colorbar;
        axis equal tight;
        set(gca, 'YDir', 'reverse');
        xlabel('sloupec (s)');
        ylabel('radek (r)');
        title(sprintf('Q(s, a=%s)', nazvy_akci{a}));
    end

    sgtitle('Q-hodnoty po akcich (spolecny barevny rozsah)');
end
