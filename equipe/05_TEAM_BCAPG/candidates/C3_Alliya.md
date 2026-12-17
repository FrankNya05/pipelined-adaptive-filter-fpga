# Candidat C3 (Alliya)

Résumé du rapport individuel d'Alliya (13 décembre 2026).

**Idée** : e, μe et w tronqués en Fix25,22 (Truncate, Wrap) ; produits et sommes en pleine précision ; opérateurs en HDL comportemental, ce qui laisse Vivado réaliser les additions du FIR dans la cascade PCIN/PCOUT des DSP48E1 ; registres IOREG/OREG autour de chaque architecture. Retiming à deux cut-sets pris sur D1 : {Af3, Af4, Esub, Ecvt} (+1) et {Mmu, MUcvt, Mu_k} (−1).
**Hypothèses** : une troncature ne coûte aucune logique ; 25 bits correspondent au port A du DSP48E1.
**Bénéfice attendu** : A3 autour de 4 ns.
**Coût / risque** : troncature biaisée, aucune protection contre les débordements (repliement).
**Sources** : Cours 3, 4, 8 ; Parhi ch. 4, 10, 11 ; AMD UG479.
**Mesuré** (jeu d'équipe depuis le 13 décembre) : A1 11.646 ns ; A2 8.590 ns (WNS +1.251) ; A3 3.740 ns, WNS +5.331 ns, 214.2 MHz, 789 / 854 / 10 ; écart A2-A3 nul ; A3 + P2 TRUNC : 310 / 381 / 10, WNS +5.689 ns, SNR_q 36.2 dB.
**Schémas** : C3_A3_FIR_retimed.png, C3_A3_RLA_terms_retimed.png.
**Statut** : non retenu (pas de saturation, SNR_q plus faible en 12 bits) ; HDL comportemental repris en travaux futurs.
**Preuves** : C3_A3_timing_summary.rpt, C3_A3_utilization.rpt, C3_A3_vue_generale.png, C3_A3_FIR_retimed.png (chemin critique), C3_A3_RLA_terms_retimed.png.
