# Documentation Fonctionnelle - Application Thermivo

**Auteur:** MALIVERT Judin

**Client:** Société Carlet

**Projet:** Thermivo

**Version:** 1.0

**Date:** 24/05/2024

---

## Introduction

Cette documentation fonctionnelle a pour objectif de décrire le fonctionnement global de l'application mobile **Thermivo**, du point de vue de l'utilisateur final. Elle présente le parcours utilisateur, les écrans principaux, ainsi que les interactions fonctionnelles, indépendamment des choix d'implémentation technique.

L'application permet de gérer et de piloter des bâtiments intelligents à distance via Internet. Elle s'adresse aux propriétaires souhaitant contrôler des paramètres (température, ventilation) de manière intuitive depuis un smartphone, tout en garantissant une expérience fluide et robuste.

Cette documentation se concentre exclusivement sur ce que fait l'application, comment l'utilisateur interagit avec elle, et dans quel ordre les fonctionnalités sont accessibles.

## 1. Vue d’ensemble fonctionnelle

L'application permet à un utilisateur de superviser et contrôler ses bâtiments et pièces à distance. Le parcours utilisateur est structuré et progressif, depuis la connexion sécurisée jusqu’au pilotage en temps réel des équipements.

## 2. Diagramme des Cas d'Utilisation

Le diagramme suivant présente les principales interactions entre l'acteur (l'Utilisateur) et les fonctionnalités du système Thermivo.

*   **Acteur Principal :**
    *   `Utilisateur` (Propriétaire / Gestionnaire)

*   **Cas d'Utilisation du Système :**
    *   `S'authentifier`
    *   `Gérer les bâtiments`
    *   `Gérer les pièces`
    *   `Superviser une pièce`
    *   `Piloter une pièce`

## 3. Parcours utilisateur global

1.  **Connexion** à l'application.
2.  Consultation de la **liste de ses bâtiments**.
3.  Sélection d'un bâtiment pour afficher la **liste des pièces**.
4.  Sélection d'une pièce pour accéder à l'écran de **pilotage détaillé**.

## 4. Écran de connexion (Login)

Cet écran constitue le point d’entrée sécurisé de l’application. Il permet à l’utilisateur d’accéder à ses données personnelles après s'être identifié.

*   **Champs :** Adresse e-mail, Mot de passe.
*   **Actions :**
    *   Bouton "Se connecter".
    *   Lien pour basculer vers la création de compte.

![Écran de connexion](./documentation_assets/connexion.png)

## 5. Écran de liste des bâtiments

Une fois connecté, l'utilisateur arrive sur cet écran qui liste tous les bâtiments qu'il gère. C'est le tableau de bord principal.

*   **Contenu :** Affiche une carte pour chaque bâtiment avec son nom.
*   **Actions :**
    *   Appuyer sur un bâtiment pour voir ses pièces.
    *   Un bouton "+" permet d'ajouter un nouveau bâtiment.

![Liste des bâtiments](./documentation_assets/liste_batiments.png)

## 6. Écran de liste des pièces

Cet écran affiche les pièces du bâtiment précédemment sélectionné. Il offre une vue d’ensemble de l’état du bâtiment.

*   **Contenu :** Une liste de cartes, chacune représentant une pièce. Chaque carte affiche le nom de la pièce et sa température actuelle en temps réel.
*   **Retour visuel :** La couleur de fond de la carte d’une pièce change dynamiquement (du bleu au rouge) pour refléter la température.
*   **Action :** Appuyer sur une pièce pour accéder à son écran de contrôle détaillé.

![Liste des pièces](./documentation_assets/liste_pieces.png)

## 7. Écran de pilotage d’une pièce

C'est le centre de contrôle pour une pièce individuelle. Toutes les actions ici sont transmises en temps réel aux équipements du bâtiment.

*   **Fonctionnalités disponibles :**
    *   Affichage de la température actuelle.
    *   **Slider de réglage de la température de consigne**.
    *   **Slider de réglage du niveau de ventilation**.
*   **Retour visuel :** L'interface est mise à jour instantanément pour confirmer la prise en compte des nouvelles données provenant des capteurs.

![Écran de pilotage](./documentation_assets/pilotage_piece.png)

## 8. Gestion des erreurs

Les erreurs potentielles sont signalées à l’utilisateur par des messages clairs et non bloquants (par exemple, des bannières ou des pop-ups), lui permettant de comprendre le problème.

*   **Exemples d'erreurs gérées :**
    *   Identifiants de connexion incorrects.
    *   Absence de connexion Internet.
    *   Impossible de communiquer avec le serveur ou les équipements d'une pièce.

![Message d'erreur](./documentation_assets/erreur.png)

## 9. Règles fonctionnelles

*   **RF1** – Un utilisateur doit être authentifié pour accéder à la liste de ses bâtiments.
*   **RF2** – Les contrôles (sliders) sur l'écran de pilotage sont actifs uniquement si la communication en temps réel avec la pièce est établie.
*   **RF3** – L’état affiché dans l'application (ex: température) reflète toujours la dernière valeur connue et transmise par les capteurs de l'équipement.

## 10. Graphe des Interactions (Diagramme Pieuvre)

Ce diagramme illustre les différentes fonctions que le système Thermivo doit remplir en interagissant avec son environnement.

*   **Système au centre :** `Application Thermivo`

*   **Fonctions Principales (liées à l'Utilisateur) :**
    *   **FP1 :** Permettre à l'**Utilisateur** de gérer son compte (création, connexion).
    *   **FP2 :** Permettre à l'**Utilisateur** de gérer ses bâtiments et pièces (CRUD).
    *   **FP3 :** Permettre à l'**Utilisateur** de contrôler la température d'une pièce.

*   **Fonctions Contraintes (liées à l'environnement technique et légal) :**
    *   **FC1 :** Communiquer en temps réel avec les **équipements IoT** via MQTT.
    *   **FC2 :** Stocker et récupérer les données de manière sécurisée sur le **Backend Cloud (Supabase)**.
    *   **FC3 :** S'adapter à l'écran d'un **Smartphone (Android/iOS)**.
    *   **FC4 :** Respecter la **réglementation sur les données personnelles (RGPD)**.

## 11. Évolutions possibles

*   **Graphiques** : Affichage de l'historique des données (température, etc.) sous forme de graphiques.
*   **Scénarios** : Création de modes prédéfinis (ex: "Nuit", "Absence", "Confort").
*   **Notifications** : Envoi d'alertes si une valeur dépasse un seuil défini par l'utilisateur.
*   **Gestion de droits** : Inviter d'autres utilisateurs à contrôler un bâtiment avec des permissions différentes (ex: locataire vs propriétaire).
