# 🇫🇷 CITY LIFE RP – FRANCE

Projet Roblox de roleplay français en monde ouvert. Base technique en cours de développement.

## Fonctionnalités présentes dans le code

- Données joueur : argent liquide, métier, salaires et sauvegarde.
- Banque avec solde persistant, dépôts et retraits.
- Agence immobilière mobile : appartement (2 500 €), maison (6 500 €), villa (15 000 €).
- Achat de propriété persistant avec contrôle serveur et attribution unique.
- Intérieurs prototypes visitables par téléportation depuis la porte et sortie depuis l'intérieur.
- Clés partageables avec un ami connecté via son nom Roblox exact.
- Révocation des clés depuis l'interface, sauvegardée dans le DataStore ; accès retiré immédiatement sur le serveur.
- Contrôles serveur, validation des noms et verrouillage des opérations sensibles.
- Garage prototype, véhicules de service, police RP et radars.
- Petite ville de départ générée.

## Installation et test

1. Télécharge le dépôt en ZIP depuis GitHub (**Code > Download ZIP**).
2. Ouvre Roblox Studio sur un ordinateur et importe/synchronise les scripts avec Rojo selon `default.project.json`.
3. Publie l'expérience puis active **Game Settings > Security > Enable Studio Access to API Services** pour tester les DataStores.
4. Teste les achats, les portes et les clés avec plusieurs comptes dans un serveur de test.

## Limites

Le projet est un code source en cours de développement, pas une expérience publiée ou testée. Les intérieurs sont des pièces simples prototypes, pas des appartements détaillés. Le partage et le retrait des clés ciblent les joueurs par leur nom Roblox exact ; pour partager une clé, le destinataire doit être connecté. Roblox Studio nécessite un ordinateur ; il n'existe pas de version officielle Android.

## Feuille de route

- [x] Banque, métiers, salaires et sauvegardes
- [x] Achat de propriétés et sauvegarde du propriétaire
- [x] Intérieurs visitables et sortie
- [x] Partage et révocation persistants des clés
- [ ] Intérieurs détaillés et personnalisation
- [ ] Véhicules avec physique réaliste et propriété persistante
- [ ] Téléphone, GPS, PNJ, trafic et météo
- [ ] Optimisation mobile et tests multijoueurs
