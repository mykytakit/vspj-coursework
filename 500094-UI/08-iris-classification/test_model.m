%% test_model.m -- Test exportovanych modelu na holdout testovaci sade
% Datum: duben 2026

%% 1) Nacteni testovacich dat a exportovanych modelu
load('test_vzorky.mat', 'iris_test');
load('modely_export.mat', 'trainedModel1', 'trainedModel2', 'trainedModel3');

%% 2) Skutecne tridy testovacich vzorku
skutecne_druhy = iris_test.Druh;
n_test = height(iris_test);

%% 3) Priprava tabulky priznaku (bez sloupce Druh) pro predikci
test_features = iris_test(:, 1:4);

%% 4) Predikce kazdeho modelu
predikce1 = trainedModel1.predictFcn(test_features);
predikce2 = trainedModel2.predictFcn(test_features);
predikce3 = trainedModel3.predictFcn(test_features);

%% 5) Vypocet accuracy pro kazdy model
acc1 = sum(strcmp(predikce1, skutecne_druhy)) / n_test * 100;
acc2 = sum(strcmp(predikce2, skutecne_druhy)) / n_test * 100;
acc3 = sum(strcmp(predikce3, skutecne_druhy)) / n_test * 100;

%% 6) Zobrazeni vysledku
fprintf('=== Test exportovanych modelu na holdout sade (%d vzorku) ===\n\n', n_test);
fprintf('%-25s  Accuracy\n', 'Model');
fprintf('%-25s  --------\n', repmat('-', 1, 25));
fprintf('%-25s  %.1f %%\n', 'trainedModel1', acc1);
fprintf('%-25s  %.1f %%\n', 'trainedModel2', acc2);
fprintf('%-25s  %.1f %%\n', 'trainedModel3', acc3);
fprintf('\n');

%% 7) Detailni porovnani predikcí pro kazdy vzorek
fprintf('=== Detailni porovnani predikcí ===\n\n');
fprintf('%-5s %-15s %-15s %-15s %-15s\n', ...
    'No.', 'Skutecny', 'Model1', 'Model2', 'Model3');
fprintf('%s\n', repmat('-', 1, 70));

for i = 1:n_test
    % Oznaceni spravnosti
    mark1 = ''; mark2 = ''; mark3 = '';
    if ~strcmp(predikce1{i}, skutecne_druhy{i}), mark1 = ' !!'; end
    if ~strcmp(predikce2{i}, skutecne_druhy{i}), mark2 = ' !!'; end
    if ~strcmp(predikce3{i}, skutecne_druhy{i}), mark3 = ' !!'; end
    
    fprintf('%-5d %-15s %-15s %-15s %-15s\n', ...
        i, skutecne_druhy{i}, ...
        [predikce1{i} mark1], ...
        [predikce2{i} mark2], ...
        [predikce3{i} mark3]);
end

fprintf('\nLegenda: !! = chybna predikce\n');

%% 8) Souhrnna tabulka
fprintf('\n=== Souhrnna tabulka ===\n');
results = table({'trainedModel1'; 'trainedModel2'; 'trainedModel3'}, ...
    [acc1; acc2; acc3], ...
    'VariableNames', {'Model', 'Accuracy_pct'});
disp(results);
