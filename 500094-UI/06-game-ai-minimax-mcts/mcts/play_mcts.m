function play_mcts()
% PLAY_MCTS Piskvorky 3x3 -- Clovek vs MCTS AI
%
% Spusteni: >> play_mcts
%
% Na zacatku si zvolite:
%   - Pocet MCTS simulaci na tah (100 / 500 / 1000 / 5000)
%   - Jestli chcete hrat jako X (prvni) nebo O (druhy)

    clc;
    fprintf('=========================================\n');
    fprintf('      PISKVORKY 3x3 -- MCTS AI\n');
    fprintf('=========================================\n\n');

    % ---- Pocet simulaci ----
    fprintf('Pocet MCTS simulaci na tah:\n');
    fprintf('  100   -- rychle, obcas chybuje\n');
    fprintf('  500   -- dobre, vetsinou neremiizuje\n');
    fprintf('  1000  -- velmi dobre, prakticky neporazitelny\n');
    fprintf('  5000  -- maximal, pomale\n\n');

    ps = 0;
    while ps <= 0
        ps = input('Zadejte pocet simulaci: ');
        if ~isnumeric(ps) || numel(ps) ~= 1 || ps <= 0
            fprintf('Zadejte kladne cele cislo.\n');
            ps = 0;
        end
    end
    ps = round(ps);
    fprintf('Nastaveno: %d simulaci na tah.\n\n', ps);

    % ---- Volba symbolu ----
    fprintf('Hrajete jako X (prvni) nebo O (druhy)?\n');
    volba = '';
    while ~strcmpi(volba, 'x') && ~strcmpi(volba, 'o')
        volba = input('Zadejte X nebo O: ', 's');
        if isempty(volba), volba = ''; end
    end

    if strcmpi(volba, 'x')
        clovek = 1; ai = 2;
        fprintf('\nHrajete jako X (prvni). AI hraje jako O.\n\n');
    else
        clovek = 2; ai = 1;
        fprintf('\nHrajete jako O (druhy). AI hraje jako X (prvni).\n\n');
    end

    % ---- Hlavni smycka ----
    deska    = inicializuj_desku();
    aktualni = 1;
    bezi     = true;

    fprintf('Zadavejte pozici jako radek a sloupec (1 az 3).\n');
    zobraz_desku(deska);

    while bezi
        if aktualni == clovek
            % Tah cloveka
            fprintf('Vas tah (%s):\n', sym(aktualni));
            ok = false;
            while ~ok
                r = input('  Radek  (1-3): ');
                s = input('  Sloupec (1-3): ');
                if ~isnumeric(r) || ~isnumeric(s) || ...
                   numel(r)~=1 || numel(s)~=1 || ...
                   r<1 || r>3 || s<1 || s>3
                    fprintf('  Neplatny vstup.\n');
                elseif deska(r,s) ~= 0
                    fprintf('  Pole obsazeno.\n');
                else
                    ok = true;
                end
            end
        else
            % Tah MCTS AI
            fprintf('MCTS AI (%s) premysli (%d simulaci)...\n', sym(aktualni), ps);
            t = tic;
            [r, s] = mcts_agent(deska, ps, ai);
            fprintf('AI hraje na [%d, %d]  (%.2f s)\n', r, s, toc(t));
        end

        deska(r, s) = aktualni;
        zobraz_desku(deska);

        if je_vitez(deska, aktualni)
            if aktualni == clovek
                fprintf('*** GRATULUJEME! Vyhravate! ***\n\n');
            else
                fprintf('*** MCTS AI vyhrava! ***\n\n');
            end
            bezi = false;
        elseif je_remiza(deska)
            fprintf('*** Remiza! ***\n\n');
            bezi = false;
        else
            aktualni = 3 - aktualni;
        end
    end
end

% =========================================================================
%  LOKALNI SUBFUNKCE -- herni logika
% =========================================================================

function deska = inicializuj_desku()
    deska = zeros(3,3);
end

function zobraz_desku(deska)
    symboly = {'.','X','O'};
    fprintf('\n    1   2   3\n');
    fprintf('  +-----------+\n');
    for r = 1:3
        fprintf('%d | ', r);
        for s = 1:3
            fprintf(' %s ', symboly{deska(r,s)+1});
        end
        fprintf('|\n');
    end
    fprintf('  +-----------+\n\n');
end

function vitez = je_vitez(deska, hrac)
    vitez = false;
    for r = 1:3
        if all(deska(r,:)==hrac), vitez=true; return; end
    end
    for s = 1:3
        if all(deska(:,s)==hrac), vitez=true; return; end
    end
    if all(diag(deska)==hrac),         vitez=true; return; end
    if all(diag(fliplr(deska))==hrac), vitez=true; end
end

function remiza = je_remiza(deska)
    remiza = all(deska(:)~=0) && ~je_vitez(deska,1) && ~je_vitez(deska,2);
end

function s = sym(hrac)
    if hrac==1, s='X'; else, s='O'; end
end
