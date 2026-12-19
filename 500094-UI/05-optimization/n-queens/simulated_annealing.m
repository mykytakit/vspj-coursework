function [vysledny_stav, h_vysledne, pocet_kroku, h_historie] = simulated_annealing(pocatecni_stav)
    stav = pocatecni_stav;
    h = pocet_konfliktu(stav);
    h_historie = h;
    pocet_kroku = 0;
    N = length(stav);
    
    T = 10.0;
    T_min = 0.001;
    alpha = 0.995;
    
    while h > 0 && T > T_min
        i = randi(N); j = randi(N);
        while i == j, j = randi(N); end
        soused = stav;
        soused([i, j]) = soused([j, i]);
        
        h_souseda = pocet_konfliktu(soused);
        delta_h = h_souseda - h;
        
        if delta_h < 0 || rand() < exp(-delta_h / T)
            stav = soused;
            h = h_souseda;
        end
        
        pocet_kroku = pocet_kroku + 1;
        h_historie = [h_historie, h];
        T = T * alpha;
    end
    
    vysledny_stav = stav;
    h_vysledne = h;
end

function h = pocet_konfliktu(stav)
    N = length(stav);
    h = 0;
    for r1 = 1:N-1
        for r2 = r1+1:N
            if abs(r1 - r2) == abs(stav(r1) - stav(r2))
                h = h + 1;
            end
        end
    end
end