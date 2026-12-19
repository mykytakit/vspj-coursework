%% priprav_data.m -- Priprava dat: Klasifikace Iris datasetu
% Datum: duben 2026

%% 1) Nacteni Iris datasetu
load fisheriris
% meas = matice 150x4 (priznaky)
% species = cell array 150x1 (tridy)

%% 2) Vytvoreni tabulky pro Classification Learner App
iris_tabulka = array2table(meas, 'VariableNames', ...
    {'SepalLength', 'SepalWidth', 'PetalLength', 'PetalWidth'});
iris_tabulka.Druh = species;

%% 3) Nahodne oddeleni testovaci (holdout) sady
% rng('shuffle') nastavi generator nahodnych cisel na zaklade casu.
% Kazdy student (kazde spusteni) dostane JINE nahodne vzorky.
rng('shuffle');

% Celkovy pocet vzorku
n_celkem = height(iris_tabulka);  % = 150

% Nahodne vybereme 15 unikatnich indexu z rozsahu 1:150
% randperm(N, K) vygeneruje K nahodnych cisel z 1:N bez opakovani
test_indexy = randperm(n_celkem, 15);

% Logicky vektor: true = testovaci vzorek, false = trenovaci
je_test = false(n_celkem, 1);
je_test(test_indexy) = true;

% Rozdeleni tabulky na dve casti
iris_test  = iris_tabulka(je_test, :);   % 15 vzorku pro test
iris_train = iris_tabulka(~je_test, :);  % 135 vzorku pro trenovani

%% 4) Ulozeni testovacich vzorku pro pozdejsi pouziti
save('test_vzorky.mat', 'iris_test');

%% 5) Kontrolni vypis
fprintf('Trenovaci sada: %d vzorku\n', height(iris_train));
fprintf('Testovaci sada: %d vzorku\n', height(iris_test));
fprintf('\nRozlozeni trid v trenovaci sade:\n');
tabulate(iris_train.Druh)
fprintf('Rozlozeni trid v testovaci sade:\n');
tabulate(iris_test.Druh)

%% 6) Spusteni Classification Learner App
% V appce importujte promennou iris_train (NE iris_tabulka!)
% Response promenna: Druh
% Validace: 5-fold cross validation
fprintf('\nNyni spustte Classification Learner App prikazem:\n');
fprintf('  classificationLearner\n');
fprintf('Importujte promennou: iris_train\n');
fprintf('Response: Druh\n');
fprintf('Validace: 5-fold cross validation\n');
