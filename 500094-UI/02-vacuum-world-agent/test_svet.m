% Testovaci skript pro svet
s = svet_vysavace(10, 0.4);
s.vizualizuj();
stats = s.get_statistiky();
fprintf('Spinava policka: %d\n', stats.spinave);