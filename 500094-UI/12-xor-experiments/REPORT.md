# Neuronové sítě pro XOR — experimentální analýza vlivu architektonických a tréninkových voleb

## 1. Výchozí stav

Projekt navazuje na mou dřívější úlohu (neuronové sítě a perceptron),
ve které byla vytvořena dvouvrstvá síť 2-2-1 pro výpočet logické
funkce XOR s ručně implementovaným zpětným šířením chyby
(backpropagation). Baseline projektu vychází z této původní implementace,
ale je rozšířena o **parametrizaci aktivační funkce, inicializace vah,
počtu skrytých neuronů a learning rate**, aby bylo možné systematicky
zkoumat vliv těchto faktorů.

## 2. Výzkumná otázka

> Které architektonické a tréninkové volby (aktivační funkce, počet
> skrytých neuronů, inicializace vah, learning rate) jsou **nutné**
> a **postačující** pro spolehlivé řešení XOR neuronovou sítí 2-H-1,
> a jak velký rozptyl má každý faktor přes 30 náhodných inicializací?

Otázka je konkrétní (cílí na konkrétní úlohu a konkrétní hyperparametry),
testovatelná (každý faktor lze izolovaně měnit při zachování ostatních)
a opírá se o standardní benchmark (XOR, kanonická úloha neuronových sítí).

## 3. Baseline

**Konfigurace baseline:**

| Parametr | Hodnota |
|---|---|
| Architektura | 2-2-1 (2 vstupy, 2 skryté neurony, 1 výstup) |
| Aktivace skryté i výstupní vrstvy | sigmoid |
| Inicializace vah | Xavier (Glorot) |
| Learning rate | 1.0 |
| Maximální počet epoch | 10000 |
| Cílová chyba MSE | 0.01 |
| Trénovací režim | full-batch (4 vzory najednou) |
| Počet běhů | 30 (různé seedy 1–30) |

**Naměřené hodnoty (MATLAB R2024a, 30 běhů):**

| Metrika | Hodnota |
|---|---|
| Konvergence | 23 / 30 (76.7 %) |
| Medián epochy konvergence | 2581 |
| Std epochy konvergence | 1562 |
| Finální MSE (průměr) | 0.0383 ± 0.0527 |
| Úspěšnost klasifikace | 3.57 / 4 |
| Čas trénování | 0.024 ± 0.028 s |

Baseline slouží jako **referenční bod** pro všechny experimenty.
Hodnota 76.7 % konvergence není 100 %, což je z hlediska experimentu
příznivé — experimenty mají co zlepšit i co zhoršit, výsledky budou
informativní oběma směry.

## 4. Experimenty

Všechny experimenty používají stejnou trénovací smyčku
(`trenuj_sit.m`), liší se pouze parametry. Tím je zaručené férové
srovnání. Pro každou variantu provádíme **30 nezávislých běhů**
s různými seedy.

**Pevné parametry napříč experimenty (pokud experiment nemění):**
sigmoid, Xavier, 2-2-1, lr = 1.0, max 10000 epoch, MSE < 0.01.

### Experiment 1 — Aktivační funkce

**Hypotézy** (sepsané v `PLAN.md` *před* spuštěním):

- **H1a:** Tanh konverguje rychleji než sigmoid (medián epoch nižší o ≥ 30 %).
- **H1b:** ReLU dosáhne vyšší úspěšnosti než sigmoid (méně saturace).
- **H1c:** Prahová funkce nedosáhne konvergence v žádném běhu (derivace = 0).

**Provedení:** 30 běhů × 4 aktivace (sigmoid, tanh, ReLU, prahová).
Výstupní vrstva ponechána sigmoidní u všech variant (porovnáváme
jen skrytou vrstvu). Seed = 1–30, reset před každým během.

**Výsledky:**

| Aktivace | % konv. | Medián epoch | MSE | Úspěšnost |
|---|---|---|---|---|
| sigmoid | 76.7 % | 2581 | 0.0384 | 3.57 / 4 |
| tanh | 63.3 % | **569** | 0.0522 | 3.27 / 4 |
| ReLU | 23.3 % | 338 | 0.1454 | 2.87 / 4 |
| prahová | **0 %** | — | 0.1765 | 2.73 / 4 |

Detailní výstup viz `vysledky/grafy/e1_konvergence.png` (křivky)
a `vysledky/grafy/e1_boxplot.png` (rozptyl epoch).

**Závěr E1:**

- ✅ **H1a POTVRZENO.** Tanh konverguje s mediánem 569 epoch oproti
  sigmoid 2581 epoch — **4.5× rychleji** (vs. předpoklad ≥ 30 %).
