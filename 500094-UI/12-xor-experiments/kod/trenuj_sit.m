function vysledek = trenuj_sit(cfg)
% TRENUJ_SIT - Univerzalni trenink dvouvrstve site pro XOR.
%
% PROC tato funkce:
%   Jadro vsech experimentu. Stejna trenovaci smycka, jen jine parametry.
%   Tim je zaruceno ferove srovnani -- rozdily ve vysledcich jsou dany
%   ZMENOU PARAMETRU, ne ruznym kodem.
%
% Vstup (struktura cfg s polozkami):
%   cfg.aktivace        -- 'sigmoid'|'tanh'|'relu'|'prahova' (skryta vrstva)
%   cfg.aktivace_vystup -- aktivace vystupni vrstvy (typicky 'sigmoid')
%   cfg.n_skryta        -- pocet skrytych neuronu (1, 2, 4, 8, ...)
%   cfg.init            -- inicializacni strategie
%   cfg.lr              -- learning rate (rychlost uceni)
%   cfg.max_epoch       -- maximalni pocet epoch
%   cfg.cil_chyba       -- cilova MSE pro predcasne ukonceni
%   cfg.seed            -- seed nahodneho generatoru
%
% Vystup (struktura vysledek):
%   vysledek.konvergoval       -- logicky priznak (MSE < cil_chyba)
%   vysledek.epocha_konvergence-- pocet epoch do dosazeni cile (Inf jinak)
%   vysledek.finalni_mse       -- MSE po posledni epose
%   vysledek.uspesnost         -- pocet spravne klasifikovanych vzoru z 4
%   vysledek.cas               -- doba trenovani [s] (jen algoritmus)
%   vysledek.mse_historie      -- vektor MSE pres epochy
%   vysledek.divergoval        -- true pokud MSE prekrocila prah (NaN/Inf)
%   vysledek.W1, b1, W2, b2    -- vysledne vahy

%% Reprodukovatelnost
rng(cfg.seed);

%% Trenovaci data XOR
% Vstupy ve sloupcich (2 x 4), aby se hodily na maticove operace W*X.
X = [0 0 1 1; 0 1 0 1];   % 2 x 4
T = [0 1 1 0];            % 1 x 4

%% Inicializace
[W1, b1, W2, b2] = inicializuj_vahy(cfg.init, 2, cfg.n_skryta, 1);

%% Aktivacni funkce a derivace
[f1, df1] = aktivace(cfg.aktivace);
[f2, df2] = aktivace(cfg.aktivace_vystup);

%% Trenovaci smycka — vektorizovano pres vsechny 4 vzory najednou
mse_historie = nan(cfg.max_epoch, 1);
divergoval   = false;

tic;
for epoch = 1:cfg.max_epoch

    % -- Dopredny pruchod (cely batch 4 vzoru) --
    S1 = W1 * X + b1;        % (n_skryta x 4)
    H  = f1(S1);             % (n_skryta x 4)

    S2 = W2 * H + b2;        % (1 x 4)
    Y  = f2(S2);             % (1 x 4)

    % -- MSE pres vsechny 4 vzory --
    chyba = Y - T;
    mse   = mean(chyba.^2);
    mse_historie(epoch) = mse;

    % Detekce divergence (NaN nebo Inf z prilis velkeho LR)
    if ~isfinite(mse) || mse > 1e6
        divergoval = true;
        break;
    end

    % Detekce stagnace -- pokud se MSE nezmenila o vic nez 1e-10
    % po 100 epoch, dale nema smysl trenovat (typicky prahova funkce
    % s nulovym gradientem, nebo sit zaseknuta v lokalnim minimu).
    if epoch > 100
        zmena = abs(mse_historie(epoch - 100) - mse);
        if isfinite(zmena) && zmena < 1e-10
            break;
        end
    end

    % Predcasne ukonceni pri dosazeni cilove chyby
    if mse < cfg.cil_chyba
        break;
    end

    % -- Zpetny pruchod (batch backprop) --
    % Vystupni vrstva
    delta2 = chyba .* df2(S2, Y);   % (1 x 4)

    % Skryta vrstva (chyba propagovana zpet)
    delta1 = (W2' * delta2) .* df1(S1, H);   % (n_skryta x 4)

    % -- Gradienty (prumer pres 4 vzory) --
    dW2 = (delta2 * H') / 4;
    db2 = mean(delta2, 2);

    dW1 = (delta1 * X') / 4;
    db1 = mean(delta1, 2);

    % -- Aktualizace vah (gradient descent) --
    W2 = W2 - cfg.lr * dW2;
    b2 = b2 - cfg.lr * db2;
    W1 = W1 - cfg.lr * dW1;
    b1 = b1 - cfg.lr * db1;
end
cas = toc;

%% Vyhodnoceni
% Konecny forward pass s aktualnimi vahami
S1f = W1 * X + b1;
Hf  = f1(S1f);
S2f = W2 * Hf + b2;
Yf  = f2(S2f);

% Klasifikace: prah 0.5 (sigmoid/tanh skvele, ReLU/prahova orezeme)
Y_pred = double(Yf >= 0.5);
uspesnost = sum(Y_pred == T);

% Orez historie na realne pocty epoch
mse_historie = mse_historie(1:min(epoch, cfg.max_epoch));
finalni_mse  = mse_historie(end);
konvergoval  = (finalni_mse < cfg.cil_chyba) && ~divergoval;

if konvergoval
    epocha_konvergence = epoch;
else
    epocha_konvergence = Inf;
end

%% Zabalit vystup
vysledek.konvergoval        = konvergoval;
vysledek.divergoval         = divergoval;
vysledek.epocha_konvergence = epocha_konvergence;
vysledek.finalni_mse        = finalni_mse;
vysledek.uspesnost          = uspesnost;
vysledek.cas                = cas;
vysledek.mse_historie       = mse_historie;
vysledek.W1 = W1;  vysledek.b1 = b1;
vysledek.W2 = W2;  vysledek.b2 = b2;
end
