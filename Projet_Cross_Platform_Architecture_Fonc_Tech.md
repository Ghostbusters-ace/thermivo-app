# Architecture Fonctionnelle et Technique

**Auteur:** MALIVERT Judin

**Client:** Société Carlet

**Projet:** Thermivo

**Version:** 1.0

**Date:** 24/05/2024

---

## Table des matières

1.  [Vision d’ensemble](#1-vision-densemble)
2.  [Architecture fonctionnelle – Focus Contrôle Température & Ventilation](#2-architecture-fonctionnelle--focus-contrôle-température--ventilation)
3.  [Architecture technique – Principes Flutter](#3-architecture-technique--principes-flutter)
4.  [Spécificités d’implémentation – Flutter](#4-spécificités-dimplémentation--flutter)
5.  [Critères d’acceptation](#5-critères-dacceptation)
6.  [Extensions possibles (hors périmètre)](#6-extensions-possibles-hors-périmètre)

---

## 1. Vision d’ensemble

Ce document décrit l’architecture de l’application **Thermivo**. L'application mobile, développée en **Flutter**, communique via Internet avec un backend **Supabase** (pour la persistance des données et l'authentification) et un **broker MQTT** (pour la communication en temps réel avec les équipements).

L'architecture garantit un contrôle à distance complet et ne se limite pas à un réseau Wi-Fi local.

### 1.1. Flux global

*   **UI (Widgets Flutter)** → **Gestion d’état (Provider/ChangeNotifier)**
*   **Gestion d’état** → **Services (Logique métier, ex: `RoomService`)**
*   **Services** → **Clients (Client Supabase, Client MQTT)**
*   **Clients** → **Réseau (Backend Supabase, Broker MQTT)**
*   **Retours Réseau (API, Messages MQTT)** → **Clients** → **Services** → Mise à jour de l’état → **Rafraîchissement UI**

## 2. Architecture fonctionnelle – Focus Contrôle Température & Ventilation

La fonctionnalité centrale est de permettre à l'utilisateur de visualiser et de contrôler à distance les paramètres de ses pièces.

### 2.1. Écrans et composants

*   **Écran 1 – Authentification** : Accès à l'application via email/mot de passe (Supabase Auth).
*   **Écran 2 – Liste des bâtiments** : Affiche les bâtiments liés au compte de l'utilisateur.
*   **Écran 3 – Détail du bâtiment** : Liste les pièces du bâtiment, avec un aperçu de leur température actuelle.
*   **Écran 4 – Détail de la pièce** : Centre de contrôle.
    *   Affichage de la température actuelle (mise à jour en temps réel).
    *   **Slider de consigne de température**.
    *   **Slider de niveau de ventilation** (en %).
    *   Indicateur visuel (couleur de fond) qui reflète la température.

### 2.2. Règles de gestion

*   **RG-1** – Les contrôles (sliders) sont actifs uniquement si une connexion au broker MQTT est établie et que la pièce est considérée comme "en ligne".
*   **RG-2** – La consigne de température est exprimée en degrés Celsius.
*   **RG-3** – La couleur de fond de l'interface varie dynamiquement du bleu (froid) au rouge (chaud) en fonction de la température reçue.
*   **RG-4** – L'application maintient la cohérence UI ↔ état réel : après l'envoi d'une commande, l'UI est mise à jour à la réception du message MQTT de confirmation de l'état, et non de manière optimiste.

### 2.3. Stratégie d’envoi des commandes

Une stratégie de **debouncing** est utilisée : une commande MQTT n'est envoyée que lorsque l'utilisateur a arrêté de manipuler un slider depuis un court instant (ex: 300ms). Cela évite de saturer le réseau et les équipements avec des commandes intermédiaires inutiles.

## 3. Architecture technique – Principes Flutter

L'architecture est organisée en couches claires pour séparer les responsabilités :
*   **Présentation** : Widgets Flutter, écrans, gestion de la navigation.
*   **Gestion d’état** : Assurée par le package `provider`, avec des `ChangeNotifier` au sein des services.
*   **Domaine (Services)** : Contient la logique métier (ex: `TemperatureService`, `RoomService`).
*   **Données (Clients/Connecteurs)** : Abstraction des sources de données (`SupabaseClient`, `MqttClient`).

### 3.1. Modèle de données (conceptuel)

```dart
// Données persistantes (Supabase)
class Building { id, name, ownerId }
class Room { id, name, buildingId }

// État temps réel (transient)
class RoomState {
  double currentTemperature;
  int currentVentilationPercent;
}

// Commande (MQTT)
class TemperatureCommand { double value; }
```

### 3.2. Protocoles et Payloads

*   **Supabase (PostgreSQL)** : Utilisé via le package `supabase_flutter` pour les opérations CRUD sur les tables `buildings` et `rooms`, et pour l'historisation des données dans `temperature_history`.

*   **MQTT** : La nomenclature des topics est standardisée.
    *   **Commande (App -> Équipement)** : `thermivo/room/{roomId}/temperature/set`
    *   Payload JSON : `{'value': 21.5}`
    *   **État (Équipement -> App)** : `thermivo/room/{roomId}/temperature/state`
    *   Payload JSON : `{'value': 21.4}`

### 3.3. Gestion d’état et expérience utilisateur

La gestion d'état avec `provider` permet une UI réactive :
*   Un service (`RoomService`) s'abonne aux topics MQTT nécessaires.
*   À la réception d'un message, l'état interne du service est mis à jour.
*   Le service appelle `notifyListeners()`.
*   Les widgets de l'UI écoutant ce service (via `context.watch<RoomService>()`) sont automatiquement reconstruits, assurant un rafraîchissement transparent pour l'utilisateur.
*   Des états de chargement (`loading`) et d'erreur sont gérés pour informer l'utilisateur.

### 3.4. Résilience réseau

*   **Timeouts** sur les appels à Supabase.
*   **Gestion d'erreurs** : Les `try-catch` autour des appels réseau permettent d'afficher des `SnackBar` ou des messages clairs en cas d'échec (ex: "Vérifiez votre connexion Internet").
*   **Reconnexion MQTT** : Le `MqttService` implémente une logique de reconnexion automatique avec un backoff exponentiel en cas de perte de connexion au broker.

## 4. Spécificités d’implémentation – Flutter

*   **Packages Clés** : `flutter_dotenv`, `supabase_flutter`, `mqtt_client`, `provider`.
*   **Structure en Services** : Le code est organisé en services (`AuthService`, `MqttService`, `RoomService`...) qui sont injectés dans l'arbre de widgets via des `MultiProvider` au démarrage de l'application.
*   **Widgets réutilisables** : Des composants comme `TemperatureSlider` sont créés pour être réutilisés et maintenus facilement.
*   **Modèles et Sérialisation** : Des classes Dart dédiées avec des méthodes `fromJson`/`toJson` assurent une manipulation sûre et typée des données JSON.

## 5. Critères d’acceptation

*   **CA-1** – La manipulation du slider de température déclenche (après debounce) la publication d'un message MQTT sur le topic `.../temperature/set` avec la bonne valeur.
*   **CA-2** – La réception d'un message sur un topic `.../state` met à jour l'affichage de la température dans l'UI en quasi temps réel.
*   **CA-3** – L'application reste fluide lors de la manipulation rapide des sliders grâce au mécanisme de *debouncing*.
*   **CA-4** – Un utilisateur ne peut voir et contrôler que les bâtiments et pièces qui lui sont associés dans la base de données Supabase.
*   **CA-5** – En l'absence de connexion Internet, un message d'erreur clair est affiché et les contrôles sont désactivés.

## 6. Extensions possibles (hors périmètre)

*   **Graphiques d'historique** : Visualisation des données de température sur des périodes données.
*   **Notifications Push** : Alertes en cas de dépassement de seuils prédéfinis.
*   **Support de nouveaux capteurs** : Intégration de capteurs d'humidité, de CO2, de luminosité, etc.
*   **Gestion de droits avancée** : Introduction de rôles (ex: gestionnaire, occupant) avec des permissions différentes.