- ❌ **H1b VYVRÁCENO.** ReLU konverguje pouze ve 23.3 % případů
  (sigmoid 76.7 %). Důvod: na malé síti 2-2-1 stačí jeden „mrtvý"
  neuron (záporné výstupy pro všechny 4 vzory → gradient = 0),
  a síť degraduje na 1-neuronovou — XOR se pak nedá řešit (viz E2).
  ReLU funguje až s redundancí (více neuronů, kde si pár mrtvých
  můžeme dovolit).
- ✅ **H1c POTVRZENO.** 0 / 30 běhů. Backprop fundamentálně nemůže
  fungovat — derivace prahové funkce je nulová, takže váhy skryté
  vrstvy se nepřepisují. Pomalý pokles MSE pochází jen z výstupní
  sigmoidní vrstvy, která se učí, ale skrytá vrstva je „zamrzlá".

### Experiment 2 — Počet skrytých neuronů

**Hypotézy:**

- **H2a:** 1 skrytý neuron NEMŮŽE vyřešit XOR (geometrická nutnost dvou hraničních přímek).
- **H2b:** 2 neurony teoreticky stačí (Minsky-Papert), prakticky často selhává.
- **H2c:** 4 a více neuronů dosáhne ≥ 95 % konvergence (redundance).
- **H2d:** Čas poroste podlineárně s počtem neuronů.

**Provedení:** 30 běhů × 4 velikosti skryté vrstvy (1, 2, 4, 8 neuronů).
Sigmoid, Xavier, lr = 1.0.

**Výsledky:**

| Architektura | % konv. | Medián epoch | MSE | Úspěšnost |
|---|---|---|---|---|
| 2-1-1 | **0 %** | — | 0.1733 | 2.93 / 4 |
| 2-2-1 | 76.7 % | 2581 | 0.0384 | 3.57 / 4 |
| 2-4-1 | **100 %** | 2236 | 0.0100 | **4.00 / 4** |
| 2-8-1 | **100 %** | 2228 | 0.0100 | **4.00 / 4** |

Detailní výstup viz `vysledky/grafy/e2_uspesnost.png` (bar chart),
`vysledky/grafy/e2_epochy.png` (rozptyl) a `vysledky/grafy/e2_cas.png`
(skalování času).

**Závěr E2:**

- ✅ **H2a POTVRZENO.** 0 / 30 konvergencí. Síť 2-1-1 dosáhla maximální
  úspěšnosti 2.93 / 4 — tedy lépe než náhoda (2 / 4), ale méně než plné
  řešení (4 / 4). Geometricky vysvětlitelné: 1 sigmoid neuron může
  spočítat funkci typu AND nebo OR, ale ne XOR.
- ✅ **H2b POTVRZENO.** 2-2-1 funguje, ale s 23 % selhání kvůli lokálním
  minimům.
- ✅ **H2c POTVRZENO.** 2-4-1 i 2-8-1 dosahují 100 % konvergence.
- ⚠️ **H2d ČÁSTEČNĚ — opačný směr.** Čas trénování naopak **klesá**
  s velikostí sítě, protože větší sítě konvergují spolehlivěji
  a neběží do max_epoch. Měříme čas do konvergence, ne čas pevně
  daného počtu epoch. Tento výsledek je v kontextu měření logický
  a poučný.

**Klíčové zjištění E2:** 4 neurony jsou „sweet spot" — 100 %
úspěšnost při nejkratším čase. 8 neuronů nepřináší zlepšení
(přeparametrizace pro 4-bodový dataset XOR).

### Experiment 3 — Inicializace vah

**Hypotézy:**

- **H3a:** Nulová inicializace selže ve 100 % (symetrie všech neuronů).
- **H3b:** Xavier vyhraje pro sigmoid (na to byl navržen).
- **H3c:** He bude horší než Xavier pro sigmoid (He cílí na ReLU).
- **H3d:** U(-0.5, 0.5) bude fungovat s vyšší variancí než Xavier.

**Provedení:** 30 běhů × 4 strategie (nulová, U(-0.5, 0.5), Xavier, He).
Architektura 2-2-1, sigmoid, lr = 1.0.

**Výsledky:**

| Strategie | % konv. | Medián epoch | MSE | Úspěšnost |
|---|---|---|---|---|
| nulová | **0 %** | — | **0.2500** | 2.00 / 4 |
| U(-0.5, 0.5) | **86.7 %** | 4410 | 0.0247 | 3.83 / 4 |
| Xavier | 76.7 % | **2581** | 0.0384 | 3.57 / 4 |
| He | 76.7 % | 2510 | 0.0384 | 3.57 / 4 |

