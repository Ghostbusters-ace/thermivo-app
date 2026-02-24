import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:thermivo_app/pages/auth_page.dart';
import '../models/building.dart';
import '../models/room.dart';
import '../services/auth_service.dart';
import '../services/mqtt_service.dart';
import '../services/room_service.dart';
import '../services/temperature_service.dart';

class RoomsPage extends StatefulWidget {
  final Building building;

  const RoomsPage({super.key, required this.building});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  late Timer _timer;
  final MqttService mqttService = MqttService();


  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() {}); // redraw pour mettre à jour les températures
    });

    mqttService.connect();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  double mapFanToTemperature(double baseTemp, double fanPercent) {
    // Exemple simple : chaque % du fan réduit la température d'un petit facteur
    final delta = (fanPercent / 100) * 2; // max -2°C si fan 100%
    return baseTemp - delta;
  }

  Future<void> ensureMqttConnected() async {
    if (mqttService.client.connectionStatus?.state !=
        MqttConnectionState.connected) {
      print('🔄 MQTT pas connecté, tentative de connexion...');
      await MqttService().connect();
    }
  }

  Future<void> addRoom() async {
    final textController = TextEditingController();

    // 1️⃣ Demande du nom de la room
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

    // 2️⃣ Crée la room en BDD
    final newRoom = await RoomService.addRoomWithTemp(
      buildingId: widget.building.id,
      name: roomName,
      buildingTemp: widget.building.temperature ?? 22,
    );

    // ⚡ Assure que MQTT est connecté
    await ensureMqttConnected();

    // 3️⃣ Publie la température initiale et fanPercent
    mqttService.publish(
      'thermivo/room/${newRoom.id}/temperature',
      newRoom.temperature!.toStringAsFixed(1),
    );

    mqttService.publish('thermivo/room/${newRoom.id}/fan', '0');

    // 4️⃣ S’abonner aux topics MQTT
    mqttService.subscribe('thermivo/room/${newRoom.id}/temperature', (value) {
      setState(() {
        newRoom.temperature = double.tryParse(value) ?? newRoom.temperature;
      });
    });

    mqttService.subscribe('thermivo/room/${newRoom.id}/fan', (value) {
      setState(() {
        newRoom.fanPercent = double.tryParse(value) ?? 0;
        newRoom.temperature = mapFanToTemperature(
          newRoom.temperature!,
          newRoom.fanPercent!,
        );
      });
    });

    // 5️⃣ Ajouter la room à l’UI
    setState(() {
      widget.building.rooms.add(newRoom);
    });
  }
  double mapTemperatureToFan(double temperature) {
    // Exemple simple : plus il fait chaud, plus le fan tourne
    // On suppose que baseTemp = 22°C = 0%, 30°C = 100%
    const baseTemp = 22.0;
    const maxTemp = 30.0;

    double percent = ((temperature - baseTemp) / (maxTemp - baseTemp)) * 100;

    if (percent < 0) percent = 0;
    if (percent > 100) percent = 100;

    return percent;
  }


  void editTemperature(Room room) async {

    final textController = TextEditingController(
      text: room.temperature?.toStringAsFixed(1) ?? '22',
    );

    final newTempStr = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Modifier la température de ${room.name}'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: '°C'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, textController.text),
            child: const Text('Valider'),
          ),
        ],
      ),
    );

    if (newTempStr != null) {
      final newTemp = double.tryParse(newTempStr);
      if (newTemp != null) {
        setState(() => room.temperature = newTemp);

        final percent = mapTemperatureToFan(newTemp);
        room.fanPercent = percent;
        await mqttService.connect();

        // 🔹 Publish MQTT avec if/else propre
        if (mqttService.client.connectionStatus?.state ==
            MqttConnectionState.connected) {
          mqttService.publish(
            room.mqttTopic,
            newTemp.toStringAsFixed(1),
          );
          mqttService.publish(
            'thermivo/room/room_1/fan',
            percent.toStringAsFixed(0),
          );
          mqttService.publish(
            'thermivo/room/room_1/temperature/fan',
            percent.toStringAsFixed(0),
          );
          print('✅ Température publiée sur MQTT pour ${room.name}');
        } else {
          print('⚠ MQTT pas connecté, tentative de reconnexion...');
          try {
            await mqttService.connect();
            if (mqttService.client.connectionStatus?.state ==
                MqttConnectionState.connected) {
              mqttService.publish(room.mqttTopic, newTemp.toStringAsFixed(1));
              print(
                '✅ Température publiée après reconnexion pour ${room.name}',
              );
            } else {
              print('❌ Impossible de publier, MQTT toujours déconnecté');
            }
          } catch (e) {
            print('❌ Erreur lors de la reconnexion MQTT: $e');
          }
        }
      }
    }
  }

  Color getTempColor(double temp) {
    if (temp >= 24) {
      return const Color(0xFFF59E0B); // chaud → orange
    } else if (temp <= 18) {
      return const Color(0xff3b5fc0); // froid → bleu
    } else {
      return const Color(0xFFFFD166); // moyen → jaune clair
    }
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
          ? const Center(
              child: Text(
                'Aucune pièce pour ce bâtiment',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.thermostat, color: Colors.orange),
                    title: Text(
                      room.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(
                          Icons.thermostat,
                          color: getTempColor(room.temperature ?? 22),
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${room.temperature?.toStringAsFixed(1) ?? "–"} °C',
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => editTemperature(room),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
