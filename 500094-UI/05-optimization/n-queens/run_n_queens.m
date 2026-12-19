% run_n_queens.m
N = 8;
pocet_behu = 100;

uspechy_hc = 0; uspechy_sa = 0;
kroky_hc_vsechny = []; kroky_sa_vsechny = [];
konecne_h_hc = zeros(1, pocet_behu);
nejlepsi_stav_hc = [];

for i = 1:pocet_behu
    pocatecni_stav = generuj_stav(N);
    
    [stav_hc, h_hc, kroky_hc, ~] = hill_climbing(pocatecni_stav);
    kroky_hc_vsechny = [kroky_hc_vsechny, kroky_hc];
    konecne_h_hc(i) = h_hc;
    if h_hc == 0
        uspechy_hc = uspechy_hc + 1;
        nejlepsi_stav_hc = stav_hc;
    end
    
    [~, h_sa, kroky_sa, ~] = simulated_annealing(pocatecni_stav);
    kroky_sa_vsechny = [kroky_sa_vsechny, kroky_sa];
    if h_sa == 0
        uspechy_sa = uspechy_sa + 1;
    end
end

fprintf('Problem N dam (N=8), 100 behu:\n');
fprintf('\n--- Hill Climbing ---\n');
fprintf('Uspesnost (h=0):\t\t%.1f %%\n', uspechy_hc);
fprintf('Prumerny pocet kroku:\t\t%.1f\n', mean(kroky_hc_vsechny));
fprintf('Nejrychlejsi nalezeni:\t\t%d kroku\n', min(kroky_hc_vsechny));
fprintf('Nejpomalejsi nalezeni:\t\t%d kroku\n', max(kroky_hc_vsechny));

fprintf('\n--- Simulated Annealing ---\n');
fprintf('Uspesnost (h=0):\t\t%.1f %%\n', uspechy_sa);
fprintf('Prumerny pocet kroku:\t\t%.1f\n', mean(kroky_sa_vsechny));

if ~exist('vysledky', 'dir'), mkdir('vysledky'); end

if ~isempty(nejlepsi_stav_hc)
    figure(1);
    sachovnice = zeros(N);
    sachovnice(1:2:end, 2:2:end) = 1;
    sachovnice(2:2:end, 1:2:end) = 1;
    imagesc(sachovnice); colormap([0.9 0.9 0.9; 0.4 0.4 0.4]); hold on;
    for r = 1:N
        text(nejlepsi_stav_hc(r), r, '♛', 'FontSize', 30, 'HorizontalAlignment', 'center', 'Color', 'k');
    end
    axis equal off;
    title('Vizualizace nalezeneho reseni (Hill Climbing)');
    saveas(gcf, 'vysledky/sachovnice_8dam.png');
end

figure(2);
histogram(konecne_h_hc, 'BinMethod', 'integers', 'FaceColor', '#0072BD');
xlabel('Pocet zbyvajicich konfliktu (h)');
ylabel('Cetnost ze 100 behu');
title('Rozlozeni finalnich hodnot h pro Hill Climbing');
grid on;
saveas(gcf, 'vysledky/histogram_konflikty.png');

% ── local functions ──────────────────────────────────────────────────────────
function stav = generuj_stav(N)
    stav = randperm(N);
end