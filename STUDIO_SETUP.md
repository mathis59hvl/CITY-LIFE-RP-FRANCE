# Guide d'importation dans Roblox Studio

## Important
Roblox Studio officiel fonctionne sur Windows et macOS, pas sur Android. Le téléphone peut servir à consulter le dépôt GitHub et télécharger son ZIP, mais l'importation, la synchronisation Rojo et la publication se font sur ordinateur.

## 1. Récupérer le projet
1. Ouvre https://github.com/mathis59hvl/CITY-LIFE-RP-FRANCE
2. Appuie sur **Code**, puis **Download ZIP**.
3. Décompresse le ZIP dans un dossier de travail sur l'ordinateur.

## 2. Installer les outils
1. Installe Roblox Studio depuis le site officiel Roblox.
2. Installe Rojo (outil en ligne de commande) sur l'ordinateur.
3. Dans Roblox Studio, installe le plugin Rojo depuis le Creator Store.
4. Ouvre un terminal dans le dossier contenant `default.project.json`.

## 3. Synchroniser
1. Dans le terminal, lance `rojo serve`.
2. Dans Roblox Studio, ouvre le plugin Rojo et connecte-le à `localhost:34872`.
3. Le fichier `default.project.json` décrit les correspondances entre les dossiers du dépôt et les services Roblox.
4. Vérifie dans Explorer que les scripts sont bien placés dans ServerScriptService, ReplicatedStorage et StarterPlayerScripts.
5. Sauvegarde le projet Studio.

## 4. Tester avant publication
- Lance **Test > Start** avec un joueur, puis avec plusieurs joueurs.
- Vérifie l'apparition de la ville, les menus tactiles, les PNJ, les missions, les feux et la météo.
- Teste les achats, la banque, le garage, le téléphone et les transferts de véhicules.
- Pour les DataStores en test Studio, ouvre **Game Settings > Security** et active **Enable Studio Access to API Services**. Utilise de préférence une expérience de test séparée.
- Consulte **View > Output** et corrige toute erreur rouge avant de publier.

## 5. Publier
1. Dans Roblox Studio, choisis **File > Publish to Roblox**.
2. Crée une nouvelle expérience ou sélectionne la bonne expérience.
3. Publie d'abord en privé, teste, puis règle les permissions d'accès dans le Creator Dashboard quand le jeu est prêt.

## État honnête du projet
Le dépôt contient des scripts prototypes et des systèmes de démonstration. La carte, les coordonnées des missions et les véhicules doivent être vérifiés dans Studio. La physique des véhicules est expérimentale ; la direction et la suspension réalistes ne sont pas terminées. Le trafic actuel est décoratif et ne respecte pas encore réellement les feux. Le projet n'a pas été compilé ni testé dans Roblox Studio depuis GitHub.
