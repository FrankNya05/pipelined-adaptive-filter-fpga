# Compréhension partagée – Ngomen Ulruch Marcial (NUM)

1. **Principale limite de A1** : Sa boucle d'erreur ne contient qu'un registre : sa borne d'itération (14.67 ns) dépasse 10 ns, et le pire chemin (15.326 ns) est la boucle entière.
2. **Ce qui change de A1 à A2** : L'algorithme : le relaxed look-ahead met 8 registres dans la boucle d'erreur et 3 dans celle des poids, ce qui divise la borne par 7.2 ; il faut LA = 3 pour rester stable avec μ = 0.25.
3. **Ce qui change de A2 à A3** : Seulement la position des registres : même fonction au bit près, même borne, mêmes LUT ; pire chemin de 9.965 à 4.676 ns pour 520 FF et un cycle de latence.
4. **Résultat qui soutient le plus la recommandation** : Le passage de -5.346 à +5.258 ns de WNS entre A1 et A3, avec une équivalence A2-A3 au bit près et un chemin prédit égal au chemin mesuré.
5. **Apport de ma contribution à la décision finale** : Le retiming à trois cut-sets, la validation bit à bit par construction et le prédicteur du chemin critique.

Réponses reprises du rapport individuel du membre.
