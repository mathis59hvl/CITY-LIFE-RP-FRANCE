# 🇫🇷 CITY LIFE RP – FRANCE

Projet Roblox de roleplay français en monde ouvert. Cette première version contient une base technique à développer dans Roblox Studio.

## Contenu actuel

- Configuration de projet compatible avec Rojo.
- Données joueur : argent liquide et métier.
- Sauvegarde avec DataStoreService.
- Salaires automatiques selon le métier.
- Banque avec solde persistant séparé, dépôts et retraits de 100 € et 500 €.
- Contrôles serveur des opérations bancaires, montants autorisés et anti-spam.
- Interface mobile initiale avec panneau bancaire et affichage des soldes.
- Bouton de création d'un véhicule de test.
- Génération d'une petite ville de départ avec routes, immeubles et parc.
- Système de police côté serveur : amendes, interpellation et garde à vue temporaire.
- Véhicule de service Police / Pompiers avec rampe lumineuse clignotante.
- Garage prototype avec citadine (800 €), moto (500 €) et camion (1 800 €), paiement contrôlé côté serveur.
- Premiers radars RP : contrôle de vitesse à 50 km/h et amende automatique en cas d'excès.

## Métiers de départ

Citoyen, Policier, Pompier, Mécanicien, Chauffeur et Livreur.

## Installation

1. Télécharge le dépôt en ZIP depuis GitHub (bouton **Code** puis **Download ZIP**).
2. Ouvre Roblox Studio sur un ordinateur.
3. Installe Rojo si tu souhaites synchroniser directement les fichiers du projet, puis utilise `default.project.json`.
4. Sinon, crée les scripts dans les emplacements indiqués par l'arborescence `src` et copie leur contenu.
5. Pour tester les sauvegardes dans Studio : publie d'abord l'expérience, puis active **Game Settings > Security > Enable Studio Access to API Services**.

## Important

GitHub stocke le code source, mais ne publie pas une expérience Roblox. La publication et les tests en jeu nécessitent Roblox Studio, qui n'a pas de version officielle Android. Le véhicule actuel est un prototype visuel et doit encore recevoir un vrai système de roues, suspension et conduite. La ville est une génération de départ, pas encore une métropole détaillée.

## Feuille de route

- [x] Base de données joueur et métiers
- [x] Banque et transferts liquide / compte bancaire
- [x] Interface mobile initiale et panneau bancaire
- [x] Ville de départ générée
- [x] Véhicule de service avec gyrophares visuels
- [x] Premiers radars et amendes automatiques
- [x] Première interface de garage et sortie de véhicules payante
- [ ] Propriété persistante, achat définitif et personnalisation
- [x] Premières interactions de police : amendes et interpellation RP
- [ ] Véhicules conduisibles avec physique réaliste
- [ ] Logements, téléphone, GPS et services
- [ ] PNJ, trafic et météo dynamique
- [ ] Optimisation mobile et tests multijoueurs
