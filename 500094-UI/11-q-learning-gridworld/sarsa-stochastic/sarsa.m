function [Q, odmeny_epizod, kroky_epizod] = sarsa(prostredi, pocet_epizod, ...
                                                  alpha, gamma, eps_start, eps_end)
% SARSA On-policy alternativa k Q-Learningu.
%
% Vstup:
%   prostredi    struktura z vytvor_prostredi
%   pocet_epizod celkovy pocet trenovacich epizod
%   alpha, gamma, eps_start, eps_end  hyperparametry
%
% Vystup:
%   Q [R x S x 4] naucena Q-tabulka
%   odmeny_epizod, kroky_epizod  logy
%
% Rozdil vs. Q-Learning:
%   Q-Learning: Q(s,a) <- Q(s,a) + alpha*(r + gamma*max_a' Q(s',a') - Q(s,a))
%               (off-policy: budouci akce = argmax, nezavisle na chovani)
%   SARSA:      Q(s,a) <- Q(s,a) + alpha*(r + gamma*Q(s',a') - Q(s,a))
%               kde a' je SKUTECNA dalsi akce (epsilon-greedy z s')
%               (on-policy: ucenie odpovida skutecnemu chovani agenta)
%
% PROC: SARSA je opatrnejsi - bere v uvahu, ze agent obcas explorouje.
% V blizkosti pasti se SARSA nauci drzet dal, protoze pri exploration
% by mohl spadnout. Q-Learning predpoklada vzdy optimalni hru, takze ide
% blize k pastem (tam je kratsi cesta, ale pri exploration nebezpecne).

    [R, S] = size(prostredi.mapa);
    Q = zeros(R, S, 4);
    odmeny_epizod = zeros(1, pocet_epizod);
    kroky_epizod = zeros(1, pocet_epizod);
    max_kroky = 500;
    tau = pocet_epizod / 5;

    for ep = 1:pocet_epizod
        epsilon = eps_end + (eps_start - eps_end) * exp(-ep / tau);
        stav = prostredi.start;
        % SARSA: vyber akci pro pocatecni stav PRED smyckou.
        % PROC: potrebujeme znat (s,a) na zacatku, abychom mohli updatovat
        akce = vyber_akci(Q, stav, epsilon);
        kumulativni_odmena = 0;
        je_terminal = false;
        krok = 0;

        while ~je_terminal && krok < max_kroky
            krok = krok + 1;

            % Proved akci 'akce' ze stavu 'stav'.
            [novy_stav, odmena, je_terminal] = proved_akci(prostredi, stav, akce);

            % Vyber dalsi akci 'a_dalsi' z noveho stavu (epsilon-greedy).
            % PROC: tato skutecna akce vstupuje do updatu - to je rozdil oproti Q-L
            if je_terminal
                a_dalsi = 1; % nezalezi, nebude pouzita
                Q_dalsi = 0; % zadna budoucnost
            else
                a_dalsi = vyber_akci(Q, novy_stav, epsilon);
                Q_dalsi = Q(novy_stav(1), novy_stav(2), a_dalsi);
            end

            % SARSA update.
            % PROC: Q(s,a) += alpha * (r + gamma*Q(s',a') - Q(s,a))
            Q_stare = Q(stav(1), stav(2), akce);
            td_error = odmena + gamma * Q_dalsi - Q_stare;
            Q(stav(1), stav(2), akce) = Q_stare + alpha * td_error;

            % Posun: stav <- novy_stav, akce <- a_dalsi.
            % PROC: SARSA pouzije stejnou 'a_dalsi' jako akci v dalsim kroku
            stav = novy_stav;
            akce = a_dalsi;
            kumulativni_odmena = kumulativni_odmena + odmena;
        end

        odmeny_epizod(ep) = kumulativni_odmena;
        kroky_epizod(ep) = krok;
    end
end
