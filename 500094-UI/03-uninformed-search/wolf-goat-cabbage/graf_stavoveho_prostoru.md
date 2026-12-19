# Graf stavového prostoru – Převozník, vlk, koza a zelí

## Legenda

- 🟢 **Zelené** uzly = platné stavy (Př+V+K+Z jsou v bezpečí)
- 🔴 **Červené** uzly = neplatné stavy (někdo bude sežrán)
- ⭐ **S0** = startovní stav (zvýrazněn zlatě)
- 🏁 **S15** = cílový stav (zvýrazněn zlatě)
- `<-->` = obousměrná hrana (převoz tam i zpět)
- `-->` = jednosměrná hrana do neplatného stavu (slepá ulička)
- Popisky hran = co převozník vezme s sebou

---

## Mermaid diagram

```mermaid
flowchart TD
    %% ── Uzly ─────────────────────────────────────────────────────────────
    S0["S0\nPř V K Z | –"]
    S1["S1\nPř V K | Z"]
    S2["S2\nPř V Z | K"]
    S5["S5\nPř K | V Z"]
    S10["S10\nV Z | Př K"]
    S13["S13\nK | Př V Z"]
    S14["S14\nZ | Př V K"]
    S15["S15\n– | Př V K Z"]

    S3["S3\nPř V | K Z ❌"]
    S4["S4\nPř K Z | V ❌"]
    S6["S6\nPř Z | V K ❌"]
    S7["S7\nPř | V K Z ❌"]
    S9["S9\nV K | Př Z ❌"]
    S11["S11\nV | Př K Z ❌"]
    S12["S12\nK Z | Př V ❌"]

    %% ── Barvy uzlů ───────────────────────────────────────────────────────
    style S0  fill:#FFD700,stroke:#333,color:#000
    style S15 fill:#FFD700,stroke:#333,color:#000
    style S1  fill:#4CAF50,stroke:#333,color:#fff
    style S2  fill:#4CAF50,stroke:#333,color:#fff
    style S5  fill:#4CAF50,stroke:#333,color:#fff
    style S10 fill:#4CAF50,stroke:#333,color:#fff
    style S13 fill:#4CAF50,stroke:#333,color:#fff
    style S14 fill:#4CAF50,stroke:#333,color:#fff

    style S3  fill:#e53935,stroke:#333,color:#fff
    style S4  fill:#e53935,stroke:#333,color:#fff
    style S6  fill:#e53935,stroke:#333,color:#fff
    style S7  fill:#e53935,stroke:#333,color:#fff
    style S9  fill:#e53935,stroke:#333,color:#fff
    style S11 fill:#e53935,stroke:#333,color:#fff
    style S12 fill:#e53935,stroke:#333,color:#fff

    %% ── Hrany z S0 (všichni vlevo, převozník jede vpravo) ───────────────
    S0 -->|"Sám → NEPLATNÉ"| S7
    S0 -->|"Vlk → NEPLATNÉ"| S9
    S0 <-->|"Koza"| S10
    S0 -->|"Zelí → NEPLATNÉ"| S11

    %% ── Hrany z S10 (V Z vlevo | Př K vpravo) ───────────────────────────
    S10 <-->|"Koza"| S0
    S10 <-->|"Sám"| S5
    S10 -->|"Vlk → NEPLATNÉ"| S12
    S10 -->|"Zelí → NEPLATNÉ"| S4

    %% ── Hrany z S5 (Př K | V Z vpravo) ─────────────────────────────────
    S5 <-->|"Sám"| S10
    S5 <-->|"Koza"| S15
    S5 <-->|"Vlk"| S2
    S5 <-->|"Zelí"| S13

    %% ── Hrany z S2 (Př V Z | K vpravo) ─────────────────────────────────
    S2 <-->|"Vlk"| S5
    S2 <-->|"Zelí"| S1
    S2 -->|"Sám → NEPLATNÉ"| S6
    S2 -->|"Koza → NEPLATNÉ"| S3

    %% ── Hrany z S13 (K | Př V Z vpravo) ────────────────────────────────
    S13 <-->|"Zelí"| S5
    S13 <-->|"Sám"| S14
    S13 -->|"Vlk → NEPLATNÉ"| S3
    S13 -->|"Koza → NEPLATNÉ"| S6

    %% ── Hrany z S1 (Př V K | Z vpravo) ─────────────────────────────────
    S1 <-->|"Zelí"| S2
    S1 -->|"Sám → NEPLATNÉ"| S4
    S1 -->|"Vlk → NEPLATNÉ"| S6
    S1 -->|"Koza → NEPLATNÉ"| S7

    %% ── Hrany z S14 (Z | Př V K vpravo) ────────────────────────────────
    S14 <-->|"Sám"| S13
    S14 <-->|"Koza"| S15
    S14 -->|"Vlk → NEPLATNÉ"| S4
    S14 -->|"Zelí → NEPLATNÉ"| S7

    %% ── Hrany z S15 (cíl) ───────────────────────────────────────────────
    S15 <-->|"Koza"| S5
    S15 <-->|"Koza"| S14
```

---

## Struktura grafu – přehled platných přechodů

| Z → Do | Akce | Poznámka |
|--------|------|----------|
| S0 ↔ S10 | Koza | Jediná bezpečná akce z S0 |
| S10 ↔ S5 | Sám | Převozník se vrátí sám |
| S5 ↔ S2  | Vlk | Vezme vlka na pravý břeh |
| S5 ↔ S13 | Zelí | Alternativa – vezme zelí |
| S2 ↔ S1  | Zelí | Vezme zpět zelí |
| S13 ↔ S14| Sám | Vrátí se sám |
| S5 ↔ S15 | Koza | Finální přeprava kozy |
| S14 ↔ S15| Koza | Finální přeprava kozy (cesta B) |
