function [Q, odmeny_epizod, kroky_epizod] = qlearning_stoch(prostredi, pocet_epizod, ...
                                                            alpha, gamma, eps_start, eps_end, p_selhani)
% QLEARNING_STOCH Q-Learning trenink ve stochastickem prostredi.
%
% Identicky s qlearning.m, ale pouziva stochasticke_prostredi misto proved_akci.
%
% PROC: V stochastickem prostredi musi agent zohlednit, ze jeho akce
% nemusi mit vzdy zamysleny efekt - ucenie se odehrava na zaklade
% skutecnych prechodu, nikoli zamerenych.

    [R, S] = size(prostredi.mapa);
    Q = zeros(R, S, 4);
    odmeny_epizod = zeros(1, pocet_epizod);
    kroky_epizod = zeros(1, pocet_epizod);
    max_kroky = 500;
    tau = pocet_epizod / 5;

    for ep = 1:pocet_epizod
        epsilon = eps_end + (eps_start - eps_end) * exp(-ep / tau);
        stav = prostredi.start;
        kumulativni_odmena = 0;
        je_terminal = false;
        krok = 0;

        while ~je_terminal && krok < max_kroky
            krok = krok + 1;
            akce = vyber_akci(Q, stav, epsilon);
            % Stochasticky prechod - akce muze selhat.
            [novy_stav, odmena, je_terminal] = stochasticke_prostredi( ...
                prostredi, stav, akce, p_selhani);
            Q = update_Q(Q, stav, akce, odmena, novy_stav, alpha, gamma, je_terminal);
            stav = novy_stav;
            kumulativni_odmena = kumulativni_odmena + odmena;
        end

        odmeny_epizod(ep) = kumulativni_odmena;
        kroky_epizod(ep) = krok;
    end
end
