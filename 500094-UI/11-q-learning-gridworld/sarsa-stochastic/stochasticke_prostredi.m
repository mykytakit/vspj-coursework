function [novy_stav, odmena, je_terminal] = stochasticke_prostredi(prostredi, stav, akce, p_selhani)
% STOCHASTICKE_PROSTREDI Prechodova funkce s pravdepodobnosti selhani akce.
%
% Vstup:
%   prostredi struktura prostredi
%   stav      [r, s] aktualni pozice
%   akce      1-4 zamyslena akce
%   p_selhani pravdepodobnost ze akce selze (default 0.2)
%
% Vystup:
%   novy_stav, odmena, je_terminal stejne jako proved_akci
%
% PROC: V realnych prostredich (robot, vozidlo) se akce nemusi vzdy podarit.
% Pri selhani agent skonci v kolmem smeru (50/50 nalevo/napravo od zameru).
% Toto modeluje neurcitost pohybu (slip, vitr, nepresny ovladac).

    if nargin < 4
        p_selhani = 0.2; % zadani: 20%
    end

    % Rozhodni, zda akce selze.
    if rand() < p_selhani
        % Selhani - vyber kolmy smer (50/50 levo/pravo).
        % PROC: kolmy smer simuluje "klouznuti" agenta
        % Akce: 1=nahoru, 2=dolu, 3=doleva, 4=doprava
        % Kolme k 1,2 (svisle) jsou 3,4 (vodorovne)
        % Kolme k 3,4 (vodorovne) jsou 1,2 (svisle)
        if akce == 1 || akce == 2
            % Vertikalni zamer -> kolmy = horizontalni
            if rand() < 0.5
                skutecna_akce = 3; % doleva
            else
                skutecna_akce = 4; % doprava
            end
        else
            % Horizontalni zamer -> kolmy = vertikalni
            if rand() < 0.5
                skutecna_akce = 1; % nahoru
            else
                skutecna_akce = 2; % dolu
            end
        end
    else
        skutecna_akce = akce;
    end

    % Aplikuj skutecnou akci pres standardni proved_akci.
    % PROC: po vyreseni stochasticity je dynamika identicka s deterministickym
    [novy_stav, odmena, je_terminal] = proved_akci(prostredi, stav, skutecna_akce);
end
