% queens_utils.m
function stav = generuj_stav(N)
    % Vygeneruje nahodnou permutaci
    stav = randperm(N);
end

function h = pocet_konfliktu(stav)
    % Spocita pocet dvojic dam, ktere se ohrozuji diagonalne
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