# Documentation Technique - Application Thermivo (Flutter)

**Auteur:** MALIVERT Judin

**Client:** Société Carlet

**Projet:** Thermivo

**Version:** 1.0

**Date:** 24/05/2024

---

## Introduction

Cette documentation technique décrit l'implémentation **Flutter** de l'application **Thermivo**. Elle s'adresse à un public technique et présente l'architecture logicielle, des extraits de code significatifs et les principes de fonctionnement internes de l'application.

Le projet consiste en une application mobile permettant la gestion à distance de bâtiments intelligents. L'utilisateur peut s'authentifier, gérer ses bâtiments et ses pièces, et contrôler en temps réel des paramètres comme la température et la ventilation. Ce cas d'usage, ancré dans l'IoT, aborde des problématiques essentielles : communication temps réel via MQTT, interaction avec un backend cloud (Supabase), gestion d'état et robustesse logicielle.

## 1. Architecture technique générale

L'application Flutter repose sur une architecture en couches clairement séparées pour favoriser la lisibilité, la maintenabilité et la testabilité du code :

*   **Présentation (UI)** : Couche responsable de l'affichage, composée des pages (écrans), des widgets réutilisables (`/widgets`) et de la gestion de la navigation.
*   **Logique métier (Services)** : Cœur de l'application, il contient les services (`/services`) qui orchestrent la logique applicative (ex: `TemperatureService`).
*   **Accès aux données (Clients)** : Couche d'abstraction qui communique avec les sources de données externes. Elle contient le client Supabase et le client MQTT.
*   **Modèles (`/models`)** : Représentation des objets de données (ex: `Building`, `Room`).

L'état est géré via le pattern `ChangeNotifier` avec le package `provider`.

## 2. Authentification – `auth_page.dart`

L'écran d'authentification est le point d'entrée sécurisé de l'application. Il utilise le service d'authentification de Supabase pour gérer la connexion et l'inscription des utilisateurs.

**Extrait de code – Structure de la page de connexion :**
```dart
// Fichier: lib/pages/auth_page.dart

class AuthPage extends StatefulWidget {
  // ...
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _signIn() async {
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      // Navigue vers la page principale si la connexion réussit
    } on AuthException catch (error) {
      // Affiche une SnackBar avec l'erreur
    }
  }

  // Le widget build contient les champs de texte et les boutons
  // ...
}
```

## 3. Services Principaux – `/services`

Les services encapsulent la logique métier et les appels aux clients de données. Ils sont injectés dans l'arbre de widgets via `MultiProvider`.

### `room_service.dart`
Ce service gère les opérations CRUD pour les pièces et les bâtiments via Supabase.

**Extrait de code – Récupération des pièces d’un bâtiment :**
```dart
// Fichier: lib/services/room_service.dart

class RoomService extends ChangeNotifier {
  final SupabaseClient _supabase;
  List<Room> rooms = [];

  RoomService(this._supabase);

  Future<void> fetchRooms(String buildingId) async {
    final response = await _supabase
        .from('rooms')
        .select()
        .eq('building_id', buildingId);

    rooms = (response as List).map((data) => Room.fromJson(data)).toList();
    notifyListeners(); // Notifie les widgets auditeurs du changement
  }
}
```

### `mqtt_service.dart`
Ce service centralise toute la communication avec le broker MQTT (connexion, souscription, publication).

**Extrait de code – Publication d'un message MQTT :**
```dart
// Fichier: lib/services/mqtt_service.dart

class MqttService {
  final MqttServerClient _client;

  // ... Méthodes de connexion et souscription

  void publish(String topic, String message) {
    final builder = MqttClientPayloadBuilder();
    builder.addString(message);
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }
}
```

## 4. Pilotage d'une pièce – `room_detail_page.dart`

Cet écran est le centre de contrôle d'une pièce. Il permet d'ajuster la température et la ventilation en interagissant avec des sliders. Ces interactions déclenchent l'appel aux services correspondants.

