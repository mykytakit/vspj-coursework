% transfer_learning.m
% Transfer Learning - prizpusobeni SqueezeNet vlastnimu datasetu
%
% Skript:
%   1) nacte pripravena data (dataset_prepared.mat)
%   2) nacte SqueezeNet a nahradi posledni 1x1 konv. + klasifikacni vrstvu
%   3) nastavi data augmentation (rotace, zrcadleni, posun)
%   4) provede trenink (sgdm, 10 epoch, LR 1e-4)
%   5) ulozi natrenovanou sit do netTransfer.mat

clear; clc; close all;

% --- Nacteni pripravenych dat ---
if ~isfile('dataset_prepared.mat')
    error('Soubor dataset_prepared.mat nenalezen. Spustte nejprve priprava_dat.m');
end
load('dataset_prepared.mat', 'imdsTrain', 'imdsTest');

% --- Nacteni predtrenovane site ---
% SqueezeNet je vychozi (vzdy dostupna). Ostatni site vyzaduji stazeni.
net = squeezenet;

% --- Pocet trid v nasem datasetu ---
numClasses = numel(categories(imdsTrain.Labels));
fprintf('Pocet trid v nasem datasetu: %d\n', numClasses);
fprintf('Tridy: %s\n', strjoin(string(categories(imdsTrain.Labels)), ', '));

% --- Uprava posledni vrstvy ---
% U SqueezeNet je struktura konce site:
%   'conv10'                        - 1x1 konvoluce, 1000 filtru (ImageNet)
%   'relu_conv10'                   - ReLU
%   'pool10'                        - Global Average Pooling
%   'prob'                          - Softmax
%   'ClassificationLayer_predictions' - Classification output
%
% Nahradime 'conv10' za novou 1x1 konv. s numClasses filtry
% a 'ClassificationLayer_predictions' za novou klasifikacni vrstvu.
% Faktor 10 znamena, ze nove vrstvy se uci 10x rychleji nez zbytek.

lgraph = layerGraph(net);

newConvLayer = convolution2dLayer([1 1], numClasses, ...
    'Name',                  'conv_new', ...
    'WeightLearnRateFactor', 10, ...
    'BiasLearnRateFactor',   10);
lgraph = replaceLayer(lgraph, 'conv10', newConvLayer);

newClassLayer = classificationLayer('Name', 'classoutput_new');
lgraph = replaceLayer(lgraph, 'ClassificationLayer_predictions', newClassLayer);

% --- Data augmentation + resize ---
inputSize = net.Layers(1).InputSize(1:2);    % 227 x 227
imageAugmenter = imageDataAugmenter( ...
    'RandRotation',     [-15, 15], ...       % rotace +/- 15 stupnu
    'RandXReflection',  true, ...            % zrcadleni vlevo-vpravo
    'RandXTranslation', [-10, 10], ...       % horizontalni posun +/- 10 px
    'RandYTranslation', [-10, 10]);          % vertikalni posun +/- 10 px

augimdsTrain = augmentedImageDatastore(inputSize, imdsTrain, ...
    'DataAugmentation',  imageAugmenter, ...
    'ColorPreprocessing', 'gray2rgb');       % pripadne sedotonove rozsiri na RGB
augimdsTest  = augmentedImageDatastore(inputSize, imdsTest, ...
    'ColorPreprocessing', 'gray2rgb');

% --- Nastaveni treninku ---
options = trainingOptions('sgdm', ...
    'MiniBatchSize',         16, ...
    'MaxEpochs',             10, ...
    'InitialLearnRate',      1e-4, ...        % Maly LR - predtrenovane vahy nepokazime
    'Shuffle',               'every-epoch', ...
    'ValidationData',        augimdsTest, ...
    'ValidationFrequency',   10, ...
    'Verbose',               false, ...
    'Plots',                 'training-progress', ...
    'ExecutionEnvironment',  'auto');         % auto = GPU pokud dostupna, jinak CPU

% --- Trenink ---
fprintf('\n=== Zacatek treninku (muze trvat nekolik minut) ===\n');
tic;
netTransfer = trainNetwork(augimdsTrain, lgraph, options);
cas_trenink = toc;
fprintf('Trenink dokoncen za %.2f s (%.2f min)\n', cas_trenink, cas_trenink/60);

% --- Ulozeni site ---
save('netTransfer.mat', 'netTransfer', 'cas_trenink');
fprintf('Sit ulozena do netTransfer.mat (cas treninku: %.2f min)\n', cas_trenink/60);
