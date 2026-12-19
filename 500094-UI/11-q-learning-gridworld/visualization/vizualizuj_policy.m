function vizualizuj_policy(prostredi, Q)
% VIZUALIZUJ_POLICY Vykresli mapu se sipkami nejlepsi akce v kazdem volnem poli.
%
% Vstup:
%   prostredi struktura prostredi
%   Q         [R x S x 4] naucena Q-tabulka
%
% PROC: Sipky vizualizuji optimalni politiku pi*(s) = argmax_a Q(s,a).
% V dobre naucenem prostredi by sipky mely smerovat k cili a obchazet pasti.

    [R, S] = size(prostredi.mapa);

    % Nejprve podklad - mapa prostredi.
    vizualizuj_prostredi(prostredi);
    hold on;

    % Vektory smeru pro 4 akce - offset 0.35 ze stredu policka.
    % PROC: kratsi sipky se nepekryvaji; smer pixelu obraceny pro zobrazeni
    % Akce: 1=nahoru (-r), 2=dolu (+r), 3=doleva (-s), 4=doprava (+s)
    offset = 0.35;
    smery_dy = [-offset,  offset,  0,       0     ]; % radkovy posun (y)
    smery_dx = [ 0,       0,      -offset,  offset]; % sloupcovy posun (x)

    % Pro kazde volne pole najdi argmax akci a vykresli sipku.
    for i = 1:R
        for j = 1:S
            % Preskocime: zdi, cil, pasti.
            if prostredi.mapa(i, j) == 1
                continue;
            end
            if i == prostredi.cil(1) && j == prostredi.cil(2)
                continue;
            end
            je_past = false;
            for k = 1:size(prostredi.pasti, 1)
                if prostredi.pasti(k, 1) == i && prostredi.pasti(k, 2) == j
                    je_past = true;
                    break;
                end
            end
            if je_past
                continue;
            end

            % Najdi nejlepsi akci.
            [~, nejlepsi_akce] = max(Q(i, j, :));
            dx = smery_dx(nejlepsi_akce);
            dy = smery_dy(nejlepsi_akce);

            % Vykresli sipku - quiver(x, y, u, v, scale=0)
            % PROC: scale=0 zachovava nas explicitni offset
            quiver(j, i, dx, dy, 0, ...
                'Color', [0.0 0.2 0.7], 'LineWidth', 1.6, ...
                'MaxHeadSize', 2.0, 'AutoScale', 'off');
        end
    end

    title('Sipky politiky (argmax_a Q(s, a))');
    hold off;
end
