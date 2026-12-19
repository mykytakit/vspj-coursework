function [Q, odmeny_epizod, kroky_epizod] = qlearning(prostredi, pocet_epizod, ...
                                                      alpha, gamma, eps_start, eps_end)
% QLEARNING Hlavni trenink Q-Learning agenta v GridWorldu.
%
% Vstup:
%   prostredi    struktura z vytvor_prostredi
%   pocet_epizod celkovy pocet trenovacich epizod
%   alpha        learning rate (0-1)
%   gamma        diskontni faktor (0-1)
%   eps_start    pocatecni epsilon (typicky 1.0)
%   eps_end      koncovy epsilon (typicky 0.01)
%
% Vystup:
%   Q             [R x S x 4] naucena Q-tabulka
%   odmeny_epizod [1 x pocet_epizod] kumulativni odmena na epizodu
%   kroky_epizod  [1 x pocet_epizod] pocet kroku v epizode
%
% PROC: Hlavni trenovaci smycka. V kazde epizode:
%   1) Spocte se aktualni epsilon (exponencialni decay)
%   2) Agent zacina ve startu, hraje az do terminalu nebo max_kroky
%   3) V kazdem kroku: vybere akci, provede ji, aktualizuje Q-tabulku

    [R, S] = size(prostredi.mapa);

    % Inicializace Q-tabulky nulami.
    % PROC: zacinajme z neutralni pozice - Q-Learning konverguje pri
    % spravne implementaci nezavisle na inicializaci
    Q = zeros(R, S, 4);

    % Logy pro analyzu.
    odmeny_epizod = zeros(1, pocet_epizod);
    kroky_epizod = zeros(1, pocet_epizod);

    % Limit kroku v epizode - ochrana pred nekonecnou smyckou.
    % PROC: na zacatku ucenia s vysokym epsilon muze agent bloudit dlouho
    max_kroky = 500;

    % Tau pro exponencialni decay epsilonu.
    % PROC: tau = pocet_epizod/5 znamena, ze v polovine treninku
    % je epsilon na cca 14% pocatecni hodnoty - plynuly prechod
    tau = pocet_epizod / 5;

    for ep = 1:pocet_epizod
        % Spocti aktualni epsilon (exponencialni decay).
        epsilon = eps_end + (eps_start - eps_end) * exp(-ep / tau);

        % Reset stavu na start.
        stav = prostredi.start;
        kumulativni_odmena = 0;
        je_terminal = false;
        krok = 0;

        % Hlavni cyklus epizody.
        while ~je_terminal && krok < max_kroky
            krok = krok + 1;

            % 1) Vyber akci pomoci epsilon-greedy.
            akce = vyber_akci(Q, stav, epsilon);

            % 2) Proved akci - prechod prostredi.
            [novy_stav, odmena, je_terminal] = proved_akci(prostredi, stav, akce);

            % 3) Aktualizuj Q-tabulku Bellmanovou rovnici.
            Q = update_Q(Q, stav, akce, odmena, novy_stav, alpha, gamma, je_terminal);

            % 4) Posun se do noveho stavu.
            stav = novy_stav;
            kumulativni_odmena = kumulativni_odmena + odmena;
        end

        % Zaznamenej statistiky epizody.
        odmeny_epizod(ep) = kumulativni_odmena;
        kroky_epizod(ep) = krok;

        % Logging kazdych 100 epizod.
        % PROC: prubezna kontrola, ze trenink konverguje
        if mod(ep, 100) == 0
            posledni_okno = max(1, ep-99):ep;
            fprintf('Epizoda %4d/%d | eps=%.3f | prum odmena (100): %+.2f | prum kroku: %.1f\n', ...
                ep, pocet_epizod, epsilon, ...
                mean(odmeny_epizod(posledni_okno)), ...
                mean(kroky_epizod(posledni_okno)));
        end
    end
end
