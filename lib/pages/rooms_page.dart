import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thermivo_app/pages/auth_page.dart';
import '../models/building.dart';
import '../models/room.dart';
import '../services/auth_service.dart';
import '../services/mqtt_service.dart';
import '../services/room_service.dart';
import '../services/temperature_service.dart';

// --------------------------------------------------------------------------
// Page principale qui affiche la liste des pièces
// --------------------------------------------------------------------------
class RoomsPage extends StatefulWidget {
  final Building building;

  const RoomsPage({super.key, required this.building});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  final MqttService _mqttService = MqttService();
  // Un map pour garder un service par pièce
  final Map<String, TemperatureService> _roomServices = {};

  @override
  void initState() {
    super.initState();
    _connectAndSetupServices();
  }

  Future<void> _connectAndSetupServices() async {
    // On se connecte une seule fois au broker MQTT
    await _mqttService.connect();

    // Pour chaque pièce existante, on crée son propre TemperatureService
    for (final room in widget.building.rooms) {
      _setupServiceForRoom(room);
    }
    // On rafraîchit l'UI une fois que tout est prêt
    setState(() {});
  }

  // Crée et configure le service pour une pièce donnée
  void _setupServiceForRoom(Room room) {
    final tempService = TemperatureService(
      mqttService: _mqttService,
      supabaseClient: Supabase.instance.client,
      roomId: room.id,
      initialTemperature: room.temperature ?? 22.0, // Température initiale
    );
    _roomServices[room.id] = tempService;
  }

  @override
  void dispose() {
    // On nettoie tous les services avant de quitter la page
    for (final service in _roomServices.values) {
      service.dispose();
    }
    _mqttService.disconnect();
    super.dispose();
  }

  Future<void> addRoom() async {
    final textController = TextEditingController();

    final roomName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nom de la pièce'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, null),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, textController.text),
            child: const Text('Créer'),
          ),
        ],
      ),
    );

    if (roomName == null || roomName.isEmpty) return;

    final newRoom = await RoomService.addRoomWithTemp(
      buildingId: widget.building.id,
      name: roomName,
      buildingTemp: widget.building.temperature ?? 22,
    );

    // On crée et configure le service pour la NOUVELLE pièce
    _setupServiceForRoom(newRoom);

    // On met à jour l'UI
    setState(() {
      widget.building.rooms.add(newRoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rooms = widget.building.rooms;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pièces - ${widget.building.name}'),
        backgroundColor: const Color(0xFFF59E0B),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AuthPage()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff3b5fc0),
        onPressed: addRoom,
        child: const Icon(Icons.add),
      ),
      body: rooms.isEmpty
          ? const Center(child: Text('Aucune pièce pour ce bâtiment'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                final service = _roomServices[room.id];

                if (service == null) {
                  // Cas de sécurité, si le service n'est pas encore prêt
                  return const Card(child: ListTile(title: Text("Chargement de la pièce...")));
                }

                // On fournit le service à notre widget RoomCard
                return ChangeNotifierProvider.value(
                  value: service,
                  child: RoomCard(room: room),
                );
              },
            ),
    );
  }
}

// --------------------------------------------------------------------------
// Nouveau Widget pour afficher UNE SEULE pièce
// --------------------------------------------------------------------------
class RoomCard extends StatelessWidget {
  final Room room;

  const RoomCard({super.key, required this.room});

  Color getTempColor(double temp) {
    if (temp >= 24) return const Color(0xFFF59E0B);
    if (temp <= 18) return const Color(0xff3b5fc0);
    return const Color(0xFFFFD166);
  }

  @override
  Widget build(BuildContext context) {
    // On utilise context.watch pour écouter les changements du service
    final tempService = context.watch<TemperatureService>();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            // -- Affichage de l'état actuel --
            ListTile(
              leading: Icon(Icons.thermostat, color: getTempColor(tempService.currentTemperature)),
              title: Text(room.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: Text('Actuellement : ${tempService.currentTemperature.toStringAsFixed(1)} °C'),
            ),

            // -- Contrôle de l'état désiré --
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  const Text('Cible:', style: TextStyle(color: Colors.grey)),
                  Expanded(
                    child: Slider(
                      min: 15,
                      max: 30,
                      divisions: 30, // Pour un effet "cran par cran"
                      label: tempService.targetTemperature.toStringAsFixed(1),
                      value: tempService.targetTemperature,
                      onChanged: (newValue) {
                        // Quand l'utilisateur bouge le slider...
                        tempService.setTargetTemperature(newValue);
                      },
                    ),
                  ),
                  Text('${tempService.targetTemperature.toStringAsFixed(1)}°', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
