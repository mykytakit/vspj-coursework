# Tabulka stavů – Převozník, vlk, koza a zelí

## Kódování

Každá entita může být na **L**evém nebo **P**ravém břehu.  
Stav = (Převozník, Vlk, Koza, Zelí)

### Pravidla platnosti

Stav je **neplatný**, pokud bez dozoru převozníka zůstanou spolu:
- **Vlk + Koza** na stejném břehu (vlk sežere kozu), NEBO
- **Koza + Zelí** na stejném břehu (koza sežere zelí)

---

## Tabulka všech 16 stavů

| Stav | Př | V | K | Z | Levý břeh   | Pravý břeh  | Platný? | Poznámka |
|------|----|---|---|---|-------------|-------------|---------|----------|
| S0   | L  | L | L | L | Př, V, K, Z | –           | ✅ ANO  | START – všichni vlevo |
| S1   | L  | L | L | P | Př, V, K    | Z           | ✅ ANO  | Zelí samo vpravo – bezpečné |
| S2   | L  | L | P | L | Př, V, Z    | K           | ✅ ANO  | Koza sama vpravo – bezpečné |
| S3   | L  | L | P | P | Př, V       | K, Z        | ❌ NE   | K+Z vpravo bez dozoru → koza sežere zelí |
| S4   | L  | P | L | L | Př, K, Z    | V           | ❌ NE   | K+Z vlevo bez dozoru → koza sežere zelí |
| S5   | L  | P | L | P | Př, K       | V, Z        | ✅ ANO  | V+Z vpravo – vlk zelí nesežere |
| S6   | L  | P | P | L | Př, Z       | V, K        | ❌ NE   | V+K vpravo bez dozoru → vlk sežere kozu |
| S7   | L  | P | P | P | Př          | V, K, Z     | ❌ NE   | V+K vpravo bez dozoru → vlk sežere kozu |
| S8   | P  | L | L | L | V, K, Z     | Př          | ❌ NE   | V+K+Z vlevo bez dozoru (V+K i K+Z) |
| S9   | P  | L | L | P | V, K        | Př, Z       | ❌ NE   | V+K vlevo bez dozoru → vlk sežere kozu |
| S10  | P  | L | P | L | V, Z        | Př, K       | ✅ ANO  | V+Z vlevo – vlk zelí nesežere |
| S11  | P  | L | P | P | V           | Př, K, Z    | ❌ NE   | K+Z vpravo bez dozoru → koza sežere zelí |
| S12  | P  | P | L | L | K, Z        | Př, V       | ❌ NE   | K+Z vlevo bez dozoru → koza sežere zelí |
| S13  | P  | P | L | P | K           | Př, V, Z    | ✅ ANO  | Koza sama vlevo – bezpečné |
| S14  | P  | P | P | L | Z           | Př, V, K    | ✅ ANO  | Zelí samo vlevo – bezpečné |
| S15  | P  | P | P | P | –           | Př, V, K, Z | ✅ ANO  | CÍL – všichni vpravo |

---

## Výsledek

**Platné stavy (10):** S0, S1, S2, S5, S10, S13, S14, S15 + S2 a S5 jsou symetrické k S13 a S14  
Přesně: S0, S1, S2, S5, S10, S13, S14, S15

**Neplatné stavy (6):** S3, S4, S6, S7, S8, S9, S11, S12

> Poznámka: Stav S8 není dosažitelný žádnou platnou cestou z S0 (převozník by musel opustit všechny tři entity).
