function y = xor_sit_prah(x1, x2)
% XOR_SIT_PRAH - Neuronova sit s prahovou funkci pro vypocet XOR
%
% Architektura:
%   Vstupni vrstva: x1, x2
%   Skryta vrstva:  1 neuron (pocita AND), vahy [0.3, 0.3], prah 0.5
%   Vystupni vrstva: 1 neuron, vahy [0.3, 0.3, -0.6], prah 0.2
%
% Vstup:
%   x1, x2 -- vstupni hodnoty (0 nebo 1)
%
% Vystup:
%   y       -- vysledek XOR (0 nebo 1)

% Skryty neuron: pocita AND(x1, x2)
h = perceptron_prah([x1, x2], [0.3, 0.3], 0.5);

% Vystupni neuron: pocita OR(x1,x2) AND NOT(AND(x1,x2)) = XOR
y = perceptron_prah([x1, x2, h], [0.3, 0.3, -0.6], 0.2);
end
