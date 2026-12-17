# 🇫🇷 CITY LIFE RP – FRANCE

Projet Roblox de roleplay français en monde ouvert. Cette première version contient une base technique à développer dans Roblox Studio.

## Contenu actuel

- Configuration de projet compatible avec Rojo.
- Données joueur : argent liquide et métier.
- Sauvegarde avec DataStoreService et salaires automatiques.
- Banque avec solde persistant séparé, dépôts et retraits.
- Interface mobile avec panneau bancaire et affichage des soldes.
- Agence immobilière mobile : appartement (2 500 €), maison (6 500 €), villa (15 000 €).
- Achat de logement permanent avec contrôle serveur, attribution unique et sauvegarde du propriétaire.
- Panneaux de propriété et porte verrouillable réservée au propriétaire.
- Garage prototype avec citadine, moto et camion.
- Police RP : amendes, interpellation et garde à vue temporaire.
- Véhicule de service avec gyrophares et premiers radars.
- Petite ville de départ générée avec routes, immeubles et parc.

## Métiers

Citoyen, Policier, Pompier, Mécanicien, Chauffeur et Livreur.

## Installation

1. Télécharge le dépôt en ZIP depuis GitHub (**Code > Download ZIP**).
2. Ouvre Roblox Studio sur un ordinateur.
3. Installe Rojo si tu souhaites synchroniser directement les fichiers du projet, puis utilise `default.project.json`.
4. Sinon, crée les scripts dans les emplacements indiqués par l'arborescence `src` et copie leur contenu.
5. Pour tester les sauvegardes dans Studio : publie d'abord l'expérience, puis active **Game Settings > Security > Enable Studio Access to API Services**.

## Limites à connaître

Le projet est un code source en cours de développement, pas encore une expérience Roblox publiée ou testée. GitHub ne publie pas le jeu. Les tests et la publication nécessitent Roblox Studio sur ordinateur. Les logements sont des bâtiments prototypes placés à des coordonnées fixes ; il n'y a pas encore d'intérieur aménagé, de téléportation ni de système de clés partageables. Les véhicules restent des prototypes visuels.

## Feuille de route

- [x] Données joueur, métiers, salaires et banque
- [x] Interface mobile initiale
- [x] Agence immobilière et achat de propriétés persistant
- [x] Attribution unique et accès propriétaire à la porte
- [x] Ville de départ, police RP, gyrophares et radars
- [ ] Intérieurs aménagés, téléportation et clés partageables
- [ ] Véhicules conduisibles avec physique réaliste
- [ ] Propriété persistante et personnalisation des véhicules
- [ ] Téléphone, GPS et services
- [ ] PNJ, trafic et météo dynamique
- [ ] Optimisation mobile et tests multijoueurs
