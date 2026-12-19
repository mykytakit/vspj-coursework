function [radek, sloupec] = mcts_agent(deska, pocet_simulaci, ai_hrac)
% MCTS_AGENT Vybere nejlepsi tah pomoci Monte Carlo Tree Search (MCTS)
%
% Ctyr-fazovy MCTS: Selekce -> Expanze -> Simulace -> Zpetna propagace
%
% UCB1 vzorec pro selekci:
%   UCB1(i) = w_i/n_i + C * sqrt( ln(N) / n_i )
%   kde w_i = vyhry, n_i = navstevy uzlu i, N = navstevy rodice, C = sqrt(2)
%
% Vstup:
%   deska          - 3x3 matice (0=prazdne, 1=X, 2=O)
%   pocet_simulaci - pocet playoutu (doporuceno: 100 az 5000)
%   ai_hrac        - cislo hrace AI (default: 2)
%
% Vystup:
%   radek, sloupec - nejlepsi tah (indexy 1..3)

    if nargin < 3
        ai_hrac = 2;
    end

    % Zjistit, ktery hrac je na tahu (X vzdy zacina, strida se)
    hrac_na_tahu = zjisti_hrac(deska);

    % --- Inicializace korene ---
    % Kazdy uzel: deska, rodic_idx, tah [r s], hrac_ktery_hral,
    %             hrac_na_tahu, navstevy, vyhry, potomci, nezkousene_tahy
    koren = vytvor_uzel(deska, 0, [0 0], 0, hrac_na_tahu);
    uzly  = {koren};

    % --- Hlavni MCTS smycka ---
    for sim = 1:pocet_simulaci

        % 1. SELEKCE -- od korene pomoci UCB1 az k nerozvinutemu uzlu
        [idx, uzly] = selekce(uzly, 1);

        % 2. EXPANZE -- pridej potomka pro jeden neprozkoumany tah
        if ~je_terminal(uzly{idx}.deska) && ...
           ~isempty(uzly{idx}.nezkousene_tahy)
            [idx, uzly] = expanze(uzly, idx);
        end

        % 3. SIMULACE -- nahodna hra az do konce (playout)
        vysledek = simulace(uzly{idx}.deska, uzly{idx}.hrac_na_tahu);

        % 4. ZPETNA PROPAGACE -- aktualizuj statistiky ke koreni
        uzly = zpetna_propagace(uzly, idx, vysledek);
    end

    % Vrat tah potomka korene s nejvicse navstevami
    potomci = uzly{1}.potomci;
    if isempty(potomci)
        % Nebyla zadna simulace nebo zadny tah -- nahodny tah
        pos = volne_pozice(deska);
        radek = pos(1,1); sloupec = pos(1,2);
        return;
    end

    nejlepsi  = -1;
    vit_idx   = potomci(1);
    for i = 1:length(potomci)
        p = potomci(i);
        if uzly{p}.navstevy > nejlepsi
            nejlepsi = uzly{p}.navstevy;
            vit_idx  = p;
        end
    end

    radek   = uzly{vit_idx}.tah(1);
    sloupec = uzly{vit_idx}.tah(2);
end


% =========================================================================
%  MCTS SUBFUNKCE
% =========================================================================

function uzel = vytvor_uzel(deska, rodic_idx, tah, hrac_ktery_hral, hrac_na_tahu)
% VYTVOR_UZEL Vytvori novy uzel MCTS stromu
    uzel.deska           = deska;
    uzel.rodic           = rodic_idx;
    uzel.tah             = tah;
    uzel.hrac_ktery_hral = hrac_ktery_hral;  % Kdo tahoval do tohoto uzlu
    uzel.hrac_na_tahu    = hrac_na_tahu;     % Kdo tahuje z tohoto uzlu
    uzel.navstevy        = 0;
    uzel.vyhry           = 0;
    uzel.potomci         = [];
    uzel.nezkousene_tahy = volne_pozice(deska);
end

% -------------------------------------------------------------------------

function [idx, uzly] = selekce(uzly, koren_idx)
% SELEKCE Vybira uzly pomoci UCB1 od korene, dokud nenarazis na
%         nerozvinute nebo terminalni

    idx = koren_idx;
    while ~isempty(uzly{idx}.potomci) && ...
          isempty(uzly{idx}.nezkousene_tahy) && ...
          ~je_terminal(uzly{idx}.deska)
        idx = ucb1(uzly, idx);
    end
end

% -------------------------------------------------------------------------

