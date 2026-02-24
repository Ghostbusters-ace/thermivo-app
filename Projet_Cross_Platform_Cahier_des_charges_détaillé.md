# Cahier des charges détaillé

**Client:** Société Carlet

**Projet:** Thermivo

**Auteur:** MALIVERT Judin

**Version:** 1.0

**Date:** 24/05/2024

---

## Table des matières

1.  [Contexte et objectifs du projet](#1-contexte-et-objectifs-du-projet)
2.  [Périmètre du projet](#2-périmètre-du-projet)
3.  [Utilisateurs cibles](#3-utilisateurs-cibles)
4.  [Exigences fonctionnelles](#4-exigences-fonctionnelles)
5.  [Exigences non fonctionnelles](#5-exigences-non-fonctionnelles)
6.  [Contraintes techniques](#6-contraintes-techniques)
7.  [Environnement technique](#7-environnement-technique)
8.  [Sécurité et confidentialité](#8-sécurité-et-confidentialité)
9.  [Livrables attendus](#9-livrables-attendus)
10. [Critères de réussite](#10-critères-de-réussite)
11. [Conclusion](#11-conclusion)

---

## Cahier des charges détaillé

Le présent cahier des charges décrit de manière détaillée les exigences fonctionnelles, techniques et organisationnelles pour la création de l'application **Thermivo**. Ce document sert de contrat et de référence pour toutes les parties prenantes du projet.

### 1. Contexte et objectifs du projet

La société Carlet souhaite acheter une application mobile innovante, **Thermivo**, pour le marché de
la gestion intelligente de bâtiments (*Smart Building*). Cette application est édité par MALIVERT Judin.
L'objectif est de fournir une solution permettant aux propriétaires de superviser leurs bâtiments à distance et de visualiser les changements de données (température, ventilation) en temps réel. Ce projet vise à créer un produit commercialisable, en se concentrant sur une architecture orientée services, une communication temps réel via MQTT, et une intégration avec un backend cloud robuste (Supabase).

#### 1.1. Analyse Fonctionnelle du Besoin (Diagramme "Bête à cornes")

Pour synthétiser le besoin fondamental de l'utilisateur, le diagramme suivant est établi :

*   **À qui le produit rend-il service ?**
    *   À l'**Utilisateur** (propriétaire ou gestionnaire de bâtiments).

*   **Sur quoi le produit agit-il ?**
    *   Sur les **bâtiments et leurs pièces** (via les capteurs et actionneurs connectés).

*   **Dans quel but ?**
    *   Pour permettre de **superviser et piloter les biens à distance** afin d'optimiser le confort et la consommation énergétique.


### 2. Périmètre du projet

Le périmètre du projet pour cette première version inclut :
*   L'authentification sécurisée des utilisateurs.
*   La gestion complète des bâtiments et des pièces (création, modification, suppression).
*   La visualisation des données des capteurs en temps réel.
*   La simulation de capteurs et d'actionneurs via le protocole MQTT.
*   L'historisation des données clés dans une base de données.

Le projet exclut volontairement des fonctionnalités avancées pour cette itération, comme les notifications push complexes, la géolocalisation ou l'analyse prédictive, afin de se concentrer sur le cœur de l'offre.

### 3. Utilisateurs cibles

L'application s'adresse principalement aux **propriétaires de bâtiments** qui souhaitent une solution mobile moderne et efficace pour superviser et gérer leurs propriétés à distance. L'architecture est conçue pour être évolutive afin d'intégrer à l'avenir d'autres types d'utilisateurs, comme les occupants ou les techniciens de maintenance.

### 4. Exigences fonctionnelles

*   **Authentification utilisateur** : Connexion via email/mot de passe ou fournisseurs tiers (gérée par Supabase).
*   **Gestion des bâtiments et pièces** : Créer, lire, mettre à jour et supprimer (CRUD) des bâtiments et des pièces associées.
*   **Publication de données** : Modifier la température ou le pourcentage de ventilation d'une pièce, ce qui publie un message sur un topic MQTT dédié.
*   **Abonnement aux données** : S'abonner aux topics MQTT pour recevoir les mises à jour en temps réel et rafraîchir l'interface utilisateur.
*   **UI dynamique** : L'interface doit réagir aux changements de données, par exemple en changeant de couleur en fonction de la température.
*   **Historique des données** : Enregistrer les changements de température dans la base de données Supabase pour consultation ultérieure.

### 5. Exigences non fonctionnelles

*   **Performance et réactivité** : L'interface utilisateur doit être fluide et réactive, notamment lors de la réception de messages MQTT.
*   **Fiabilité** : La communication avec le broker MQTT et le backend Supabase doit être stable. Le système doit gérer les déconnexions et tentatives de reconnexion de manière transparente pour l'utilisateur.
*   **Maintenabilité** : Le code doit suivre une architecture claire et orientée services (`RoomService`, `TemperatureService`, `MqttService`) pour faciliter les évolutions et la maintenance futures.
*   **Sécurité** : L'authentification doit être sécurisée et les accès à la base de données protégés par des politiques de sécurité au niveau des lignes (RLS).
*   **Ergonomie** : L'interface doit être claire, intuitive et facile à prendre en main pour les utilisateurs finaux.

### 6. Contraintes techniques

*   Développement avec le framework **Flutter** pour une approche *mobile-first* et cross-platform.
*   Nécessite une connexion Internet pour communiquer avec Supabase et le broker MQTT.
*   Chaque client MQTT doit avoir un **ClientID unique** pour éviter les déconnexions inattendues.
*   Les topics MQTT doivent suivre une nomenclature stricte (`thermivo/room/{room_id}/temperature`).

### 7. Environnement technique

*   **IDE** : Android Studio ou Visual Studio Code
*   **Langage** : Dart
*   **Framework** : Flutter
*   **Backend** : Supabase (Authentification, Base de données PostgreSQL, API)
*   **Communication temps réel** : Protocole MQTT
*   **Plateformes cibles** : Android et iOS (via Flutter)

### 8. Sécurité et confidentialité

L'application utilisera l'authentification gérée par Supabase pour sécuriser l'accès aux données. Les politiques de sécurité au niveau des lignes (Row-Level Security) de Supabase garantiront que les utilisateurs ne peuvent accéder qu'à leurs propres données. Aucune donnée personnelle superflue ne sera collectée ou transmise à des services tiers, conformément au principe de minimisation des données.

### 9. Livrables attendus

1.  Cahier des charges détaillé
2.  Présentation du projet et réponse au besoin
3.  Architecture fonctionnelle et technique
4.  Documentation technique
5.  Documentation fonctionnelle
6.  Politique de confidentialité
7.  Cahier de recette
8.  Rapport d'activité
9.  Guide d'utilisation
10. Conditions Générales d'Utilisation (CGU)
11. Mentions légales

### 10. Critères de réussite

Le projet est considéré comme un succès si l'application est fonctionnelle, stable, et respecte l'ensemble des exigences décrites dans ce document. La fiabilité des communications en temps réel et de l'intégration backend sont des critères essentiels.

### 11. Conclusion

Ce cahier des charges constitue le document de référence pour le développement du projet Thermivo. Il assure une compréhension commune des objectifs et des exigences entre toutes les parties prenantes et servira de base pour la validation du produit final.