**Extrait de code – Slider de température :**
```dart
// Fichier: lib/pages/room_detail_page.dart

class RoomDetailPage extends StatelessWidget {
  // ...

  @override
  Widget build(BuildContext context) {
    // Récupère le service de température via Provider
    final temperatureService = context.watch<TemperatureService>();

    return Scaffold(
      // ...
      body: Column(
        children: [
          Text('Température: ${temperatureService.currentTemperature}°C'),
          Slider(
            min: 15,
            max: 30,
            value: temperatureService.targetTemperature,
            onChanged: (value) {
              // La logique de debounce est dans le service
              temperatureService.setTemperature(value);
            },
          ),
        ],
      ),
    );
  }
}
```

## 5. Logique de Température – `temperature_service.dart`

Ce service spécifique gère l'état de la température (actuelle et consigne) et orchestre les communications MQTT et Supabase pour cette fonctionnalité.

**Extrait de code – Définition de la consigne de température :**
```dart
// Fichier: lib/services/temperature_service.dart

class TemperatureService extends ChangeNotifier {
  final MqttService _mqttService;
  final SupabaseClient _supabase;
  final String _roomId;
  Timer? _debounce;

  void setTemperature(double newTemperature) {
    // Applique un debounce pour ne pas surcharger le réseau
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final topic = 'thermivo/room/$_roomId/temperature/set';
      final payload = '{"value": $newTemperature}';
      _mqttService.publish(topic, payload);

      // Historise la commande dans Supabase
      _supabase.from('temperature_history').insert({
        'room_id': _roomId,
        'temperature': newTemperature
      });
    });
  }
  // ...
}
```

## 6. Schéma logique de fonctionnement

Le flux de données pour modifier la température est le suivant :

1.  **Utilisateur** → Interagit avec le `Slider` sur `room_detail_page.dart`.
2.  **UI (Widget)** → Appelle la méthode `setTemperature()` du `TemperatureService`.
3.  **Service** → Applique un *debounce*.
4.  **Service** → Appelle `publish()` sur le `MqttService` pour envoyer la commande MQTT.
5.  **Service** → Envoie la nouvelle valeur à Supabase pour l'historique.
6.  **Équipement (Capteur/Actionneur)** → Reçoit la commande, ajuste son état et publie la nouvelle température sur un topic d'état (ex: `.../state`).
7.  **MqttService** → Reçoit le message sur le topic d'état.
8.  **Service** → Met à jour son état interne (`currentTemperature`).
9.  **Service** → Appelle `notifyListeners()`.
10. **UI (Widget)** → Se reconstruit automatiquement pour afficher la nouvelle température.

## 7. Diagramme de Séquence : Modification de la Température

Ce diagramme décrit le flux de communication entre les composants lorsqu'un utilisateur modifie la température.

*   **Acteurs / Composants :**
    *   `Utilisateur`
    *   `UI (Widget Flutter)`
    *   `TemperatureService`
    *   `MqttService`
    *   `SupabaseClient`
    *   `Broker MQTT` (externe)
    *   `Backend Supabase` (externe)

*   **Séquence des actions :**
    1.  `Utilisateur` -> Interagit avec le `Slider` sur l'**UI**.
    2.  `UI (Widget Flutter)` -> Appelle `setTemperature(newTemp)` sur le **TemperatureService**.
    3.  `TemperatureService` -> (Après debounce) Appelle `publish(topic, payload)` sur le **MqttService**.
    4.  `TemperatureService` -> Appelle `insert(data)` sur le **SupabaseClient** pour l'historisation.
    5.  `MqttService` -> Envoie le message au **Broker MQTT**.
    6.  `SupabaseClient` -> Envoie la requête d'insertion au **Backend Supabase**.
    7.  *... l'équipement distant met à jour son état ...*
    8.  `Broker MQTT` -> Envoie le message de confirmation du nouvel état à l'application.
    9.  `MqttService` -> Reçoit le message et notifie le **TemperatureService**.
    10. `TemperatureService` -> Met à jour son état interne et notifie l'**UI (Widget Flutter)**.
    11. `UI (Widget Flutter)` -> Se reconstruit pour afficher la nouvelle température à l'**Utilisateur**.

## Conclusion

Ce projet démontre la capacité de Flutter à construire des applications IoT professionnelles et complexes. En combinant un backend moderne comme Supabase avec le protocole temps réel MQTT, Thermivo offre une solution de supervision à distance qui est à la fois performante, scalable et maintenable, répondant ainsi aux exigences du marché du *Smart Building*.
