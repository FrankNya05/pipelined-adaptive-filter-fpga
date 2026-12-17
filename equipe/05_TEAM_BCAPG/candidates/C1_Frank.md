# Candidat C1 (Frank) : architecture officielle

**Idée** : relaxed look-ahead avec LA = 3, six sous-systèmes (FIR, Erreur, Structure_D1, Termes_RLA, Mise_a_jour_poids, Structure_D2_stockage_poids). Chaque signal de la boucle passe par un Convert avec arrondi et saturation. Retiming à deux cut-sets pris sur la structure D1.
**Hypothèses** : μ = 0.25 imposé ; la structure à un terme diverge, d'où LA = 3 ; un format proche de l'entrée garde les opérateurs petits.
**Bénéfice attendu** : chemin critique d'environ 6 ns, sorties identiques à A2 au bit près, boucle protégée contre les débordements.
**Coût / risque** : conversions dans la boucle (plus lentes), un cycle de latence.
**Sources** : Cours 8, Parhi ch. 4 et 10, Long-Ling-Proakis 1989.
**Mesuré** : A3 6.403 ns, WNS +3.054 ns ; A3_FINAL (P2) 6.130 ns, WNS +3.327 ns, 702 LUT / 628 FF / 10 DSP.
**Schémas** : C1_A2_graphe.png, C1_A3_graphe.png.
**Statut** : retenu (architecture officielle).
