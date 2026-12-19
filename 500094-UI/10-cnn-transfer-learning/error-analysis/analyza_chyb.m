% analyza_chyb.m
% Detailni analyza chyb
%
% POZNAMKA:
%   Funkcionalita tohoto skriptu je JIZ obsazena v vyhodnoceni.m
%   (volana ze transfer-learning/), ktery vytvari soubor
%   'top5_chyby.txt' v teto slozce. Tento skript je samostatna
%   alternativa pro pripady, kdy chcete top-5 analyzu spustit znovu
%   bez behu cele evaluace.
%
% Skript:
%   1) nacte natrenovanou sit a testovaci data
%   2) nalezne chybne klasifikovane obrazky
%   3) pro kazdy vypise top-5 predikci se skore
%   4) ulozi vysledek do top5_chyby.txt

clear; clc;

% --- Nacteni site a dat (z transfer learningu) ---
tl_dir = fullfile('..', 'transfer-learning');
load(fullfile(tl_dir, 'netTransfer.mat'),    'netTransfer');
load(fullfile(tl_dir, 'dataset_prepared.mat'), 'imdsTest');

inputSize = netTransfer.Layers(1).InputSize(1:2);
augimdsTest = augmentedImageDatastore(inputSize, imdsTest, ...
    'ColorPreprocessing', 'gray2rgb');

% --- Predikce ---
[YPred, YScores] = classify(netTransfer, augimdsTest);
YTest = imdsTest.Labels;

tridy = categories(YTest);
spatne_idx = find(YPred ~= YTest);

fprintf('Pocet chybne klasifikovanych obrazku: %d / %d\n', ...
    numel(spatne_idx), numel(YTest));

% --- Zapis do souboru ---
fid = fopen('top5_chyby.txt', 'w');
fprintf(fid, '=== TOP-5 PREDIKCE PRO VSECHNY CHYBNE KLASIFIKACE ===\n');
fprintf(fid, 'Pocet trid: %d\n', numel(tridy));
fprintf(fid, 'Presnost na test setu: %.2f %%\n\n', mean(YPred == YTest)*100);

for i = 1:numel(spatne_idx)
    idx = spatne_idx(i);
    scores = YScores(idx, :);
    [top5_scores, top5_idx] = maxk(scores, min(5, numel(scores)));
    top5_labels = tridy(top5_idx);

    fprintf(fid, '--- Chyba #%d ---\n', i);
    fprintf(fid, 'Soubor:         %s\n', imdsTest.Files{idx});
    fprintf(fid, 'Skutecna trida: %s\n', char(YTest(idx)));
    fprintf(fid, 'Predikce:       %s\n', char(YPred(idx)));
    fprintf(fid, 'Top 5 predikci:\n');
    for j = 1:numel(top5_labels)
        marker = '';
        if strcmp(top5_labels{j}, char(YTest(idx)))
            marker = '   <-- SKUTECNA TRIDA';
        end
        fprintf(fid, '  %d. %-20s %6.2f %%%s\n', j, top5_labels{j}, ...
            top5_scores(j)*100, marker);
    end
    fprintf(fid, '\n');
end

fclose(fid);
fprintf('Top-5 analyza ulozena do top5_chyby.txt\n');
