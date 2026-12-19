function Q = update_Q(Q, stav, akce, odmena, novy_stav, alpha, gamma, je_terminal)
% UPDATE_Q Aktualizace Q-tabulky podle Bellmanovy rovnice (Q-Learning).
%
% Vstup:
%   Q          [R x S x 4] aktualni Q-tabulka
%   stav       [r, s] vychozi stav pred akci
%   akce       1-4 provedena akce
%   odmena     okamzita odmena za prechod
%   novy_stav  [r, s] novy stav po akci
%   alpha      learning rate (0-1)
%   gamma      diskontni faktor (0-1)
%   je_terminal true pokud novy_stav je terminalni
%
% Vystup:
%   Q aktualizovana Q-tabulka
%
% Bellmanova rovnice pro Q-Learning:
%   Q(s,a) <- Q(s,a) + alpha * ( r + gamma * max_a' Q(s',a') - Q(s,a) )
%
% PROC: Vzorec ma 3 cleny:
%   - r        = okamzita odmena za prechod
%   - gamma * max_a' Q(s',a') = diskontovana budouci hodnota (off-policy)
%   - Q(s,a)   = soucasny odhad - rozdil je TD error

    r = stav(1);
    s = stav(2);
    nr = novy_stav(1);
    ns = novy_stav(2);

    % Stara Q-hodnota.
    Q_stare = Q(r, s, akce);

    % Nejlepsi budouci Q-hodnota - osetreni terminalu.
    % PROC: V terminalnim stavu epizoda konci, neni zadna budoucnost.
    % Pokud bychom pouzili max(Q(novy_stav)), agent by se ucil chybne.
    if je_terminal
        Q_max_novy = 0;
    else
        Q_max_novy = max(Q(nr, ns, :));
    end

    % TD error a aktualizace.
    % PROC: TD error reprezentuje rozdil mezi ocekavanim a realitou.
    % alpha urcuje, jak silne tento rozdil zacleneme do nove hodnoty.
    td_error = odmena + gamma * Q_max_novy - Q_stare;
    Q(r, s, akce) = Q_stare + alpha * td_error;
end
