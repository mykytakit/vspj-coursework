function y = sigmoid(s)
% SIGMOID - Sigmoidni (logisticka) aktivacni funkce
%
% Vstup:  s -- skalar nebo matice
% Vystup: y -- sigma(s) = 1 ./ (1 + exp(-s))
%
% Vlastnosti:
%   - Vystup vzdy mezi 0 a 1
%   - sigmoid(0) = 0.5
%   - Derivace: sigmoid(s) * (1 - sigmoid(s))

y = 1 ./ (1 + exp(-s));
end