function vybrany = ucb1(uzly, parent_idx)
% UCB1 Vybere potomka s nejvyssim UCB1 skorem
%   UCB1 = w_i/n_i + C * sqrt( ln(N) / n_i ),  C = sqrt(2)

    C       = sqrt(2);
    potomci = uzly{parent_idx}.potomci;
    N       = uzly{parent_idx}.navstevy;

    nejlepsi = -Inf;
    vybrany  = potomci(1);

    for i = 1:length(potomci)
        p = potomci(i);
        if uzly{p}.navstevy == 0
            % Nenavstiveny uzel ma prioritu (UCB1 = Inf)
            vybrany = p;
            return;
        end
        ucb = uzly{p}.vyhry / uzly{p}.navstevy + ...
              C * sqrt(log(N) / uzly{p}.navstevy);
        if ucb > nejlepsi
            nejlepsi = ucb;
            vybrany  = p;
        end
    end
end

% -------------------------------------------------------------------------

function [novy_idx, uzly] = expanze(uzly, parent_idx)
% EXPANZE Prida jednoho noveho potomka (jeden neprozkoumany tah)

    nezkousene = uzly{parent_idx}.nezkousene_tahy;

    % Nahodny vyber z neprozkoumanych tahu
    i   = randi(size(nezkousene, 1));
    tah = nezkousene(i, :);

    % Odeber tah ze seznamu
    uzly{parent_idx}.nezkousene_tahy = nezkousene([1:i-1, i+1:end], :);

    % Nova deska po tahu
    nova_deska = uzly{parent_idx}.deska;
    nova_deska(tah(1), tah(2)) = uzly{parent_idx}.hrac_na_tahu;

    hrac_ktery_hral = uzly{parent_idx}.hrac_na_tahu;
    dalsi_hrac      = 3 - hrac_ktery_hral;

    novy_idx = length(uzly) + 1;
    uzly{novy_idx} = vytvor_uzel(nova_deska, parent_idx, tah, ...
                                 hrac_ktery_hral, dalsi_hrac);
    uzly{parent_idx}.potomci = [uzly{parent_idx}.potomci, novy_idx];
end

% -------------------------------------------------------------------------

function vysledek = simulace(deska, hrac_na_tahu)
% SIMULACE Nahodna hra (playout) od daneho stavu do konce
%
% Vystup: vysledek -- 1 nebo 2 (cislo hrace, ktery vyhral), 0 = remiza

    temp  = deska;
    hrac  = hrac_na_tahu;

    while true
        if je_vitez(temp, 1), vysledek = 1; return; end
        if je_vitez(temp, 2), vysledek = 2; return; end
        pos = volne_pozice(temp);
        if isempty(pos),      vysledek = 0; return; end

        % Nahodny legalni tah
        i = randi(size(pos, 1));
        temp(pos(i,1), pos(i,2)) = hrac;
        hrac = 3 - hrac;
    end
end

% -------------------------------------------------------------------------

function uzly = zpetna_propagace(uzly, node_idx, vysledek)
% ZPETNA_PROPAGACE Aktualizuje navstevy a vyhry od listu ke koreni
%
% Pravidlo:
%   uzel.vyhry += 1   pokud uzel.hrac_ktery_hral == vysledek (vyhral)
%   uzel.vyhry += 0.5 pri remize (vysledek == 0)

    idx = node_idx;
    while idx ~= 0
        uzly{idx}.navstevy = uzly{idx}.navstevy + 1;
        if uzly{idx}.hrac_ktery_hral == vysledek
            uzly{idx}.vyhry = uzly{idx}.vyhry + 1;
        elseif vysledek == 0
            uzly{idx}.vyhry = uzly{idx}.vyhry + 0.5;
        end
        idx = uzly{idx}.rodic;
    end
end

% =========================================================================
%  LOKALNI POMOCNE FUNKCE
% =========================================================================

function hrac = zjisti_hrac(deska)
% ZJISTI_HRAC Urcuje, ktery hrac je na tahu (X=1 vzdy zacina)
    if sum(deska(:) == 1) == sum(deska(:) == 2)
        hrac = 1;
    else
        hrac = 2;
    end
end

function term = je_terminal(deska)
    term = je_vitez(deska, 1) || je_vitez(deska, 2) || je_remiza(deska);
end

function vitez = je_vitez(deska, hrac)
    vitez = false;
    for r = 1:3
        if all(deska(r,:) == hrac), vitez = true; return; end
    end
    for s = 1:3
        if all(deska(:,s) == hrac), vitez = true; return; end
    end
    if all(diag(deska) == hrac),         vitez = true; return; end
    if all(diag(fliplr(deska)) == hrac), vitez = true; end
end

function remiza = je_remiza(deska)
    remiza = all(deska(:) ~= 0) && ~je_vitez(deska,1) && ~je_vitez(deska,2);
end

function pozice = volne_pozice(deska)
    pozice = [];
    for r = 1:3
        for s = 1:3
            if deska(r,s) == 0
                pozice = [pozice; r s]; %#ok<AGROW>
            end
        end
    end
end
