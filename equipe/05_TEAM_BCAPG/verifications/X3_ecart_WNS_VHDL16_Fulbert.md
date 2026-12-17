# Vérification : écart de WNS entre les deux reproductions VHDL 16 bits (Frank / Fulbert)

**Valeur trouvée :** écart de 0,864 ns (WNS −8,933 ns pour Frank, −8,069 ns pour Fulbert), dont 0,848 ns de routage estimé et 0,016 ns de logique.

**Méthode :** lecture et comparaison net par net du pire chemin dans
`synthesis/LabB_VHDL16/LabB_VHDL16_timing_paths.rpt` (Frank) et
`FA_LabB3_VHDL16_repro_timing_paths.rpt` (Fulbert), avec un petit script awk qui aligne les 60 nets des deux chemins.

**Constats :**
- Les deux chemins ont la même structure : 59 niveaux (44 CARRY4, 3 DSP48E1, 3 LUT2, 2 LUT4, 3 LUT5, 4 LUT6) et 60 nets.
- Logique : 12,324 ns (Frank) contre 12,308 ns (Fulbert).
- Routage : 6,589 ns contre 5,741 ns. Toute la différence (0,848 ns) vient de quatre nets du FIR, chacun +0,212 ns chez Frank :
  sortie de l'additionneur de PE2 (`U_ADD/O[0]`, 0,529 contre 0,317 ns), sa logique de signe (0,474 contre 0,262 ns),
  la sortie du multiplieur de PE4 (0,488 contre 0,276 ns) et la sortie de l'additionneur de PE4 (0,474 contre 0,262 ns).
- Ce sont des délais estimés sans placement (nets « unplaced ») ; les deux designs donnent la même sortie au bit près
  (E_max = 1,3615e-4 avec MATLAB pour les deux).

**Statut : PASS.** L'écart est expliqué par l'estimation du routage de quatre nets, pas par une différence d'architecture.
Il n'a pas été vérifié après placement-routage.
