function akce = vyber_akci(Q, stav, epsilon)
% VYBER_AKCI Epsilon-greedy strategie vyberu akce.
%
% Vstup:
%   Q       [R x S x 4] Q-tabulka
%   stav    [r, s] aktualni pozice
%   epsilon pravdepodobnost nahodne akce (exploration), 0-1
%
% Vystup:
%   akce 1-4 (nahoru, dolu, doleva, doprava)
%
% PROC: Epsilon-greedy resi dilema exploration vs. exploitation.
% S pravdepodobnosti epsilon zvolime nahodnou akci (objevujeme nove cesty),
% jinak vybereme aktualne nejlepsi akci podle Q-tabulky (vyuzivame naucene).

    if rand() < epsilon
        % Exploration - nahodna akce.
        % PROC: nahodne zkoumani je nutne pro nalezeni lepsich cest
        akce = randi(4);
    else
        % Exploitation - argmax pres 4 akce v aktualnim stavu.
        % PROC: vybirame akci s nejvyssi ocekavanou kumulativni odmenou
        q_hodnoty = squeeze(Q(stav(1), stav(2), :));
        [~, akce] = max(q_hodnoty);
        % Pokud je vice akci se stejnou max hodnotou (typicke na zacatku
        % kdy je vse 0), max vybere prvni - prijatelne pro Q-Learning.
    end
end