Detailní výstup viz `vysledky/grafy/e3_uspesnost.png` (bar chart)
a `vysledky/grafy/e3_konvergence.png` (křivky).

**Závěr E3:**

- ✅ **H3a POTVRZENO.** 0 / 30 konvergencí, MSE přesně **0.2500**
  ve všech 30 bězích — to je deterministické zaseknutí. Vysvětlení:
  při všech vahách = 0 jsou gradienty pro oba skryté neurony
  identické, takže se updatují stejně, síť reálně používá jediný
  neuron, a XOR pak nelze vyřešit (viz H2a).
- ⚠️ **H3b ČÁSTEČNĚ POTVRZENO.** Xavier je 2. nejlepší v procentech
  konvergence (76.7 % vs. U(-0.5, 0.5) s 86.7 %), ale **nejlepší
  v rychlosti** (medián 2581 vs. 4410 epoch — 1.7× rychlejší).
  Záleží, jak měříme „nejlepší": pravděpodobnost úspěchu nebo rychlost.
- ❌ **H3c VYVRÁCENO.** He dosáhl stejné úspěšnosti jako Xavier
  (76.7 %, medián epochy 2510 vs. 2581 — prakticky shodné).
  Teoretická výhoda Xavieru pro sigmoid se na tak malé síti (2 neurony)
  empiricky nevyznívá. To je důležitý insight: rozdíly mezi
  inicializačními strategiemi se projevují až **na hlubších sítích**.
- ✅ **H3d POTVRZENO.** U(-0.5, 0.5) má nejvyšší procento konvergence,
  ale s **velkým rozptylem** (medián 4410 epoch s std 1455 — pomalejší
  konvergence kvůli nekalibrovanému rozsahu).

### Experiment 4 — Learning rate

**Hypotézy:**

- **H4a:** lr = 0.01 nestihne konvergovat v 10000 epoch.
- **H4b:** lr = 0.1 funguje, ale pomaleji než 1.0.
- **H4c:** lr = 1.0 je optimální pro tuto úlohu.
- **H4d:** lr = 3.0 povede k divergenci v ≥ 50 % běhů.

**Poznámka:** Po prvním běhu, kde lr = 3.0 nedivergovalo, byla
přidána diagnostická hodnota lr = 10.0 pro nalezení skutečné
hranice divergence.

**Provedení:** 30 běhů × 5 hodnot lr (0.01, 0.1, 1.0, 3.0, 10.0).
Architektura 2-2-1, sigmoid, Xavier. Sledujeme zvlášť % divergence
(MSE → NaN / Inf).

**Výsledky:**

| lr | % konv. | % div. | Medián epoch | MSE | Úspěšnost |
|---|---|---|---|---|---|
| 0.01 | **0 %** | 0 % | — | 0.2484 | 2.07 / 4 |
| 0.10 | **0 %** | 0 % | — | 0.2055 | 2.77 / 4 |
| 1.00 | 76.7 % | 0 % | 2581 | 0.0384 | 3.57 / 4 |
| 3.00 | 80.0 % | 0 % | 876 | 0.0330 | 3.60 / 4 |
| 10.00 | **80.0 %** | **0 %** | **265** | 0.0330 | 3.60 / 4 |

Detailní výstup viz `vysledky/grafy/e4_uspesnost.png` (bar chart
konv. + div.) a `vysledky/grafy/e4_konvergence.png` (křivky pres lr).

**Závěr E4:**

- ✅ **H4a POTVRZENO.** lr = 0.01 zkonvergovalo v 0 / 30 případů.
  Síť pomalu klesá z MSE 0.25 na 0.248 — kroky jsou tak malé, že
  do 10000 epoch nedosáhne cíle.
- ❌ **H4b VYVRÁCENO (silně).** lr = 0.1 také 0 / 30 konvergencí!
  Z konvergenčních křivek je vidět, že MSE pomalu klesá k ~0.10,
  ale na cíl 0.01 nestačí v daném časovém okně.
- ⚠️ **H4c ČÁSTEČNĚ.** lr = 1.0 konverguje, ale je **10× pomalejší**
  než lr = 10.0 (medián 2581 vs. 265 epoch).
- ❌ **H4d VYVRÁCENO (nečekaně).** lr = 3.0 ani lr = 10.0 nedivergovalo
  v žádném běhu. Naopak konverguje rychleji a úspěšněji než baseline.
  **Vysvětlení:** sigmoid silně saturuje (gradient → 0 daleko od nuly),
  takže `lr × gradient` zůstává omezený. XOR má malé okolí optima, do
  kterého i velký krok „spadne". S ReLU (která nesaturuje) by lr = 10.0
  pravděpodobně divergovalo okamžitě.

