# Thermivo 🏢🔥

[![](https://img.shields.io/badge/GitHub-Repo-blue?style=for-the-badge&logo=github)](https://github.com/Ghostbusters-ace/thermivo-app/tree/main)

**Thermivo** est une application mobile développée avec **Flutter** pour la gestion intelligente des bâtiments (*Smart Building*).
Elle permet aux **propriétaires** de superviser leurs bâtiments à distance et de visualiser les changements en temps réel grâce à MQTT.

---

## 🎯 Objectif du projet

* Gérer un ou plusieurs bâtiments à distance
* Suivre les données clés : température, ventilation, confort
* Architecture prête pour :

    * multi-rôles (propriétaire / occupant)
    * sous-location de fonctionnalités
    * services smart building
* **Authentification sécurisée** : email/mot de passe ou via fournisseurs tiers
* Simulation temps réel via MQTT pour tester les capteurs et actionneurs

---

## 🧱 Stack technique

* **Flutter** : mobile-first, UI réactive
* **Supabase** :

    * Authentification
    * Base de données PostgreSQL
    * API avec RLS (Row-Level Security)
* **MQTT** : communication temps réel pour la simulation
* Architecture orientée services (`RoomService`, `TemperatureService`, `MqttService`)

---

## 📡 Architecture de communication

Voici un schéma simple du flux des données :

```
[Flutter App] --(publish)--> [MQTT Broker] --(message)--> [Dashboard / Autres clients MQTT]
      ^                                ^
      |                                |
   Modifie température / fanPercent     |
      |                                |
   Reçoit messages MQTT <---------------
```

### 🔹 Exemple de topics

| Room   | Température                        | Fan Percent                |
| ------ | ---------------------------------- | -------------------------- |
| room_1 | `thermivo/room/room_1/temperature` | `thermivo/room/room_1/fan` |
| room_2 | `thermivo/room/room_2/temperature` | `thermivo/room/room_2/fan` |

* Flutter **publie** sur ces topics pour simuler les capteurs
* Flutter **s’abonne** aux topics pour recevoir les mises à jour
* Dashboard / MQTT client réagit aux messages et met à jour l’UI

---

## ⚙️ Fonctionnalités principales

* Gestion des bâtiments et rooms : création, modification, suppression
* Abonnement et publication MQTT pour :

    * Température en temps réel
    * FanPercent (barre de pourcentage)
* UI responsive avec **couleur dynamique selon la température**
* Historique des changements de température dans Supabase

---

## 📝 Structure du projet

```
lib/
├─ models/
│   ├─ building.dart
│   └─ room.dart
├─ services/
│   ├─ auth_service.dart
│   ├─ room_service.dart
│   ├─ temperature_service.dart
│   └─ mqtt_service.dart
├─ pages/
│   ├─ auth_page.dart
│   └─ rooms_page.dart
└─ main.dart
```

---

## 💻 Installation

1. Cloner le dépôt :

```bash
git clone https://github.com/Ghostbusters-ace/thermivo-app.git
cd thermivo-app
```

2. Installer les dépendances :

```bash
flutter pub get
```

3. Configurer Supabase :

* Créer un projet Supabase
* Ajouter les tables `buildings`, `rooms`, `temperature_logs`, `notifications`
* Mettre à jour `supabaseUrl` et `supabaseKey` dans `main.dart` ou `auth_service.dart`

4. Lancer l’application :

```bash
flutter run
```

---

## 🔧 Utilisation

1. Se connecter avec un compte existant ou créer un nouveau compte
2. Ajouter un bâtiment et des rooms
3. Modifier la température d’une room → **le message est publié sur MQTT**
4. Observer le **fanPercent** sur le dashboard → barre de pourcentage change en temps réel
5. Ajouter plusieurs rooms → chaque room a son topic unique

---

## ⚠️ Notes importantes

* Chaque client MQTT doit avoir un **ClientID unique**, sinon il peut provoquer des déconnexions

  ```dart
  final clientId = 'thermivo_${DateTime.now().millisecondsSinceEpoch}';
  ```
* Flutter doit être connecté à Internet pour communiquer avec **Supabase** et le broker MQTT
* Les topics MQTT doivent correspondre **exactement** à ce que le dashboard attend (`room_1`, `room_2`, etc.)
* Sur mobile, **les changements de réseau (wifi ↔ mobile)** peuvent provoquer des déconnexions → prévoir reconnexion automatique

---

## 📌 Bonnes pratiques

* Vérifier la connexion MQTT avant de **publish** ou **subscribe**
* Utiliser `setState` pour mettre à jour l’UI après réception de message MQTT
* Pour simuler plusieurs rooms, créer des rooms avec un nom unique (`Chambre 1`, `Chambre 2`) → facilite le mapping vers les topics

---

💡 Avec ce setup, tu peux maintenant :

* Modifier une température dans Flutter → voir le changement dans le dashboard en direct
* Simuler la barre de ventilation (fanPercent) qui réagit automatiquement selon la température
* Avoir une architecture prête pour ajouter d’autres capteurs ou actionneurs à l’avenir

---
