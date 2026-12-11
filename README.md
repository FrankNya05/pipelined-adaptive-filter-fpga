# pipelined-adaptive-filter-fpga

Conception et optimisation d'un filtre adaptatif FIR–LMS à 5 coefficients sur FPGA (Kintex-7 xc7k160tfbg676-3), avec Vitis Model Composer 2022.2, Vivado 2022.2 et MATLAB R2021a.

Quatre architectures sont comparées :

| ID | Architecture |
|---|---|
| A0 | FIR à coefficients fixes (référence) |
| A1 | FIR–LMS conventionnel, μ = 0.25 |
| A2 | FIR–LMS avec relaxed look-ahead, D1 = 5, D2 = 3 |
| A3 | A2 après cut-set retiming |

Pour chacune : référence MATLAB, modèle Model Composer, validation sur 2000 échantillons, synthèse et analyse du chemin critique. Le projet couvre aussi l'étude de précision finie (16/14/12 bits) et une comparaison avec des implantations HLS et VHDL.

## Organisation

```
matlab/           références MATLAB et scripts de calcul
model_composer/   modèles A0 à A3
data/             jeu de données et CSV produits
synthesis/        scripts et rapports Vivado
figures/          figures du rapport
report/           rapport
```

Travail réalisé dans le cadre du cours GEI1064 – Conception en VLSI (UQTR, automne 2026).
