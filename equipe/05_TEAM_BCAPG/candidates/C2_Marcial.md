# Candidat C2 (Marcial)

Résumé du rapport individuel de Marcial (13 décembre 2026).

**Idée** : pleine précision dans toute la boucle, une seule quantification au registre des poids (Fix16,14, arrondi, saturation) ; μ = 2^-2 réalisé par un Reinterpret (aucune logique). Retiming R2 à trois cut-sets : FIR coupé après A1 (avec registres d'équilibrage sur M2, M3, M4 et d), registre en sortie de chaque multiplieur de gradient U_k, registre entre l'addition S_k et la quantification C_k pris sur la structure D2.
**Hypothèses** : le gradient varie peu sur D1 = 5 échantillons ; μ‖x‖² assez petit pour la relaxation de produit ; conçu sur le jeu des laboratoires (bruit ~1e-10), puis rejoué sur le jeu d'équipe.
**Méthode** : prédicteur du chemin critique (graphe de 82 arêtes, délais mesurés) ; R2 prédit à 4.676 ns, mesuré à 4.676 ns.
**Bénéfice attendu** : cinq étages équilibrés entre 2.3 et 4.0 ns.
**Coût / risque** : +520 FF, 2 DSP par multiplieur de gradient (e sur 37 bits), registres d'E/S qui ajoutent 2 cycles de latence mesurée.
**Sources** : Cours 8, Shanbhag et Parhi 1993, Parhi ch. 2, 4 et 10.
**Mesuré** : A1 15.326 ns ; A2 9.965 ns (WNS +0.015) ; A3 4.676 ns, WNS +5.258 ns, 210.9 MHz, 1130 / 1724 / 15 ; écart A2-A3 nul.
**Convergence sur le jeu d'équipe** (référence au bit près, C2_convergence_dataset_equipe.csv) : MSE_ss 0.02043 pour A1 et 0.02103 pour A2 = A3 (G_e 3.52 et 3.81 dB), comme C1.
**Preuves** : C2_A3_timing_summary.rpt, C2_A3_utilization.rpt, C2_boucle_A2_A3.png et C2_A3_retiming_avant_apres.png (boucle avant et après retiming), C2_A3_timing_analyzer.png.
**Statut** : non retenu (conçu hors du contrat commun, latence d'E/S) ; coupe S|C reprise en travaux futurs.
