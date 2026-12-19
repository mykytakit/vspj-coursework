% vyhodnoceni.m
% Vyhodnoceni natrenovane site
%
% Skript:
%   1) nacte natrenovanou sit a testovaci data
%   2) provede klasifikaci testovaciho setu
%   3) spocita celkovou presnost a presnost po tridach
%   4) ulozi confusion matrix do confusion_matrix.png
%   5) zobrazi a ulozi chybne klasifikovane obrazky do chybne_klasifikace.png
%   6) vypise top-5 predikci pro chybne klasifikovane obrazky
%      a ulozi je do '../error-analysis/top5_chyby.txt'

clear; clc; close all;

% --- Diary pro zaznam vystupu konzole ---
diary_file = 'vyhodnoceni_konzole.txt';
if exist(diary_file, 'file'), delete(diary_file); end
diary(diary_file);
diary on;

% --- Nacteni site a dat ---
load('netTransfer.mat', 'netTransfer');
load('dataset_prepared.mat', 'imdsTrain', 'imdsTest');

inputSize = netTransfer.Layers(1).InputSize(1:2);
augimdsTest = augmentedImageDatastore(inputSize, imdsTest, ...
    'ColorPreprocessing', 'gray2rgb');

% --- Predikce ---
fprintf('=== Vyhodnoceni na testovacim setu ===\n');
tic;
[YPred, YScores] = classify(netTransfer, augimdsTest);
cas_predikce = toc;

YTest = imdsTest.Labels;

% --- Celkova presnost ---
accuracy = mean(YPred == YTest);
fprintf('Presnost: %.2f %% (%d / %d)\n', ...
    accuracy*100, sum(YPred == YTest), numel(YTest));
fprintf('Prumerny cas klasifikace: %.4f s/obrazek\n', cas_predikce / numel(YTest));

% --- Confusion matrix ---
figure('Position', [100, 100, 700, 600]);
cm = confusionchart(YTest, YPred);
cm.Title           = 'Matice zamen - Testovaci set';
cm.RowSummary      = 'row-normalized';
cm.ColumnSummary   = 'column-normalized';
saveas(gcf, 'confusion_matrix.png');
fprintf('Confusion matrix ulozena do confusion_matrix.png\n');

% --- Per-class accuracy ---
tridy = categories(YTest);
fprintf('\n--- Presnost pro jednotlive tridy ---\n');
per_class = zeros(numel(tridy), 1);
for i = 1:numel(tridy)
    idx = YTest == tridy{i};
    per_class(i) = mean(YPred(idx) == YTest(idx));
    fprintf('  %-20s %6.2f %%  (%d/%d)\n', tridy{i}, per_class(i)*100, ...
        sum(YPred(idx) == YTest(idx)), sum(idx));
end

% --- Vizualizace chybnych klasifikaci ---
spatne_idx = find(YPred ~= YTest);
fprintf('\nPocet spatne klasifikovanych obrazku: %d / %d\n', ...
    numel(spatne_idx), numel(YTest));

if ~isempty(spatne_idx)
    figure('Position', [100, 100, 1000, 700]);
    pocet_zobraz = min(9, numel(spatne_idx));
    for i = 1:pocet_zobraz
        idx = spatne_idx(i);
        img = readimage(imdsTest, idx);
        subplot(3, 3, i);
        imshow(img);
        title(sprintf('Skutecna: %s\nPredikce: %s', ...
            char(YTest(idx)), char(YPred(idx))), 'Interpreter', 'none');
    end
    sgtitle('Chybne klasifikovane obrazky (prvnich 9)');
    saveas(gcf, 'chybne_klasifikace.png');
    fprintf('Chyby ulozeny do chybne_klasifikace.png\n');
end

% =========================================================================
% UKOL 3 - CAST A: Detailni analyza chyb (top-5 predikce)
% =========================================================================
fprintf('\n=== Detailni analyza chyb (top-5 predikce) ===\n');

% Vytvor slozku error-analysis pokud neexistuje a soubor pro analyzu
analyza_dir = fullfile('..', 'error-analysis');
if ~isfolder(analyza_dir), mkdir(analyza_dir); end

top5_file = fullfile(analyza_dir, 'top5_chyby.txt');
fid = fopen(top5_file, 'w');
if fid == -1
    warning('Nelze otevrit %s pro zapis. Top-5 vypis pujde jen do konzole.', top5_file);
    fid = 1;     % zapis do konzole
