function factors = prime_factors(N)
% PRIME_FACTORS Rozklad cisla na prvocinitele.
%
%   factors = PRIME_FACTORS(N) vrati radkovy vektor s prvociniteli
%   zadaneho kladneho celeho cisla N.
%
%   Vstup:
%       N - kladne cele cislo
%
%   Vystup:
%       factors - radkovy vektor obsahujici prvocinitele cisla N
%
%   Priklady:
%       prime_factors(12)   % -> [2 2 3]
%       prime_factors(100)  % -> [2 2 5 5]
%       prime_factors(17)   % -> [17]
%       prime_factors(1)    % -> []

    % Zahajeni mereni casu
    tStart = tic;

    % Overeni, ze vstup je skalarni cele cislo
    if ~isscalar(N) || ~isnumeric(N) || N ~= floor(N)
        error('Vstup N musi byt skalarni cele cislo.');
    end

    % Osetreni neplatnych hodnot N <= 0
    if N <= 0
        error('Vstup N musi byt kladne cele cislo vetsi nez 0.');
    end

    % Osetreni specialniho pripadu N = 1 (zadne prvocinitele)
    if N == 1
        factors = [];
        elapsedTime = toc(tStart);
        fprintf('Doba vypoctu: %.6f s\n', elapsedTime);
        return;
    end

    % Inicializace vektoru prvocinitelu
    factors = [];

    % Zacneme delit od nejmensiho prvocisla 2
    d = 2;

    % Hlavni smycka: delime, dokud d^2 <= N
    while d * d <= N

        % Opakovane deleni cislem d, dokud se N deli beze zbytku
        while mod(N, d) == 0
            factors(end + 1) = d; %#ok<AGROW>
            N = N / d;
        end

        % Po 2 testujeme pouze licha cisla (optimalizace)
        if d == 2
            d = 3;
        else
            d = d + 2;
        end
    end

    % Pokud po deleni zustane N > 1, je to posledni prvocinitel
    if N > 1
        factors(end + 1) = N;
    end

    % Ukonceni mereni casu a vypis doby vypoctu
    elapsedTime = toc(tStart);
    fprintf('Doba vypoctu: %.6f s\n', elapsedTime);
end