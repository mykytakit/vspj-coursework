% realtime_webcam.m
% Real-time klasifikace z webkamery
%
% Skript:
%   - nacte natrenovanou sit z ../transfer-learning/netTransfer.mat
%   - zacne snimat z webkamery a klasifikovat kazdy frame
%   - zobrazi obraz + label + skore v real time
%   - pro ukonceni zavrete okno
%
% Pozadavek:
%   MATLAB Support Package for USB Webcams (Add-Ons -> Get Hardware
%   Support Packages). Pokud neni nainstalovan, prikaz 'webcam' selze.

clear; clc; close all;

% --- Nacteni site ---
load(fullfile('..', 'transfer-learning', 'netTransfer.mat'), 'netTransfer');
inputSize = netTransfer.Layers(1).InputSize(1:2);

% --- Pripojeni webkamery ---
try
    cam = webcam;
catch ME
    fprintf(2, 'Chyba pri pripojeni webkamery: %s\n', ME.message);
    fprintf(2, 'Nainstalujte: Add-Ons -> MATLAB Support Package for USB Webcams.\n');
    return;
end

% --- Hlavni smycka ---
hFig = figure('Name', 'Real-time klasifikace', 'Position', [100, 100, 800, 600]);
fprintf('Real-time klasifikace spustena. Zavrete okno pro ukonceni.\n');

% Pro vyhlazeni labelu (neblika kazdy frame)
last_label = '';
last_score = 0;

frame_count = 0;
t_start = tic;

while ishandle(hFig)
    img = snapshot(cam);

    % Predzpracovani
    if size(img, 3) == 1
        img = repmat(img, 1, 1, 3);
    end
    img_resized = imresize(img, inputSize);

    % Klasifikace
    t1 = tic;
    [label, scores] = classify(netTransfer, img_resized);
    cas = toc(t1);

    last_label = char(label);
    last_score = max(scores) * 100;

    % Zobrazeni
    if ishandle(hFig)
        figure(hFig);
        imshow(img);
        title(sprintf('%s   (%.1f %%)   - inferenci: %.3f s', ...
            last_label, last_score, cas), ...
            'FontSize', 14, 'Interpreter', 'none');
        drawnow;
    end

    frame_count = frame_count + 1;
end

% --- Statistiky ---
celk = toc(t_start);
fprintf('\nUkonceno. Pocet snimku: %d, celkovy cas: %.1f s, FPS: %.1f\n', ...
    frame_count, celk, frame_count / max(1, celk));

clear cam;
