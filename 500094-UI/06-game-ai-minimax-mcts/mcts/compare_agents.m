function compare_agents()
% COMPARE_AGENTS Automaticke porovnani agentu: Minimax vs MCTS vs Rule-based
%
% Spusteni: >> compare_agents
%
% Obsah:
%   CAST 1 -- Minimax vs MCTS (ruzne pocty simulaci), 50 her kazde nastaveni
%   CAST 2: vsechny tri agenty, 100 her kazda dvojice
%
% POZOR: Test s 5000 simulacemi muze trvat nekolik minut.

    clc;
    fprintf('=======================================================\n');
    fprintf('   Porovnani: Minimax vs MCTS vs Rule-based\n');
    fprintf('=======================================================\n\n');

    pocty_sim = [100, 500, 1000, 5000];
    n_her_1   = 50;

    % ---- CAST 1: Minimax (X=1) vs MCTS (O=2) ----
    fprintf('--- CAST 1: Minimax (X) vs MCTS (O), %d her ---\n\n', n_her_1);

    results = zeros(length(pocty_sim), 4);  % [vyhry_mcts, remiz, prohry_mcts, cas_s]

    for p = 1:length(pocty_sim)
        ps = pocty_sim(p);
        fprintf('  MCTS simulaci = %4d ... ', ps);
        [wm, rm, lm, cas] = serie_mm_vs_mcts(n_her_1, ps);
        results(p, :) = [wm, rm, lm, cas];
        fprintf('hotovo  (prumer cas AI tahu: %.3f s)\n', cas);
    end

    fprintf('\nVysledky -- Minimax (X) vs MCTS (O), %d her:\n', n_her_1);
    fprintf('%-15s | %-11s | %-8s | %-12s | %-12s\n', ...
            'MCTS simulaci', 'Vyhry MCTS', 'Remízy', 'Prohry MCTS', 'Cas/tah [s]');
    fprintf('%s\n', repmat('-', 1, 65));
    for p = 1:length(pocty_sim)
        fprintf('%-15d | %-11d | %-8d | %-12d | %-12.3f\n', ...
                pocty_sim(p), results(p,1), results(p,2), results(p,3), results(p,4));
    end
    fprintf('\n');

    % ---- CAST 2: Vsechny 3 agenty ----
    fprintf('--- Vsechny 3 agenty, 100 her kazda dvojice ---\n\n');

    n_her_2 = 100;
    ps_cast2 = 1000;

    fprintf('  Minimax (X) vs Rule-based (O), %d her...\n', n_her_2);
    [wx1, rd1, wo1] = serie_agenti(n_her_2, 'minimax', 'rule', 0, 0);
    fprintf('    -> Minimax: %d | Remiz: %d | Rule-based: %d\n\n', wx1, rd1, wo1);

    fprintf('  MCTS-%d (X) vs Rule-based (O), %d her...\n', ps_cast2, n_her_2);
    [wx2, rd2, wo2] = serie_agenti(n_her_2, 'mcts', 'rule', ps_cast2, 0);
    fprintf('    -> MCTS: %d | Remiz: %d | Rule-based: %d\n\n', wx2, rd2, wo2);

    fprintf('  Minimax (X) vs MCTS-%d (O), %d her...\n', ps_cast2, n_her_2);
    [wx3, rd3, wo3] = serie_agenti(n_her_2, 'minimax', 'mcts', 0, ps_cast2);
    fprintf('    -> Minimax: %d | Remiz: %d | MCTS: %d\n\n', wx3, rd3, wo3);

    fprintf('Tabulka vysledku (vsechny 3 agenty):\n');
    fprintf('%-26s | %-9s | %-8s | %-9s\n', 'Agent X vs Agent O', 'Vyhry X', 'Remízy', 'Vyhry O');
    fprintf('%s\n', repmat('-', 1, 60));
    fprintf('%-26s | %-9d | %-8d | %-9d\n', 'Minimax vs Rule-based',   wx1, rd1, wo1);
    fprintf('%-26s | %-9d | %-8d | %-9d\n', 'MCTS-1000 vs Rule-based', wx2, rd2, wo2);
    fprintf('%-26s | %-9d | %-8d | %-9d\n', 'Minimax vs MCTS-1000',    wx3, rd3, wo3);
    fprintf('\n');
end


% =========================================================================
%  SROVNAVACI FUNKCE
% =========================================================================

function [v_mcts, remiz, p_mcts, avg_cas] = serie_mm_vs_mcts(n, ps)
% SERIE_MM_VS_MCTS  Minimax (X=1) vs MCTS (O=2), n her
    v_mcts = 0; remiz = 0; p_mcts = 0;
    total_cas = 0; tahu = 0;

    for gg = 1:n
        deska = zeros(3,3);
        akt   = 1;
        while true
            if akt == 1
                [r, s] = minimax_tah(deska, 1);
            else
                t0    = tic;
                [r,s] = mcts_tah(deska, ps, 2);
                total_cas = total_cas + toc(t0);
                tahu  = tahu + 1;
            end
            deska(r,s) = akt;
            if je_vitez(deska,1),      p_mcts = p_mcts+1; break;
            elseif je_vitez(deska,2),  v_mcts = v_mcts+1; break;
            elseif je_remiza(deska),   remiz  = remiz+1;  break;
            end
            akt = 3 - akt;
        end
    end
    avg_cas = cas_na_tah(total_cas, tahu);
end

