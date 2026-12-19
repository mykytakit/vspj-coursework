% Parametry simulace
N = 10;
smetti_hustota = 0.4;
max_pohybu = 200;

svet = svet_vysavace(N, smetti_hustota);
pos = [randi(N), randi(N)]; % Nahodna pozice
smer = 1; % 0=S, 1=V, 2=J, 3=Z
pohyby_count = 0;

while pohyby_count < max_pohybu && svet.get_statistiky().spinave > 0
    % 1. Percepce
    p.vidim_smeti = svet.mapa(pos(1), pos(2)) == 1;
    
    % Vypocet pozice pred agentem
    next_pos = pos;
    if smer == 0, next_pos(1) = pos(1) - 1;
    elseif smer == 1, next_pos(2) = pos(2) + 1;
    elseif smer == 2, next_pos(1) = pos(1) + 1;
    elseif smer == 3, next_pos(2) = pos(2) - 1;
    end
    
    % Detekce steny
    p.vidim_stenu = next_pos(1) < 1 || next_pos(1) > N || ...
                    next_pos(2) < 1 || next_pos(2) > N;
                
    % 2. Rozhodnuti agenta
    akce = muj_agent(p);
    
    % 3. Provedeni akce
    if strcmp(akce, 'VYSAJ')
        svet.vycisti_policko(pos(1), pos(2));
    elseif strcmp(akce, 'OTOC_VPRAVO')
        smer = mod(smer + 1, 4);
    elseif strcmp(akce, 'POHNI_SE')
        pos = next_pos;
        pohyby_count = pohyby_count + 1;
    end
end

% Zapis vysledku
stats = svet.get_statistiky();
fid = fopen('vyhodnoceni.txt', 'w');
fprintf(fid, 'Cistota: %.2f%%\nPohyby: %d', stats.procento, pohyby_count);
fclose(fid);