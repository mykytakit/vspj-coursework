% priprava_dat.m
% Transfer Learning - priprava dat
%
% Skript:
%   1) nacte dataset ze slozky 'dataset/' (slozky = labely)
%   2) overi pocetnost trid (>= 30 obr./trida)
%   3) rozdeli na trenovaci a testovaci set 80/20 (stratified)
%   4) zobrazi nahled 16 nahodnych trenovacich obrazku
%   5) ulozi imdsTrain a imdsTest do 'dataset_prepared.mat'

clear; clc; close all;

% --- Nacteni datasetu z disku ---
imds = imageDatastore('dataset/', ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

% --- Vypis pocetnosti trid ---
fprintf('=== Info o datasetu ===\n');
fprintf('Celkovy pocet obrazku: %d\n', numel(imds.Files));
tridyCount = countEachLabel(imds);
disp(tridyCount);

% Kontrola: kazda trida alespon 30 obrazku?
if any(tridyCount.Count < 30)
    warning('Nektera trida ma mene nez 30 obrazku! Pridejte dalsi.');
end

% Kontrola: alespon 3 tridy?
if numel(unique(imds.Labels)) < 3
    error('Dataset musi obsahovat alespon 3 tridy (3 podslozky).');
end

% --- Rozdeleni 80/20 (stratified) ---
% Random seed pro reprodukovatelnost
rng(42);
[imdsTrain, imdsTest] = splitEachLabel(imds, 0.8, 'randomized');

fprintf('\nTrenovaci set: %d obrazku\n', numel(imdsTrain.Files));
fprintf('Testovaci set: %d obrazku\n', numel(imdsTest.Files));

fprintf('\nRozdeleni na tridy (train/test):\n');
disp(countEachLabel(imdsTrain));
disp(countEachLabel(imdsTest));

% --- Nahled 16 nahodnych trenovacich obrazku ---
figure('Position', [100, 100, 900, 700]);
perm = randperm(numel(imdsTrain.Files), min(16, numel(imdsTrain.Files)));
for i = 1:numel(perm)
    subplot(4, 4, i);
    img = readimage(imdsTrain, perm(i));
    imshow(img);
    title(string(imdsTrain.Labels(perm(i))), 'Interpreter', 'none');
end
sgtitle('Nahled trenovacich dat (16 nahodnych obrazku)');
saveas(gcf, 'dataset_preview.png');
fprintf('\nNahled ulozen do dataset_preview.png\n');

% --- Ulozeni pro pozdejsi pouziti ---
save('dataset_prepared.mat', 'imdsTrain', 'imdsTest');
fprintf('Data ulozena do dataset_prepared.mat\n');
