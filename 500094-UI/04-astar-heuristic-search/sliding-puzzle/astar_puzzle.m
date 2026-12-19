function [reseni, pocet_expandovanych, cas] = astar_puzzle(pocatecni_stav, cilovy_stav, typ_heuristiky)
% ASTAR_PUZZLE Resi 8-puzzle pomoci algoritmu A*
% Vstup:
%   pocatecni_stav  - vektor 1x9 (0 = prazdne pole)
%   cilovy_stav     - vektor 1x9
%   typ_heuristiky  - string: 'manhattan', 'hamming', 'linearni'
% Vystup:
%   reseni              - cell array stavu od pocatku do cile
%   pocet_expandovanych - pocet expandovanych uzlu
%   cas                 - cas behu v sekundach

t_start = tic;

% Uzel: {stav, g, f, rodic_index}
% OPEN list jako pole structs serazenych podle f
% CLOSED list jako containers.Map pro rychle hledani

stav_str = @(s) num2str(s);  % stav -> string klic

% Inicializace
h0 = heuristika_puzzle(pocatecni_stav, cilovy_stav, typ_heuristiky);
open_stavy  = {pocatecni_stav};   % cell array stavu
open_g      = [0];
open_f      = [h0];
open_rodic  = [0];                % index rodice (0 = zadny)
all_stavy   = {pocatecni_stav};   % vsechny uzly pro rekonstrukci
all_g       = [0];
all_rodic   = [0];

closed = containers.Map('KeyType','char','ValueType','logical');
pocet_expandovanych = 0;

reseni = {};

while ~isempty(open_f)
    % Najdi uzel s nejnizsim f
    [~, idx] = min(open_f);
    akt_stav  = open_stavy{idx};
    akt_g     = open_g(idx);
    akt_rodic = open_rodic(idx);

    % Najdi index v all_stavy
    akt_all_idx = najdi_v_all(all_stavy, akt_stav);

    % Odeber z OPEN
    open_stavy(idx)  = [];
    open_g(idx)      = [];
    open_f(idx)      = [];
    open_rodic(idx)  = [];

    % Zkontroluj CLOSED
    klic = stav_str(akt_stav);
    if isKey(closed, klic)
        continue;
    end
    closed(klic) = true;
    pocet_expandovanych = pocet_expandovanych + 1;

    % Cil?
    if isequal(akt_stav, cilovy_stav)
        reseni = rekonstruuj_cestu(all_stavy, all_rodic, akt_all_idx);
        cas = toc(t_start);
        return;
    end

    % Generuj nasledovniky
    nasledniky = generuj_nasledovniky(akt_stav);
    for i = 1:length(nasledniky)
        nas = nasledniky{i};
        nas_klic = stav_str(nas);
        if isKey(closed, nas_klic)
            continue;
        end
        g_nove = akt_g + 1;
        h_nove = heuristika_puzzle(nas, cilovy_stav, typ_heuristiky);
        f_nove = g_nove + h_nove;

        % Zkontroluj zda uz je v OPEN
        v_open = false;
        for j = 1:length(open_stavy)
            if isequal(open_stavy{j}, nas)
                v_open = true;
                if g_nove < open_g(j)
                    open_g(j) = g_nove;
                    open_f(j) = f_nove;
                    % Aktualizuj rodice v all_stavy
                    nas_all_idx = najdi_v_all(all_stavy, nas);
                    all_g(nas_all_idx) = g_nove;
                    all_rodic(nas_all_idx) = akt_all_idx;
                end
                break;
            end
        end

        if ~v_open
            open_stavy{end+1} = nas;
            open_g(end+1)     = g_nove;
            open_f(end+1)     = f_nove;
            open_rodic(end+1) = akt_all_idx;
            all_stavy{end+1}  = nas;
            all_g(end+1)      = g_nove;
            all_rodic(end+1)  = akt_all_idx;
        end
    end
end

% Reseni nenalezeno
reseni = {};
cas = toc(t_start);
end

% -------------------------------------------------------
function idx = najdi_v_all(all_stavy, stav)
idx = 0;
for i = length(all_stavy):-1:1
    if isequal(all_stavy{i}, stav)
        idx = i;
        return;
    end
end
end

% -------------------------------------------------------
function cesta = rekonstruuj_cestu(all_stavy, all_rodic, cil_idx)
cesta = {};
idx = cil_idx;
while idx ~= 0
    cesta{end+1} = all_stavy{idx};
    idx = all_rodic(idx);
end
cesta = fliplr(cesta);
end

% -------------------------------------------------------
function nasledniky = generuj_nasledovniky(stav)
% Pohyby prazdneho pole (0): nahoru, dolu, vlevo, vpravo
nasledniky = {};
pos = find(stav == 0);  % pozice prazdneho pole (1-9)
[r, s] = deal(ceil(pos/3), mod(pos-1,3)+1);

pohyby = [-1,0; 1,0; 0,-1; 0,1];  % [dr, ds]
for i = 1:4
    nr = r + pohyby(i,1);
    ns = s + pohyby(i,2);
    if nr >= 1 && nr <= 3 && ns >= 1 && ns <= 3
        npos = (nr-1)*3 + ns;
        novy = stav;
        novy(pos) = novy(npos);
        novy(npos) = 0;
        nasledniky{end+1} = novy;
    end
end
end
