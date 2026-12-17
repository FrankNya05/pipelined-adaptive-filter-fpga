# Compréhension partagée – Dao Alliya Nadatt (DAAN)

1. **Principale limite de A1** : Une boucle à un seul registre ; dans C3, Vivado montre la boucle entière comme pire chemin (11.646 ns) et T∞ ≈ 11.64 ns.
2. **Ce qui change de A1 à A2** : Le relaxed look-ahead change l'algorithme pour mettre 8 registres dans la boucle d'erreur ; T∞ de 11.64 à 1.72 ns ; +3 % de MSE_ss.
3. **Ce qui change de A2 à A3** : Le retiming déplace deux registres de D1 sans changer l'algorithme ; écart nul ; +1 cycle ; 8.590 à 3.740 ns.
4. **Résultat qui soutient le plus la recommandation** : Écart A2-A3 nul et passage de WNS = -1.938 ns (A1) à +5.331 ns (A3).
5. **Apport de ma contribution à la décision finale** : La mesure du rôle des formats et de l'implantation des opérateurs : sans conversion avec arrondi dans la boucle et avec la cascade DSP48E1, A3 descend à 3.74 ns.

Réponses reprises du rapport individuel du membre.