end

fprintf(fid, '=== TOP-5 PREDIKCE PRO VSECHNY CHYBNE KLASIFIKACE ===\n');
fprintf(fid, 'Sit: %s, Pocet trid: %d, Presnost: %.2f %%\n\n', ...
    'SqueezeNet (transfer)', numel(tridy), accuracy*100);

% Histogram top-1 skore u chybnych klasifikaci
top1_chybne = zeros(numel(spatne_idx), 1);

for i = 1:numel(spatne_idx)
    idx = spatne_idx(i);
    scores = YScores(idx, :);
    [top5_scores, top5_idx] = maxk(scores, min(5, numel(scores)));
    top5_labels = tridy(top5_idx);

    top1_chybne(i) = top5_scores(1);

    fprintf(fid, '--- Chyba #%d ---\n', i);
    fprintf(fid, 'Soubor:         %s\n', imdsTest.Files{idx});
    fprintf(fid, 'Skutecna trida: %s\n', char(YTest(idx)));
    fprintf(fid, 'Predikce:       %s\n', char(YPred(idx)));
    fprintf(fid, 'Top 5 predikci:\n');
    skutecna_v_top5 = false;
    for j = 1:numel(top5_labels)
        marker = '';
        if strcmp(top5_labels{j}, char(YTest(idx)))
            marker = '   <-- SKUTECNA TRIDA';
            skutecna_v_top5 = true;
        end
        fprintf(fid, '  %d. %-20s %6.2f %%%s\n', ...
            j, top5_labels{j}, top5_scores(j)*100, marker);
    end
    if ~skutecna_v_top5
        fprintf(fid, '  (skutecna trida NENI v top-5)\n');
    end
    fprintf(fid, '\n');
end

% Souhrn pro analyzu
top3_hits = 0;
top5_hits = 0;
for i = 1:numel(spatne_idx)
    idx = spatne_idx(i);
    scores = YScores(idx, :);
    [~, top5_idx] = maxk(scores, min(5, numel(scores)));
    top5_labels = tridy(top5_idx);
    if any(strcmp(top5_labels(1:min(3, end)), char(YTest(idx))))
        top3_hits = top3_hits + 1;
    end
    if any(strcmp(top5_labels, char(YTest(idx))))
        top5_hits = top5_hits + 1;
    end
end

fprintf(fid, '=== SOUHRN ===\n');
fprintf(fid, 'Pocet chyb celkem:                  %d / %d (%.1f %%)\n', ...
    numel(spatne_idx), numel(YTest), 100*numel(spatne_idx)/numel(YTest));
fprintf(fid, 'Skutecna trida v top-3:             %d / %d (%.1f %%)\n', ...
    top3_hits, numel(spatne_idx), 100*top3_hits/max(1,numel(spatne_idx)));
fprintf(fid, 'Skutecna trida v top-5:             %d / %d (%.1f %%)\n', ...
    top5_hits, numel(spatne_idx), 100*top5_hits/max(1,numel(spatne_idx)));
fprintf(fid, 'Pocet "jistych" chyb (top-1 > 80%%): %d / %d\n', ...
    sum(top1_chybne > 0.80), numel(spatne_idx));
fprintf(fid, 'Pocet "hadanych" chyb (top-1 < 40%%): %d / %d\n', ...
    sum(top1_chybne < 0.40), numel(spatne_idx));

if fid ~= 1
    fclose(fid);
    fprintf('\nDetailni analyza chyb ulozena do %s\n', top5_file);
end

% --- Histogram top-1 skore u chyb (pomocna vizualizace pro analyzu) ---
if ~isempty(spatne_idx)
    figure('Position', [100, 100, 700, 400]);
    histogram(top1_chybne * 100, 0:10:100);
    xlabel('Top-1 skore u chybne klasifikace (%)');
    ylabel('Pocet chyb');
    title('Distribuce top-1 skore u chybnych klasifikaci');
    grid on;
    saveas(gcf, fullfile(analyza_dir, 'histogram_top1_chyby.png'));
    fprintf('Histogram top-1 skore chyb ulozen do %s\n', ...
        fullfile(analyza_dir, 'histogram_top1_chyby.png'));
end

diary off;
fprintf('Konzolovy vystup ulozen do %s\n', diary_file);