function [vx, rem, vo] = serie_agenti(n, ag_x, ag_o, ps_x, ps_o)
% SERIE_AGENTI  Libovolna dvojice agentu, n her
    vx = 0; rem = 0; vo = 0;
    for gg = 1:n
        deska = zeros(3,3);
        akt   = 1;
        while true
            if akt == 1
                [r,s] = zvol(ag_x, deska, 1, ps_x);
            else
                [r,s] = zvol(ag_o, deska, 2, ps_o);
            end
            deska(r,s) = akt;
            if je_vitez(deska,1),     vx  = vx+1;  break;
            elseif je_vitez(deska,2), vo  = vo+1;  break;
            elseif je_remiza(deska),  rem = rem+1; break;
            end
            akt = 3 - akt;
        end
    end
end

function [r,s] = zvol(typ, deska, hrac, ps)
    switch typ
        case 'minimax', [r,s] = minimax_tah(deska, hrac);
        case 'mcts',    [r,s] = mcts_tah(deska, ps, hrac);
        case 'rule',    [r,s] = rule_tah(deska, hrac);
    end
end

function c = cas_na_tah(total, n)
    if n > 0, c = total / n; else, c = 0; end
end


% =========================================================================
%  MINIMAX AGENT (lokalni kopie -- MATLAB neumi sdílet subfunkce)
% =========================================================================

function [radek, sloupec] = minimax_tah(deska, ai_hrac)
    oponent = 3 - ai_hrac;
    pozice  = volne_pozice(deska);
    nejlepsi = -Inf;
    radek    = pozice(1,1);
    sloupec  = pozice(1,2);
    for i = 1:size(pozice,1)
        r=pozice(i,1); s=pozice(i,2);
        deska(r,s) = ai_hrac;
        skore = minimax_ab(deska, 0, false, -Inf, Inf, ai_hrac, oponent);
        deska(r,s) = 0;
        if skore > nejlepsi
            nejlepsi = skore; radek = r; sloupec = s;
        end
    end
end

function skore = minimax_ab(deska, h, je_max, alfa, beta, ai, op)
    if je_vitez(deska, ai), skore = 10-h; return; end
    if je_vitez(deska, op), skore = -10+h; return; end
    if je_remiza(deska),    skore = 0; return; end
    pozice = volne_pozice(deska);
    if je_max
        skore = -Inf;
        for i=1:size(pozice,1)
            r=pozice(i,1); s=pozice(i,2);
            deska(r,s)=ai;
            v=minimax_ab(deska,h+1,false,alfa,beta,ai,op);
            deska(r,s)=0;
            skore=max(skore,v); alfa=max(alfa,skore);
            if alfa>=beta, break; end
        end
    else
        skore = Inf;
        for i=1:size(pozice,1)
            r=pozice(i,1); s=pozice(i,2);
            deska(r,s)=op;
            v=minimax_ab(deska,h+1,true,alfa,beta,ai,op);
            deska(r,s)=0;
            skore=min(skore,v); beta=min(beta,skore);
            if alfa>=beta, break; end
        end
    end
end


% =========================================================================
%  MCTS AGENT (lokalni volaci obal -- volame mcts_agent.m)
% =========================================================================

function [r, s] = mcts_tah(deska, ps, ai_hrac)
% Volani externiho mcts_agent.m
    [r, s] = mcts_agent(deska, ps, ai_hrac);
end


% =========================================================================
%  RULE-BASED AGENT
%
%  Priority (v tomto poradi):
%    1. Zahraj vitezny tah (kdyz mohu hned vyhrat)
%    2. Zablokuj vitezny tah soupere
%    3. Zahraj na stred (2,2)
%    4. Zahraj do rohoveho pole
%    5. Zahraj na libovolne volne pole
% =========================================================================

function [radek, sloupec] = rule_tah(deska, ai_hrac)
    oponent = 3 - ai_hrac;

    % 1. Vitezny tah pro AI
    [r, s, ok] = vitezny_tah(deska, ai_hrac);
    if ok, radek=r; sloupec=s; return; end

    % 2. Blokuj vitezny tah soupere
    [r, s, ok] = vitezny_tah(deska, oponent);
    if ok, radek=r; sloupec=s; return; end

    % 3. Stred
    if deska(2,2) == 0
        radek=2; sloupec=2; return;
    end

    % 4. Rohy
    rohy = [1 1; 1 3; 3 1; 3 3];
    for i = 1:4
        if deska(rohy(i,1), rohy(i,2)) == 0
            radek=rohy(i,1); sloupec=rohy(i,2); return;
        end
    end

    % 5. Libovolne volne pole
    pos = volne_pozice(deska);
    radek=pos(1,1); sloupec=pos(1,2);
end

function [r, s, ok] = vitezny_tah(deska, hrac)
    ok=false; r=0; s=0;
    pos = volne_pozice(deska);
    for i=1:size(pos,1)
        rr=pos(i,1); ss=pos(i,2);
        deska(rr,ss)=hrac;
        if je_vitez(deska,hrac)
            r=rr; s=ss; ok=true; return;
        end
        deska(rr,ss)=0;
    end
end


% =========================================================================
%  HERNI LOGIKA (lokalni kopie)
% =========================================================================

function vitez = je_vitez(deska, hrac)
    vitez = false;
    for r=1:3, if all(deska(r,:)==hrac), vitez=true; return; end; end
    for s=1:3, if all(deska(:,s)==hrac), vitez=true; return; end; end
    if all(diag(deska)==hrac),         vitez=true; return; end
    if all(diag(fliplr(deska))==hrac), vitez=true; end
end

function remiza = je_remiza(deska)
    remiza = all(deska(:)~=0) && ~je_vitez(deska,1) && ~je_vitez(deska,2);
end

function pozice = volne_pozice(deska)
    pozice = [];
    for r=1:3
        for s=1:3
            if deska(r,s)==0, pozice=[pozice;r s]; end %#ok<AGROW>
        end
    end
end