**Klíčové zjištění E4:** Pro tuto specifickou kombinaci
(sigmoid + 2-2-1 + XOR) je „intuice malý lr = bezpečný" **chybná**.
Síť potřebuje velký krok, aby unikla z plochých oblastí sigmoid funkce.
Optimální lr je v rozmezí 3–10.

## 5. Souhrnné srovnání

Hlavní souhrnný graf: `vysledky/grafy/srovnani_hlavni.png`
Souhrnná tabulka: `vysledky/tabulky/srovnani_vsech.txt`

Pro každý experiment porovnáváme nejhorší a nejlepší variantu:

| Experiment | Nejhorší | Nejlepší | Δ |
|---|---|---|---|
| E1 aktivace | prahová (0 %) | sigmoid (76.7 %) | +76.7 |
| E2 architektura | 2-1-1 (0 %) | 2-4-1 i 2-8-1 (100 %) | +100 |
| E3 inicializace | nulová (0 %) | U(-0.5, 0.5) (86.7 %) | +86.7 |
| E4 learning rate | lr = 0.01, 0.10 (0 %) | lr = 3.0 a 10.0 (80 %) | +80 |

**Nejlepší celková konfigurace nalezená v projektu** (kombinace
nejlepších voleb ze všech experimentů):

> **2-4-1, sigmoid, Xavier, lr = 10.0**
>
> Očekávaná konvergence: ~100 % (díky 4 neuronům z E2),
> ultra rychlá (díky lr = 10 z E4),
> bez rizika divergence (sigmoid saturuje).

**Cena za nejlepší konfiguraci:** Žádná. Větší síť (4 neurony)
i větší learning rate (10.0) nemají vyšší cenu — paradoxně **šetří**
čas trénování. Pro úlohu XOR + sigmoid je tedy „dražší"
hyperparametrová volba zároveň lepší.

## 6. Závěry

**Co fungovalo:**

- Vektorizovaný backpropagation v MATLABu — celý experiment
  s 30 × 4 = 120 běhy doběhl za sekundy.
- Pre-registrace hypotéz v `PLAN.md` — držela mě v kritickém
  myšlení a zabránila „domyšlení po faktu".
- Rozdělení projektu na jádro (`trenuj_sit.m`) a tenké
  experimentální skripty — kód stručný, srovnání férové.

**Co nefungovalo:**

- 5 ze 13 hypotéz bylo vyvráceno. Většina vyvrácení byla poučná:
  H1b (ReLU horší pro malou síť), H2d (čas klesá s velikostí
  sítě), H3c (Xavier vs. He neutrální na malé síti), H4b a H4d
  (sigmoid + XOR snáší velký lr).
- Initial návrh měl prahovou funkci dělat jen 30 × 100 epoch
  s early-stop — early-stop logika s detekcí stagnace fungovala
  až po opravě (porovnání MSE z minulých 100 epoch, ne z předchozí
  epochy).

**Co mě překvapilo:**

- **Sigmoid + lr = 10.0 nediverguje** — naprosto opačně, než říká
  „klasická poučka" o malých learning rate. Sigmoid saturace
  v podstatě dělá self-regulating learning rate.
- **Nulová inicializace dává přesně MSE = 0.25** ve všech 30 bězích
  s rozptylem 0.0000. To je krásný empirický důkaz symetrie —
  síť je deterministicky uvězněna v sedlovém bodě.
- **Xavier a He v této úloze nerozlišitelné** (76.7 % vs. 76.7 %,
  medián 2581 vs. 2510). Teoretické rozdíly se projevují
  až na hlubších sítích.

**Co bych zkusil příště:**

- **Adam optimizer vs. plain SGD** — Adam adaptuje learning rate
  per parameter, mělo by řešit problém H4b (pomalý plain SGD
  pro malé lr).
- **Mini-batch vs. full-batch** — XOR má jen 4 vzory, takže to nemá
  smysl, ale pro větší úlohy by se hodilo.
- **Větší dataset (MNIST)** — abychom viděli, jestli závěry o
  saturaci sigmoidu a o tom, že He = Xavier, platí i tam (čekám,
  že tam už ne).
- **Decision boundary plot** — vizuální mapa, kterou prostorovou
  hranici se síť naučila (lze udělat snadno, scatter všech bodů
  v jednotkové čtverci přes 100×100 mřížku).

