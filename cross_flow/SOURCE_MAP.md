# SOURCE_MAP — comparaison HLS / VHDL / Model Composer

Chaque ligne de `data/csv/cross_flow_comparison.csv` renvoie ici. Toutes les valeurs de la table sont relues dans les rapports bruts par `matlab/common/exporter_cross_flow.m` (aucune valeur recopiée à la main).

Méthode commune aux lignes « reproduit » et « projet » : xc7k160tfbg676-3, contrainte 10 ns, synthèse Vivado 2022.2 hors contexte (`-mode out_of_context`), délais d'E/S à 0 ns, F_max = 1 / (10 ns − WNS).

| implementation_id | Labo d'origine | Responsable du résultat | Statut | Rapports bruts | Ce qui a changé par rapport à l'original |
|---|---|---|---|---|---|
| LabA3_S3_original | Lab A3, `fir_lms_a3/solutionS3` | Frank (équipe de labo) | original | `synthesis/historique/LabA3_solutionS3/fir_LMS_csynth.rpt`, `directives_S3.txt` | — (estimation HLS seulement, xc7k160t-ffv676-1, types `int`, adaptation arrêtée après nbTrain échantillons) |
| LabA_HLS_S0_repro | Lab A3, directives de `solution_S0` | Frank | reproduit | `synthesis/LabA_HLS_S0/` (csynth, cosim, rapports Vivado) | code `LMS.cpp` du labo repris dans `hls/fir_lms.cpp` : types `ap_fixed` aux formats P0, somme du FIR en pleine précision, μe quantifié avant la mise à jour ; nbTrain = 2000 ; cible et jeu de données du projet |
| LabA_HLS_S3_repro | Lab A3, directives de `solutionS3` (meilleur throughput au labo) | Frank | reproduit | `synthesis/LabA_HLS_S3/` | mêmes changements que S0 ; directives S3 inchangées (inline, pipeline de `fir_LMS`, partition complète des tableaux) |
| LabB3_original | Lab B3, `B3_Submission` | Frank (équipe de labo) | original | `synthesis/historique/LabB3_B3_Submission/` | — (8 bits Q1.7, μ = 0.125, xc7k160t-ffv676-1, rapport après implémentation avec buffers d'E/S) |
| LabB_VHDL16_repro | Lab B3, même hiérarchie de PE | Frank | reproduit | `synthesis/LabB_VHDL16/`, simulation `data/vhdl/` | `vhdl/rtl/` : données 16 bits (x, d, y en Fix16,14, w en Fix16,13), produits 32 bits, accumulateurs de poids 32 bits, bloc `tronc` paramétré ; μ = 0.25 ; troncature conservée comme au labo |
| MC_A1 | projet | Frank | projet | `synthesis/A1/` | — |
| MC_A3 | projet | Frank | projet | `synthesis/A3/` | — |

## Validation fonctionnelle des reproductions

`data/csv/cross_flow_validation.csv` (même jeu de données, 2000 échantillons, μ = 0.25) :

- HLS S0 et S3 : C-sim et co-simulation RTL (VHDL) réussies ; y identique à MC_A1 au bit près (écart affiché 5·10⁻¹¹ dû uniquement à l'écriture à 10 décimales dans le banc d'essai).
- VHDL 16 bits : simulation xsim ; écart max sur y de 1.4·10⁻⁴ avec MATLAB double et de 6.1·10⁻⁴ avec MC_A1 (troncature et accumulateurs plus larges) ; même convergence (Ge = 3.52 dB).

## Reproduire

1. HLS : `hls/fir_lms.cpp`, `hls/fir_lms_tb.cpp` (banc d'essai appelé avec `dataset.csv` et le fichier de sortie en arguments), solutions S0/S3 avec les directives ci-dessus, puis synthèse OOC du Verilog de `syn/verilog`.
2. VHDL : `vhdl/rtl/*.vhd` + `vhdl/tb/fir_lms_tb.vhd` (génériques `fichier_in`, `fichier_out`), top de synthèse `fir_lms_rtl`.
3. `matlab/common/exporter_cross_flow.m` régénère les trois CSV.
