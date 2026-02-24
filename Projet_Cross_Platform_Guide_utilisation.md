# Guide d’utilisation - Application Thermivo

**Client:** Société Carlet

**Auteur:** MALIVERT Judin

**Projet:** Thermivo

**Version:** 1.0

**Date:** 24/05/2024

---

## Table des matières

1.  [Prérequis d’utilisation](#1-prérequis-dutilisation)
2.  [Lancement de l’application](#2-lancement-de-lapplication)
3.  [Connexion à l’application](#3-connexion-à-lapplication)
4.  [Tableau de Bord : Liste des Bâtiments](#4-tableau-de-bord--liste-des-bâtiments)
5.  [Consultation de la liste des pièces](#5-consultation-de-la-liste-des-pièces)
6.  [Pilotage d’une pièce](#6-pilotage-dune-pièce)
7.  [Réglage de la température et de la ventilation](#7-réglage-de-la-température-et-de-la-ventilation)
8.  [Gestion des erreurs et messages utilisateur](#8-gestion-des-erreurs-et-messages-utilisateur)
9.  [Bonnes pratiques d’utilisation](#9-bonnes-pratiques-dutilisation)
10. [Fin de session](#10-fin-de-session)

---

Ce guide a pour objectif d’accompagner l’utilisateur dans la prise en main de l’application mobile **Thermivo**. Il décrit, étape par étape, les actions à réaliser pour utiliser les fonctionnalités principales, depuis l’ouverture jusqu’au pilotage en temps réel des pièces d'un bâtiment.

## 1. Prérequis d’utilisation

Avant d’utiliser l’application, vous devez disposer des éléments suivants :

*   Un smartphone compatible (Android ou iOS).
*   **Une connexion Internet fonctionnelle (Wi-Fi ou données mobiles)**.
*   Un compte utilisateur Thermivo.
*   Au moins un bâtiment configuré avec des équipements (capteurs/actionneurs) compatibles.

## 2. Lancement de l’application

Au lancement, l'application affiche l'écran de connexion, vous invitant à vous identifier pour accéder à votre espace personnel.

![Écran de connexion](./documentation_assets/connexion.png)

## 3. Connexion à l’application

L’écran de connexion sécurise l’accès à vos bâtiments et à vos données.

### Étapes

1.  Saisissez votre **adresse e-mail** et votre **mot de passe** dans les champs prévus à cet effet.
2.  Appuyez sur le bouton **"Se connecter"**.
3.  En cas de succès, vous serez redirigé vers votre tableau de bord principal : la liste de vos bâtiments.

## 4. Tableau de Bord : Liste des Bâtiments

Cet écran est votre point d’entrée principal après la connexion. Il affiche tous les bâtiments que vous gérez.

*   **Actions possibles :**
    *   **Consulter** la liste de vos bâtiments.
    *   **Appuyer** sur un bâtiment pour afficher la liste de ses pièces.
    *   **Ajouter** un nouveau bâtiment en appuyant sur l'icône "+".

![Liste des bâtiments](./documentation_assets/liste_batiments.png)

## 5. Consultation de la liste des pièces

Après avoir sélectionné un bâtiment, l’application affiche la liste des pièces qu’il contient, vous donnant une vue d’ensemble de leur état.

*   **Informations affichées :**
    *   Le **nom** de chaque pièce.
    *   La **température actuelle** de la pièce, mise à jour en temps réel.
    *   Un **indicateur visuel** de couleur (bleu pour froid, rouge pour chaud) pour une lecture rapide.
*   **Action possible :**
    *   **Appuyer** sur une pièce pour accéder à son écran de pilotage détaillé.

![Liste des pièces](./documentation_assets/liste_pieces.png)

## 6. Pilotage d’une pièce

L’écran de pilotage est votre centre de commande pour une pièce spécifique. Les actions effectuées ici sont transmises instantanément aux équipements.

*   **Fonctionnalités disponibles :**
    *   Visualiser la température actuelle.
    *   **Régler la température** de consigne.

![Écran de pilotage](./documentation_assets/pilotage_piece.png)

## 7. Réglage de la température et de la ventilation

Les réglages se font de manière intuitive à l'aide de curseurs (sliders).

### Étapes

1.  **Pour la température :** Faites glisser le curseur correspondant pour définir la température souhaitée.

Les modifications sont envoyées en temps réel et l'interface se met à jour dès que le capteur confirme le nouvel état.

## 8. Gestion des erreurs et messages utilisateur

L’application vous informe en cas de problème pour vous aider à le résoudre.

*   **Cas possibles :**
    *   Identifiants de connexion incorrects.
    *   Absence de connexion Internet.
    *   Impossible de communiquer avec un équipement (ex : un capteur ne répond plus).

Dans tous les cas, un message clair est affiché (bannière, pop-up) sans bloquer l'application.

![Message d'erreur](./documentation_assets/erreur.png)

## 9. Bonnes pratiques d’utilisation

*   Assurez-vous de disposer d'une connexion Internet stable pour une expérience optimale.
*   Gardez l'application à jour pour bénéficier des dernières fonctionnalités et des correctifs de sécurité.

## 10. Fin de session

Pour des raisons de sécurité, vous pouvez vous déconnecter de votre session.

*   Accédez au menu de votre profil (généralement via une icône en haut de l'écran).
*   Appuyez sur le bouton **"Se déconnecter"**.
*   Vous serez alors redirigé vers l'écran de connexion.
