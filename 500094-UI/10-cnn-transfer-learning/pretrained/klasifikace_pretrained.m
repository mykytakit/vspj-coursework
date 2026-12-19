% klasifikace_pretrained.m
% Klasifikace 10 obrazku predtrenovanou siti
% Sit: SqueezeNet (jedina default. dostupna v Deep Learning Toolboxu)
%
% Skript:
%   1) nacte predtrenovanou sit (SqueezeNet)
%   2) pro kazdy obrazek (./obrazky_test/) zmeni velikost na vstupni rozmer site
%   3) zmeri cas klasifikace
%   4) ziska top-1 a top-5 predikce s pravdepodobnostmi
%   5) zobrazi vse v subplotu 2 x 5 a ulozi do klasifikace_vysledky.png
%   6) detailne vypise vsechny vysledky do konzole
%
% Soubor 'klasifikace_konzole.txt' v zaverecne casti ulozi cely vystup
% z konzole pro pozdejsi analyzu (pres 'diary').

clear; clc; close all;

% --- Zachyt vystupu konzole pro pozdejsi reporting ---
diary_file = 'klasifikace_konzole.txt';
if exist(diary_file, 'file'), delete(diary_file); end
diary(diary_file);
diary on;

% --- Nacteni predtrenovane site ---
% Vyberte jednu moznost (odkomentujte). SqueezeNet je vychozi.
net = squeezenet;
% net = googlenet;  % Vyzaduje stazeni pres Add-Ons
% net = resnet50;   % Vyzaduje stazeni pres Add-Ons
% net = alexnet;    % Vyzaduje stazeni pres Add-Ons

% --- Informace o siti ---
fprintf('=== Pouzita sit: %s ===\n', class(net));
fprintf('Pocet vrstev: %d\n', numel(net.Layers));
fprintf('Velikost vstupu: %d x %d x %d\n', net.Layers(1).InputSize);
fprintf('Pocet trid (ImageNet): %d\n', numel(net.Layers(end).Classes));

% --- Cesta ke slozce s obrazky ---
img_folder = 'obrazky_test/';
img_files = [dir(fullfile(img_folder, '*.jpg')); ...
             dir(fullfile(img_folder, '*.jpeg')); ...
             dir(fullfile(img_folder, '*.png'))];

% Razeni abecedne podle nazvu (obr01, obr02, ...)
[~, sort_idx] = sort({img_files.name});
img_files = img_files(sort_idx);

assert(numel(img_files) >= 10, ...
    'Slozka %s musi obsahovat alespon 10 obrazku (.jpg/.jpeg/.png).', img_folder);

inputSize = net.Layers(1).InputSize(1:2);

% --- Priprava figury pro vizualizaci ---
figure('Position', [100, 100, 1400, 600]);

% --- Promenne pro zaznam vysledku (pro analyzu) ---
N = numel(img_files);
casy = zeros(N, 1);
top1_labels = strings(N, 1);
top1_scores = zeros(N, 1);
top5_storage = strings(N, 5);
top5_scores_storage = zeros(N, 5);

for i = 1:N
    img_path = fullfile(img_folder, img_files(i).name);
    img = imread(img_path);

    % Pripadne odstraneni alfa kanalu (PNG s pruhlednosti) / cernobilych
    if size(img, 3) == 1
        img = repmat(img, 1, 1, 3);
    elseif size(img, 3) == 4
        img = img(:, :, 1:3);
    end

    % Zmena velikosti na vstupni rozmer site
    img_resized = imresize(img, inputSize);

    % Merime cas samotne klasifikace (bez I/O)
    tic;
    [label, scores] = classify(net, img_resized);
    casy(i) = toc;

    % Top-5 predikci
    [top5_s, top5_idx] = maxk(scores, 5);
    top5_l = net.Layers(end).Classes(top5_idx);

    % Ulozeni pro pozdejsi pouziti
    top1_labels(i)        = string(label);
    top1_scores(i)        = max(scores);
    top5_storage(i, :)    = string(top5_l(:)');
    top5_scores_storage(i, :) = top5_s(:)';

    % Vizualizace (2 radky x 5 sloupcu)
    subplot(2, 5, i);
    imshow(img_resized);
    title(sprintf('%s\n%.1f%% (%.3fs)', char(label), max(scores)*100, casy(i)), ...
        'Interpreter', 'none', 'FontSize', 9);

    % Vypis do konzole
    fprintf('\n--- Obrazek %d: %s ---\n', i, img_files(i).name);
    fprintf('Top 1: %s (%.2f %%)\n', char(label), max(scores)*100);
    fprintf('Top 5:\n');
    for j = 1:5
        fprintf('  %d. %-35s %.2f %%\n', j, char(top5_l(j)), top5_s(j)*100);
    end
    fprintf('Cas klasifikace: %.4f s\n', casy(i));
end

% --- Shrnuti ---
fprintf('\n=== Shrnuti ===\n');
fprintf('Pocet obrazku: %d\n', N);
fprintf('Prumerny cas klasifikace: %.4f s/obr.\n', mean(casy));
fprintf('Median cas klasifikace:   %.4f s/obr.\n', median(casy));
fprintf('Min/Max cas:              %.4f s / %.4f s\n', min(casy), max(casy));

% --- Ulozeni vizualizace ---
sgtitle(sprintf('Klasifikace predtrenovanou siti (%s)', class(net)));
saveas(gcf, 'klasifikace_vysledky.png');
fprintf('Vizualizace ulozena do klasifikace_vysledky.png\n');

% --- Ulozeni vysledku do .mat (pripadne k dalsi analyze) ---
results = struct( ...
    'soubory',     {{img_files.name}}, ...
    'top1_label',  top1_labels, ...
    'top1_score',  top1_scores, ...
    'top5_labels', top5_storage, ...
    'top5_scores', top5_scores_storage, ...
    'casy',        casy, ...
    'sit',         class(net));
save('klasifikace_vysledky.mat', 'results');
fprintf('Vysledky ulozeny do klasifikace_vysledky.mat\n');

diary off;
fprintf('Konzolovy vystup ulozen do %s\n', diary_file);
