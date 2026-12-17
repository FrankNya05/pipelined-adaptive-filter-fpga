# Fichiers des vérifications croisées

Les numéros suivent team_cross_checks.csv. Les scripts d'Alliya portent une numérotation provisoire (X1 et X4) dans leur en-tête.

| Vérification | Fichier | Vérificateur |
|---|---|---|
| X3 (écart de WNS entre les deux VHDL 16 bits) | X3_ecart_WNS_VHDL16_Fulbert.md, X3_VHDL16_critical_path_breakdown_Fulbert.csv | Fulbert |
| X7 (équivalence A2-A3) | X7_equivalence_A2_A3_Alliya.m (en-tête « X1 ») | Alliya |
| X10 (SNR_q de P2, modèle au bit près indépendant) | X10_SNRq_P2_Alliya.m (en-tête « X4 ») | Alliya |
| X11 (économie) | X11_estimation_Frank_* : estimation de Frank, qui vérifie celle de Fulbert (07_ECONOMICS_RESEARCH) | Frank |

Les scripts .m se lancent à la racine du dépôt GitHub (ils lisent data/csv/).
