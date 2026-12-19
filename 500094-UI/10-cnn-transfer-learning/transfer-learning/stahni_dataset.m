% stahni_dataset.m
% Pomocny skript pro stazeni MathWorks Flowers datasetu (5 trid).
% Spustte tento skript JEN POKUD nemate vlastni dataset.
% Po stazeni se vytvori slozka 'dataset/' se 5 podslozkami:
%   daisy, dandelion, rose, sunflower, tulip
%
% Zdroj: https://www.mathworks.com/help/deeplearning/ug/data-sets-for-deep-learning.html
% Licence: dataset je verejne dostupny pres MathWorks pro vyukove ucely.

clear; clc;

target_folder = 'dataset';
url = 'http://download.tensorflow.org/example_images/flower_photos.tgz';
archive_name = 'flower_photos.tgz';

if isfolder(target_folder) && ~isempty(dir(fullfile(target_folder, '*')))
    fprintf('Slozka "%s" jiz existuje a neni prazdna - nestahuji znovu.\n', ...
        target_folder);
    fprintf('Pokud chcete dataset stahnout znovu, smazte slozku "%s/".\n', ...
        target_folder);
    return;
end

fprintf('Stahuji Flowers dataset z %s ...\n', url);
fprintf('(velikost ~218 MB, muze chvili trvat)\n');
websave(archive_name, url);

fprintf('Rozbaluji archiv...\n');
untar(archive_name, '.');

% Po rozbaleni vznikne 'flower_photos/' s 5 podslozkami a souborem
% 'LICENSE.txt'. Prejmenujeme na 'dataset/' a zachovame strukturu.
if isfolder('flower_photos')
    movefile('flower_photos', target_folder);
end

% Smaz LICENSE.txt z dataset/ (jinak by ho imageDatastore ignoroval, ale
% pripadny .txt v rootu nase volani neovlivni - LICENSE je vsak pekne mit jinde)
license_in_dataset = fullfile(target_folder, 'LICENSE.txt');
if isfile(license_in_dataset)
    movefile(license_in_dataset, 'LICENSE_flowers.txt');
end

% Smaz archiv
if isfile(archive_name)
    delete(archive_name);
end

% Vypis vyslednou strukturu
fprintf('\n=== Hotovo ===\n');
fprintf('Dataset stazen do: %s/\n', target_folder);
sub = dir(target_folder);
sub = sub([sub.isdir] & ~startsWith({sub.name}, '.'));
fprintf('Pocet trid: %d\n', numel(sub));
for i = 1:numel(sub)
    n = numel(dir(fullfile(target_folder, sub(i).name, '*.jpg')));
    fprintf('  %-12s %d obrazku\n', sub(i).name, n);
end
fprintf('\nZdroj: TensorFlow Flowers Dataset (Creative Commons),\n');
fprintf('odkazovany v dokumentaci MATLABu Deep Learning Toolbox.\n');
fprintf('Pouzito vyhradne pro vyukove ucely.\n');
