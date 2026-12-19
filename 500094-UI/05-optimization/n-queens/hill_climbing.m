function [vysledny_stav, h_vysledne, pocet_kroku, h_historie] = hill_climbing(pocatecni_stav)
    stav = pocatecni_stav;
    h = pocet_konfliktu(stav);
    h_historie = h;
    pocet_kroku = 0;
    N = length(stav);
    
    while h > 0
        nejlepsi_h = h;
        nejlepsi_stav = stav;
        
        for i = 1:N-1
            for j = i+1:N
                soused = stav;
                soused([i, j]) = soused([j, i]);
                h_souseda = pocet_konfliktu(soused);
                if h_souseda < nejlepsi_h
                    nejlepsi_h = h_souseda;
                    nejlepsi_stav = soused;
                end
            end
        end
        
        if nejlepsi_h >= h
            break;
        end
        
        stav = nejlepsi_stav;
        h = nejlepsi_h;
        pocet_kroku = pocet_kroku + 1;
        h_historie = [h_historie, h];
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