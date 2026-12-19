# Řešení – Optimální cesty převozníka

## Kódování stavů

Stav = (Převozník, Vlk, Koza, Zelí) — L = levý břeh, P = pravý břeh

| Zkratka | Stav | Levý břeh | Pravý břeh |
|---------|------|-----------|------------|
| S0  | (L,L,L,L) | Př, V, K, Z | – |
| S10 | (P,L,P,L) | V, Z | Př, K |
| S5  | (L,P,L,P) | Př, K | V, Z |
| S2  | (L,L,P,L) | Př, V, Z | K |
| S13 | (P,P,L,P) | K | Př, V, Z |
| S1  | (L,L,L,P) | Př, V, K | Z |
| S14 | (P,P,P,L) | Z | Př, V, K |
| S15 | (P,P,P,P) | – | Př, V, K, Z |

---

## Cesta A – vlk přepraven jako první ve 3. kroku

**Posloupnost:** S0 → S10 → S5 → S2 → S1 → S10* → S13 → S15

> *Poznámka: po kroku 4 se vrátíme do stavu ekvivalentního S10 (V+Z vlevo, Př+K vpravo),
> ale tentokrát s kozou vpravo místo vlevo. Přesné stavy jsou níže.

| Krok | Stav před | Akce | Stav po | Popis |
|------|-----------|------|---------|-------|
| 1 | S0: Př V K Z \| – | **Koza →** | S10: V Z \| Př K | Převozník vezme kozu na pravý břeh |
| 2 | S10: V Z \| Př K | **← Sám** | S5: Př K \| V Z | Převozník se vrátí sám (V+Z jsou spolu, ale bezpečně) |
| 3 | S5: Př K \| V Z | **Vlk →** | S2: Př V Z \| K | Převozník vezme vlka na pravý břeh |
| 4 | S2: Př V Z \| K | **← Koza** | S1: Př V K \| Z | Převozník vezme kozu zpět (klíčový krok!) |
| 5 | S1: Př V K \| Z | **Zelí →** | S14: Z \| Př V K | Převozník vezme zelí na pravý břeh |
| 6 | S14: Z \| Př V K | **← Sám** | S13: Př K \| V Z... | Převozník se vrátí sám (V+K jsou spolu vpravo, bezpečně) |
| 7 | S13: K \| Př V Z | **Koza →** | S15: – \| Př V K Z | Převozník vezme kozu – **HOTOVO!** |

---

## Cesta B – zelí přepraveno jako první ve 3. kroku

| Krok | Stav před | Akce | Stav po | Popis |
|------|-----------|------|---------|-------|
| 1 | S0: Př V K Z \| – | **Koza →** | S10: V Z \| Př K | Převozník vezme kozu na pravý břeh |
| 2 | S10: V Z \| Př K | **← Sám** | S5: Př K \| V Z | Převozník se vrátí sám |
| 3 | S5: Př K \| V Z | **Zelí →** | S13: K \| Př V Z | Převozník vezme zelí na pravý břeh |
| 4 | S13: K \| Př V Z | **← Koza** | S14: Z \| Př V K | Převozník vezme kozu zpět (klíčový krok!) |
| 5 | S14: Z \| Př V K | **Vlk →** | S2: Př V Z \| K | Převozník vezme vlka na pravý břeh |
| 6 | S2: Př V Z \| K | **← Sám** | S5*: Př K \| V Z... | Převozník se vrátí sám |
| 7 | – \| Př V K | **Koza →** | S15: – \| Př V K Z | Převozník vezme kozu – **HOTOVO!** |

---

## Proč neexistuje kratší řešení (méně než 7 kroků)?

### Argument 1 – minimální počet přeprav

Celkem je třeba přepravit **3 entity** (V, K, Z) z levého na pravý břeh.
Každý přechod člunem přepraví nejvýše jednu věc. Tedy minimálně **3 jízdy doprava** jsou nutné.

### Argument 2 – nutnost zpáteční jízdy s kozou

Koza musí být přepravena jako **první** (z S0 je to jediná bezpečná akce).  
Po přepravě kozy doprava musí převozník **přijet zpět** (jinak nemůže vzít dalšího).  
Po přepravě vlka nebo zelí doprava musí převozník **vzít kozu zpět**, protože jinak:
- Vlk + koza by zůstaly samy (nebezpečí), NEBO
- Koza + zelí by zůstaly samy (nebezpečí).

Tato **zpáteční jízda s kozou** (krok 4) je nevyhnutelná a přidává **2 extra jízdy**
(jednou zpět s kozou + jednou znovu doprava bez kozy → celkem +2).

### Výpočet minimálního počtu kroků

```
3 jízdy doprava (V, K, Z)
+ 2 zpáteční jízdy bez nákladu (po 1. a po 3. přepravě)
+ 2 speciální jízdy (koza zpět + koza znovu)
= 7 kroků celkem
```

BFS na grafu stavového prostoru potvrzuje: nejkratší cesta z S0 do S15
prochází přesně **7 hranami** a kratší cesta neexistuje.
