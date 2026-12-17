# Compréhension partagée – Fulbert Agossou (FA)

1. **Principale limite de A1** : Sa boucle w → y → e → Δw → w ne contient qu'un registre : MC_A1 a un chemin de 18.377 ns et la reproduction VHDL 18.05 ns ; HLS ne passe 10 ns qu'en étalant la boucle sur 13 cycles (II = 14).
2. **Ce qui change de A1 à A2** : L'algorithme : le relaxed look-ahead met des registres dans la boucle d'erreur (borne de 17.65 à 2.43 ns pour C1), au prix d'une mise à jour retardée.
3. **Ce qui change de A2 à A3** : Seulement la position des registres : même fonction au bit près, chemin de 10.995 à 6.403 ns, un cycle de latence en plus.
4. **Résultat qui soutient le plus la recommandation** : MC_A3 traite 144 Méch/s, contre 18.5 pour la meilleure solution HLS et 55.3 pour le VHDL, sur la même cible et à la même contrainte.
5. **Apport de ma contribution à la décision finale** : Une seconde reproduction indépendante des flots HLS et VHDL qui confirme la section 8 ; la mise en évidence de μ = 0 dans la version int du labo A3 ; l'analyse économique et la fiche de recherche.

Réponses reprises du rapport individuel du membre.
