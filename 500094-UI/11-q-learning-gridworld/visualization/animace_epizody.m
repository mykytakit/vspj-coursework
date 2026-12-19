function animace_epizody(prostredi, Q, jmeno_souboru)
% ANIMACE_EPIZODY Spusti agenta podle naucene policy a ulozi prubeh jako GIF.
%
% Vstup:
%   prostredi     struktura z vytvor_prostredi
%   Q             naucena Q-tabulka [R x S x 4]
%   jmeno_souboru nazev vystupniho GIF souboru
%
% PROC: Animace ukazuje, jak agent v greedy rezimu (bez exploration)
% projde od startu k cili. Pokud politika konverguje, mela by trasa byt kratka.

    % Vytvoreni neviditelneho figure pro GIF snimky.
    % PROC: 'Visible','off' zabrani otevirani okna pri behu skriptu
    fig = figure('Visible', 'off', 'Position', [100, 100, 600, 600]);

    stav = prostredi.start;
    je_terminal = false;
    krok = 0;
    max_kroky = 100; % ochrana pred zacyklenim
    delay = 0.2;     % sekundy mezi snimky GIF

    while ~je_terminal && krok < max_kroky
        krok = krok + 1;

        % Vykresli mapu s aktualni pozici agenta.
        clf(fig);
        vizualizuj_prostredi(prostredi, stav);
        title(sprintf('Animace politiky - krok %d', krok));
        drawnow;

        % Zachyt snimku.
        % PROC: getframe vrati pixelovy obrazek aktualniho figure
        frame = getframe(fig);
        im = frame2im(frame);
        [A, map] = rgb2ind(im, 256);

        % Zapis snimku do GIF.
        if krok == 1
            % Prvni snimek - vytvori soubor.
            imwrite(A, map, jmeno_souboru, 'gif', ...
                'LoopCount', Inf, 'DelayTime', delay);
        else
            % Dalsi snimky - append.
            imwrite(A, map, jmeno_souboru, 'gif', ...
                'WriteMode', 'append', 'DelayTime', delay);
        end

        % Vyber greedy akci (bez exploration).
        % PROC: epsilon = 0 - chceme videt, co se agent skutecne naucil
        [~, akce] = max(Q(stav(1), stav(2), :));

        % Proved akci.
        [novy_stav, ~, je_terminal] = proved_akci(prostredi, stav, akce);

        % Pokud akce nikam nevedla (zed/hranice), abort - jinak nekonecna smycka.
        if novy_stav(1) == stav(1) && novy_stav(2) == stav(2)
            % V naucene politice by se to stat nemelo, ale pojistka pro neujistene.
            warning('Agent uvazl ve stavu [%d,%d] s akci %d - politika neuplna.', ...
                stav(1), stav(2), akce);
            break;
        end

        stav = novy_stav;
    end

    % Pridej posledni snimek (terminalni stav, delsi delay).
    % PROC: divak chce videt, ze agent dosel do cile
    clf(fig);
    vizualizuj_prostredi(prostredi, stav);
    if je_terminal
        % Zjistime, zda je to cil nebo past.
        if stav(1) == prostredi.cil(1) && stav(2) == prostredi.cil(2)
            title(sprintf('Cil dosazen v %d krocich!', krok));
        else
            title(sprintf('Past v kroku %d', krok));
        end
    else
        title(sprintf('Limit %d kroku - agent nedosel do cile', krok));
    end
    drawnow;
    frame = getframe(fig);
    im = frame2im(frame);
    [A, map] = rgb2ind(im, 256);
    imwrite(A, map, jmeno_souboru, 'gif', ...
        'WriteMode', 'append', 'DelayTime', 1.5);

    close(fig);
    fprintf('GIF animace ulozena: %s (%d kroku)\n', jmeno_souboru, krok);
end
