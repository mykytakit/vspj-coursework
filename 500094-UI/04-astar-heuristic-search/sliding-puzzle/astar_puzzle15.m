function [reseni, pocet_expandovanych, cas, timeout] = astar_puzzle15(pocatecni_stav, cilovy_stav, casovy_limit)
% ASTAR_PUZZLE15 Resi 15-puzzle pomoci algoritmu A* s Manhattan heuristikou
% Pouziva stejnou optimalizaci jako astar_puzzle (containers.Map)
% Vstup:
%   pocatecni_stav - vektor 1x16 (0 = prazdne pole)
%   cilovy_stav    - vektor 1x16
%   casovy_limit   - max cas v sekundach (default 60)
% Vystup:
%   reseni              - cell array stavu (prazdne pokud timeout)
%   pocet_expandovanych - pocet expandovanych uzlu
%   cas                 - skutecny cas behu v sekundach
%   timeout             - true pokud byl prekrocen casovy limit

if nargin < 3
    casovy_limit = 60;
end

t_start = tic;
reseni = {};
pocet_expandovanych = 0;
timeout = false;

stav_klic = @(s) sprintf('%d ', s);
cil_klic  = stav_klic(cilovy_stav);
poc_klic  = stav_klic(pocatecni_stav);
h0 = heuristika_puzzle15(pocatecni_stav, cilovy_stav);

open_map   = containers.Map('KeyType','char','ValueType','double');
closed_map = containers.Map('KeyType','char','ValueType','logical');
g_map      = containers.Map('KeyType','char','ValueType','double');
parent_map = containers.Map('KeyType','char','ValueType','char');
stav_uloz  = containers.Map('KeyType','char','ValueType','any');

g_map(poc_klic)      = 0;
open_map(poc_klic)   = h0;
parent_map(poc_klic) = '';
stav_uloz(poc_klic)  = pocatecni_stav;
open_fronta          = {h0, poc_klic};

while ~isempty(open_fronta)
    % Zkontroluj casovy limit
    if toc(t_start) > casovy_limit
        timeout = true;
        cas = toc(t_start);
        fprintf('  [TIMEOUT] Casovy limit %ds prekorocen po %d expandovanych uzlech.\n', ...
            casovy_limit, pocet_expandovanych);
        return;
    end

    % Vyber uzel s nejnizsim f
    best_f = inf; best_idx = 0;
    for i = 1:size(open_fronta, 1)
        if open_fronta{i,1} < best_f
            best_f = open_fronta{i,1}; best_idx = i;
        end
    end
    akt_klic = open_fronta{best_idx, 2};
    open_fronta(best_idx, :) = [];
    remove(open_map, akt_klic);

    if isKey(closed_map, akt_klic); continue; end
    closed_map(akt_klic) = true;
    pocet_expandovanych  = pocet_expandovanych + 1;

    akt_stav = stav_uloz(akt_klic);
    akt_g    = g_map(akt_klic);

    if strcmp(akt_klic, cil_klic)
        reseni = rekonstruuj(parent_map, stav_uloz, poc_klic, akt_klic);
        cas = toc(t_start);
        return;
    end

    nasledniky = generuj_nasledovniky15(akt_stav);
    for i = 1:length(nasledniky)
        nas      = nasledniky{i};
        nas_klic = stav_klic(nas);
        if isKey(closed_map, nas_klic); continue; end
        g_nove = akt_g + 1;
        if ~isKey(g_map, nas_klic) || g_nove < g_map(nas_klic)
            h_nove = heuristika_puzzle15(nas, cilovy_stav);
            f_nove = g_nove + h_nove;
            g_map(nas_klic)      = g_nove;
            parent_map(nas_klic) = akt_klic;
            stav_uloz(nas_klic)  = nas;
            if ~isKey(open_map, nas_klic)
                open_fronta(end+1, :) = {f_nove, nas_klic};
            else
                for j = 1:size(open_fronta,1)
                    if strcmp(open_fronta{j,2}, nas_klic)
                        open_fronta{j,1} = f_nove; break;
                    end
                end
            end
            open_map(nas_klic) = f_nove;
        end
    end
end
cas = toc(t_start);
end

function cesta = rekonstruuj(parent_map, stav_uloz, poc_klic, cil_klic)
cesta = {}; klic = cil_klic;
while true
    cesta{end+1} = stav_uloz(klic);
    if strcmp(klic, poc_klic); break; end
    klic = parent_map(klic);
end
cesta = fliplr(cesta);
end

function nasledniky = generuj_nasledovniky15(stav)
% Pohyby prazdneho pole v mrízce 4x4
nasledniky = {};
pos = find(stav == 0);
r = ceil(pos/4); s = mod(pos-1,4)+1;
pohyby = [-1,0; 1,0; 0,-1; 0,1];
for i = 1:4
    nr = r+pohyby(i,1); ns = s+pohyby(i,2);
    if nr>=1 && nr<=4 && ns>=1 && ns<=4
        npos = (nr-1)*4+ns;
        novy = stav; novy(pos)=novy(npos); novy(npos)=0;
        nasledniky{end+1} = novy;
    end
end
end