## 7. Použité nástroje

- **MATLAB R2024a** (testováno také v GNU Octave 8.4.0 pro
  cross-platform validaci — výsledky shodné v trendech, drobné
  numerické rozdíly v `randn()` při stejném seedu).
- **Knihovny:** pouze základní MATLAB (`bar`, `subplot`, `saveas`,
  `quantile`, `randn`, `rng`). Žádné toolboxy.
- **LLM (Anthropic Claude):** Použit k diskusi struktury projektu,
  generování baseline kódu (s následnou kontrolou a manuálními
  úpravami), a k formulaci pre-registrovaných hypotéz.
- **Zdroje:**
  - Glorot, X.; Bengio, Y. (2010): *Understanding the difficulty
    of training deep feedforward neural networks*. AISTATS.
  - He, K. et al. (2015): *Delving Deep into Rectifiers:
    Surpassing Human-Level Performance on ImageNet Classification*.
  - Minsky, M.; Papert, S. (1969): *Perceptrons*. MIT Press.
    (Důkaz nemožnosti řešit XOR jedním perceptronem.)
  - Goodfellow, I.; Bengio, Y.; Courville, A. (2016): *Deep Learning*.
    MIT Press. (Kapitola o aktivačních funkcích a inicializaci.)

## 8. Struktura projektu

```
xor-experimenty/
├── kod/
│   ├── baseline.m                       % referenční řešení (2-2-1, sigmoid, Xavier, lr=1)
│   ├── trenuj_sit.m                     % UNIVERZÁLNÍ trénink (parametrizovaný)
│   ├── experiment_01_aktivace.m         % E1: sigmoid / tanh / ReLU / prahová
│   ├── experiment_02_architektura.m     % E2: 1 / 2 / 4 / 8 skrytých neuronů
│   ├── experiment_03_inicializace.m     % E3: nulová / U(-0.5,0.5) / Xavier / He
│   ├── experiment_04_learning_rate.m    % E4: lr 0.01 / 0.1 / 1.0 / 3.0 / 10.0
│   ├── srovnani_vsech.m                 % HLAVNÍ graf + souhrnná tabulka
│   └── pomocne_funkce/
│       ├── aktivace.m                   % handle na funkci + derivaci
│       └── inicializuj_vahy.m           % 4 strategie inicializace
├── vysledky/
│   ├── baseline.mat
│   ├── e1_aktivace.mat
│   ├── e2_architektura.mat
│   ├── e3_inicializace.mat
│   ├── e4_learning_rate.mat
│   ├── grafy/
│   │   ├── baseline_konvergence.png
│   │   ├── e1_konvergence.png           % 4 sub-grafy (1 na aktivaci)
│   │   ├── e1_boxplot.png               % rozptyl epoch
│   │   ├── e2_uspesnost.png             % bar chart konvergence
│   │   ├── e2_epochy.png                % boxplot epoch
│   │   ├── e2_cas.png                   % čas trénování vs. velikost
│   │   ├── e3_uspesnost.png             % bar chart konvergence
│   │   ├── e3_konvergence.png           % 4 sub-grafy
│   │   ├── e4_uspesnost.png             % konv. + div.
│   │   ├── e4_konvergence.png           % 5 sub-grafů
│   │   ├── srovnani_hlavni.png          % HLAVNÍ graf projektu
│   │   └── srovnani_nej.png             % nejhorší vs. nejlepší
│   └── tabulky/
│       ├── e1_souhrn.txt
│       ├── e2_souhrn.txt
│       ├── e3_souhrn.txt
│       ├── e4_souhrn.txt
│       └── srovnani_vsech.txt           % HLAVNÍ tabulka projektu
├── prezentace/
│   └── prezentace.pdf
├── README.md                            % stručný přehled (EN)
├── REPORT.md                            % tento soubor
└── PLAN.md                              % pre-registrace hypotéz

## 9. Jak spustit

V MATLABu (nebo Octave 8+) přejdi do složky `kod/`:

```matlab
cd kod
baseline                                 % ~30–60 s
experiment_01_aktivace                   % ~1 min
experiment_02_architektura               % ~1 min
experiment_03_inicializace               % ~1 min
experiment_04_learning_rate              % ~1 min
srovnani_vsech                           % ~1 s (vyžaduje předchozí 5 skriptů)
```

Reprodukovatelnost zajištěna `rng(seed)` na začátku každého
trénovacího běhu (`trenuj_sit.m`). Při shodném seedu jsou výsledky
identické v MATLABu a téměř identické v Octave (drobné rozdíly
v `randn` algoritmu).
