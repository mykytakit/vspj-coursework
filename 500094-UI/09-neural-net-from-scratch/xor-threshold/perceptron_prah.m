function y = perceptron_prah(vstupy, vahy, prah)
% PERCEPTRON_PRAH - Perceptron s prahovou (step) aktivacni funkci
%
% Vstup:
%   vstupy  -- vektor vstupnich hodnot (1 x N)
%   vahy    -- vektor vah (1 x N), stejne dimenze jako vstupy
%   prah    -- prahova hodnota (skalar)
%
% Vystup:
%   y       -- 0 nebo 1 (po aplikaci prahove funkce)

s = sum(vstupy .* vahy) - prah;  % vazeny soucet minus prah
y = double(s >= 0);              % prahova funkce: 1 pokud s >= 0, jinak 0
end
