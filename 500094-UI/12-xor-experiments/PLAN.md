# PLAN.md — sepsání hypotéz před experimenty

> **Účel tohoto souboru:** sepsat výzkumnou otázku a hypotézy
> **dříve**, než byly experimenty spuštěny. Slouží jako důkaz,
> že hypotézy nejsou „domyšlené po faktu".

## Výzkumná otázka

Které architektonické a tréninkové volby (aktivační funkce, počet
skrytých neuronů, inicializace vah, learning rate) jsou nutné
a postačující pro spolehlivé řešení XOR neuronovou sítí 2-H-1,
a jak velký rozptyl má každý faktor přes 30 náhodných inicializací?

## Baseline

- Architektura **2-2-1**
- Aktivace skryté i výstupní vrstvy: **sigmoid**
- Inicializace vah: **Xavier**
- Learning rate: **1.0** (stejně jako v původní implementaci — sigmoid + XOR vyžaduje vyšší lr)
- Maximální počet epoch: **10000**
- Cílová chyba MSE: **0.01**
- Počet běhů: **30** (různé seedy 1–30)

## Experiment 1 — Aktivační funkce

**Varianty:** sigmoid, tanh, ReLU, prahová (Heaviside)

**Hypotézy (sepsané před spuštěním):**

- **H1a:** Tanh konverguje rychleji než sigmoid (medián epoch nižší
  o ≥ 30 %), protože gradient kolem nuly je 4× silnější
  (tanh'(0) = 1 vs sigmoid'(0) = 0.25).
- **H1b:** ReLU dosáhne vyšší úspěšnosti než sigmoid — méně saturace,
  ale občas „mrtvý neuron" způsobí selhání.
- **H1c:** Prahová funkce nedosáhne konvergence v žádném běhu, protože
  její derivace je nulová a backpropagation nemá co aktualizovat
  ve skryté vrstvě.

## Experiment 2 — Počet skrytých neuronů

**Varianty:** 1, 2, 4, 8

**Hypotézy:**

- **H2a:** Síť s 1 skrytým neuronem NEMŮŽE vyřešit XOR.
  Geometricky: 1 neuron dělí prostor jednou přímkou, XOR vyžaduje dvě.
- **H2b:** Síť s 2 neurony je teoreticky postačující (Minsky-Papert
  1969), prakticky však často selhává kvůli lokálním minimům.
- **H2c:** Sítě se 4 nebo 8 neurony dosáhnou úspěšnosti konvergence
  ≥ 95 % — redundance neuronů poskytuje více cest k řešení.
- **H2d:** Čas trénování poroste s počtem neuronů PODLINEÁRNĚ
  (vektorizace v MATLABu), ale počet epoch do konvergence klesne.

## Experiment 3 — Inicializace vah

**Varianty:** nulová, malá náhodná U(-0.5, 0.5), Xavier, He

**Hypotézy:**

- **H3a:** Nulová inicializace selže ve 100 % případů. Při všech
  vahách = 0 mají všechny skryté neurony stejný gradient → updatují
  se identicky → síť degraduje na 1 neuron (viz H2a, 0 % úspěšnost).
- **H3b:** Xavier vyhraje pro sigmoid (na to byl navržen) — vyšší
  % konvergence a stabilnější medián epoch než ostatní strategie.
- **H3c:** He bude horší než Xavier pro sigmoid — He škáluje pro
  ReLU (větší variance), což pro sigmoid znamená saturaci aktivace.
- **H3d:** Malá náhodná U(-0.5, 0.5) bude fungovat, ale s vyšší
  variancí než Xavier — nemá teoretické škálování podle architektury.

## Experiment 4 — Learning rate

**Varianty:** 0.01, 0.1, 1.0, 3.0 (později přidáno 10.0 jako diagnostika)

**Hypotézy:**

- **H4a:** lr = 0.01 bude velmi pomalé — většina běhů nedojde do
  MSE < 0.01 v rámci 10000 epoch. Gradient je správný, ale kroky
  jsou tak malé, že do max_epoch se nepropracuje k cíli.
- **H4b:** lr = 0.1 je rozumný kompromis — konverguje spolehlivě,
  ale pomaleji než lr = 1.0.
- **H4c:** lr = 1.0 (baseline) je optimální pro tuto úlohu.
- **H4d:** lr = 3.0 povede k divergenci / oscilacím v ≥ 50 % běhů —
  krok je tak velký, že přeskakuje minimum, MSE může vyletět
  do nekonečna.

## Hodnoty, které sledujeme

Pro každou variantu:

- **% konvergence** — kolik z 30 běhů dosáhlo MSE < 0.01
- **% divergence** — kolik běhů selhalo s NaN / Inf v MSE (jen E4)
- **Medián epochy konvergence** — z konvergovaných běhů
- **Std epochy konvergence**
- **Finální MSE** — průměr přes 30 běhů
- **Úspěšnost klasifikace** — kolik ze 4 XOR vzorů síť správně klasifikuje
- **Čas trénování** — pouze samotný algoritmus, `tic / toc`

## Co je předem definovaný „úspěch" experimentu

Experiment je „úspěšný" pokud:

1. Všech 30 běhů doběhne bez technické chyby.
2. Výsledky jsou reprodukovatelné (stejný seed → stejný výsledek).
3. Existuje smysluplná interpretace, ať už hypotéza prošla, či ne.

Vyvrácená hypotéza je **stejně cenná** jako potvrzená.

---

**Datum sepsání:** 17. května 2026, ráno (před spuštěním experimentů)
**Autor:** Mykyta Kotlenko
