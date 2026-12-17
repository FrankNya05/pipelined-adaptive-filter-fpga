# Compréhension partagée – Frank Armand Nya Yatat (FANY)

1. **Principale limite de A1** : Sa boucle d'erreur w → y → e → Δw → w ne contient qu'un registre ; borne d'itération de 17.65 ns, donc aucune transformation qui garde le LMS exact ne peut atteindre 10 ns.
2. **Ce qui change de A1 à A2** : Le relaxed look-ahead change l'algorithme pour mettre D1 + D2 = 8 registres dans la boucle d'erreur ; la borne tombe à 2.43 ns, au prix de 3 % d'erreur finale en plus.
3. **Ce qui change de A2 à A3** : Le retiming déplace deux registres de D1 sans changer l'algorithme ; sorties identiques au bit près, un cycle de latence, chemin de 10.995 à 6.403 ns.
4. **Résultat qui soutient le plus la recommandation** : WNS de -8.921 ns (A1) à +3.327 ns (A3_FINAL) avec un écart A2-A3 nul.
5. **Apport de ma contribution à la décision finale** : Le choix de LA = 3 et l'architecture officielle C1 (dérivation, retiming, chaîne complète jusqu'au chapitre 11).
