# 🇫🇷 CITY LIFE RP – FRANCE

Projet Roblox de roleplay français en monde ouvert. Base technique en cours de développement.

## Fonctionnalités présentes dans le code

- Données joueur : argent liquide, métier, salaires et sauvegarde.
- Banque avec solde persistant, dépôts et retraits.
- Téléphone mobile RP : contacts des joueurs connectés, SMS en jeu, appels simulés avec réponse/raccrochage et GPS vers des lieux prédéfinis.
- SMS persistants et historique des appels (60 dernières entrées par joueur) ; échanges en direct limités aux joueurs du même serveur. Les appels sont simulés, sans transmission vocale.
- GPS avec repère lumineux et tracé d'itinéraire calculé par PathfindingService (itinéraire direct de secours si aucun chemin n'est trouvé).
- Agence immobilière mobile : appartement (2 500 €), maison (6 500 €), villa (15 000 €).
- Achat de propriété persistant, intérieurs prototypes visitables, clés partageables et révocables.
- Garage personnel : sortie gratuite des catégories de véhicules déjà possédées ; achats, véhicules de service, police RP et radars. Les roues utilisent désormais des charnières motorisées et le VehicleSeat pour une première conduite physique ; direction, suspension et réglages restent à tester et améliorer.
- Petite ville de départ générée avec point de réapparition neutre sur une zone dégagée.
- Ambiance dynamique : cycle jour/nuit, alternance soleil/nuages/pluie, feux tricolores cycliques et voitures de trafic décoratives.
- Trois PNJ piétons avec déplacements simples, dialogues et petites récompenses d'aide (limitées par joueur toutes les 5 minutes et par PNJ).
- Missions de ville : livraison au garage, document à la mairie et aide au parc. Acceptation au départ, validation à destination et récompense contrôlée côté serveur.
- Décors français complémentaires : passages piétons, lampadaires, panneaux de direction et abribus.

## Installation et test

1. Télécharge le dépôt en ZIP depuis GitHub (**Code > Download ZIP**).
2. Ouvre Roblox Studio sur un ordinateur et importe/synchronise les scripts avec Rojo selon `default.project.json`.
3. Installe Rojo sur l'ordinateur et le plugin Rojo dans Roblox Studio, puis lance `rojo serve` dans le dossier du projet et connecte le plugin à `localhost:34872`.
4. Vérifie que les dossiers apparaissent sous les services Roblox, puis utilise **File > Publish to Roblox** pour publier une première version privée.
5. Active **Game Settings > Security > Enable Studio Access to API Services** uniquement pour les tests de sauvegarde, puis teste avec plusieurs joueurs.

## Limites

Le projet est un code source en cours de développement, pas une expérience publiée ou testée. Les SMS et l'historique des appels sont sauvegardés (dans la limite des 60 dernières entrées) ; les échanges en direct, contacts et appels concernent les joueurs du même serveur. Les transferts de véhicules portent sur les catégories prototypes Citadine/Moto/Camion et nécessitent des tests multijoueurs. Les appels ne transmettent pas de voix. Les destinations GPS sont des coordonnées de démonstration à adapter à la carte définitive. Roblox Studio nécessite un ordinateur ; il n'existe pas de version officielle Android.

## Feuille de route

- [x] Banque, métiers, salaires et sauvegardes
- [x] Téléphone RP : contacts, SMS, appels simulés et GPS
- [x] Achat de propriétés, intérieurs et clés
- [x] SMS persistants et historique des appels
- [x] Tracé GPS calculé selon le système de navigation Roblox ; à ajuster avec la carte finale et ses trottoirs
- [x] Petites annonces persistantes (voitures, logements, objets) ; publication et retrait par le vendeur
- [x] Vente de véhicules possédés entre joueurs proches, avec confirmation de l'acheteur, paiement et transfert sauvegardé (catalogue prototype)
- [x] Sortie gratuite des catégories de véhicules déjà possédées depuis le garage personnel
- [ ] Garage avec modèles personnalisés, inventaire détaillé, direction assistée par roues pivotantes et suspension réaliste
- [x] Missions de livraison et d'aide avec départ, destination et paiement côté serveur
- [ ] PNJ avec emplois et missions scénarisées avancées ; trafic routier piloté par IA
- [x] Interactions de dialogue avec PNJ et petites récompenses temporisées
- [x] PNJ piétons avec déplacements de base dans le parc
- [x] Cycle jour/nuit, météo cyclique, feux tricolores et trafic décoratif (non interactif)
- [x] Détails de voirie française : passages piétons, éclairage, panneaux et abribus


## Commandes de vente de véhicule
- Vendeur : `/ventevoiture NomJoueur | Citadine/Moto/Camion | Prix`
- Acheteur : `/acceptervente` pour accepter ou `/refuservente` pour refuser dans les 30 secondes.
- Une offre ne transfère rien et ne prélève aucun argent tant que l'acheteur ne l'a pas acceptée.

## Contrôles de revue ajoutés
- Le chargement des données principales est maintenant obligatoire avant de démarrer la session ; en cas d'échec DataStore, le joueur est déconnecté plutôt que de risquer d'écraser sa sauvegarde avec des valeurs temporaires.
- Les achats de logement sont bloqués tant que les données de propriété ne sont pas chargées.
- Les roues prototypes utilisent des charnières motorisées et un axe d'essieu horizontal ; le comportement reste expérimental.
- Les commandes de vente et les coordonnées de missions ont été corrigées.
- Les notifications mobiles sont protégées si l'interface Roblox n'est pas encore prête.
- Les requêtes de lecture et de retrait des annonces sont limitées pour réduire l'épuisement des DataStores.
- Un point de réapparition neutre est créé sur une zone dégagée de la ville.
- Les interpellations empêchent les arrestations répétées pendant la garde à vue et restaurent la vitesse de déplacement à la fin.

**Limite de vérification :** revue statique des fichiers du dépôt uniquement. Aucun lancement Roblox Studio, test multi-joueur, compilation Rojo ou test réel des DataStores n'a été exécuté dans cet environnement.