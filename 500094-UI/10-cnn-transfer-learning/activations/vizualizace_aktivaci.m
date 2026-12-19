% vizualizace_aktivaci.m
% Vizualizace aktivaci konvolucnich vrstev
%
% Skript:
%   1) nacte natrenovanou sit a jeden testovaci obrazek
%   2) najde vsechny konvolucni vrstvy
%   3) pro prvni 3 z nich zobrazi prvnich 16 feature map (4x4 mrizka)
%   4) ulozi PNG: aktivace_<vrstva>.png
%   5) navic ulozi 'aktivace_vstup.png' s puvodnim obrazkem pro porovnani

clear; clc; close all;

% --- Nacteni site a dat ---
tl_dir = fullfile('..', 'transfer-learning');
load(fullfile(tl_dir, 'netTransfer.mat'),     'netTransfer');
load(fullfile(tl_dir, 'dataset_prepared.mat'), 'imdsTest');

inputSize = netTransfer.Layers(1).InputSize(1:2);

% --- Vyber jeden obrazek (prvni testovaci) ---
img = readimage(imdsTest, 1);
if size(img, 3) == 1
    img = repmat(img, 1, 1, 3);
end
img_resized = imresize(img, inputSize);

% Ulozeni vstupniho obrazku
figure('Position', [100, 100, 400, 400]);
imshow(img_resized);
title(sprintf('Vstupni obrazek (skutecna trida: %s)', ...
    char(imdsTest.Labels(1))), 'Interpreter', 'none');
saveas(gcf, 'aktivace_vstup.png');

% --- Najit vsechny konvolucni vrstvy ---
layer_names = {};
for i = 1:numel(netTransfer.Layers)
    if contains(class(netTransfer.Layers(i)), 'Convolution')
        layer_names{end+1} = netTransfer.Layers(i).Name; %#ok<AGROW>
    end
end
fprintf('Nalezeno %d konvolucnich vrstev.\n', numel(layer_names));
fprintf('Prvnich 5 vrstev:\n');
for i = 1:min(5, numel(layer_names))
    fprintf('  %d. %s\n', i, layer_names{i});
end

% --- Vyber konkretni reprezentativni vrstvy: 1., prostredni, posledni ---
% (pro plny rozsah hierarchie priznaku)
vybrane_idx = unique([1, ...
                      ceil(numel(layer_names) / 2), ...
                      max(1, numel(layer_names) - 1)]);
fprintf('\nVizualizuji aktivace pro vrstvy:\n');
for k = vybrane_idx
    fprintf('  - %s\n', layer_names{k});
end

% --- Vizualizace aktivaci ---
for k = vybrane_idx
    layer_name = layer_names{k};

    % Ziskat aktivace vrstvy
    act = activations(netTransfer, img_resized, layer_name);

    % Rozmer: vyska x sirka x pocet_filtru x batch (1)
    [v, s, num_features] = size(act);

    % Zobrazit prvnich 16 feature map
    figure('Name', sprintf('Aktivace: %s', layer_name), ...
           'Position', [100, 100, 800, 700]);
    pocet = min(16, num_features);
    for j = 1:pocet
        subplot(4, 4, j);
        imshow(mat2gray(act(:, :, j)));   % normalizace na 0-1
        title(sprintf('Feature %d', j));
    end
    sgtitle(sprintf('Aktivace vrstvy: %s   (rozmer %dx%dx%d)', ...
        layer_name, v, s, num_features), 'Interpreter', 'none');

    % Ulozit jako PNG (lomitka v jmenech vrstev nahradime '_')
    safe_name = regexprep(layer_name, '[/\\]', '_');
    out_file = sprintf('aktivace_%s.png', safe_name);
    saveas(gcf, out_file);
    fprintf('Ulozeno: %s\n', out_file);
end

fprintf('\nVsechny vizualizace ulozeny.\n');
fprintf('Interpretace - viz README.txt v teto slozce.\n');
