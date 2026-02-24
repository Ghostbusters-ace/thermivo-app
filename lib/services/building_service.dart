import 'dart:math';

import '../models/building.dart';
import '../models/room.dart';
import 'supabase_manager.dart';

class BuildingService {
  static final _client = SupabaseManager.client;
  static final _random = Random();

  // --- Fonctions utilitaires déplacées ici ---
  static double _randomBuildingTemperature({double min = 18, double max = 26}) {
    return min + _random.nextDouble() * (max - min);
  }

  static double _randomRoomOffset({double offset = 2.0}) {
    return (_random.nextDouble() * offset * 2) - offset;
  }
  // ------------------------------------------

  /// Crée un building avec 1 room par défaut
  static Future<Building> addBuilding({
    required String name,
    required String type,
    String? address,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Utilisateur non connecté');

    // Utilise la fonction locale maintenant
    final buildingTemp = _randomBuildingTemperature();

    // Créer le building
    final res = await _client.from('buildings').insert([{
      'name': name,
      'type': type,
      'address': address,
      'owner_id': user.id,
      'temperature': buildingTemp,
    }]).select().single();

    final building = Building.fromMap(res);
    building.temperature = buildingTemp;

    // Créer 1 room par défaut
    final roomTemp = buildingTemp + _randomRoomOffset();
    final roomRes = await _client.from('rooms').insert([{
      'name': 'Pièce principale',
      'floor': 1,
      'area': null,
      'building_id': building.id,
      'temperature': roomTemp,
    }]).select().single();

    final defaultRoom = Room.fromMap(roomRes)..temperature = roomTemp;
    building.rooms.add(defaultRoom);

    return building;
  }

  /// Récupère tous les buildings d'un utilisateur
  static Future<List<Building>> fetchMyBuildings() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    try {
      final res = await _client
          .from('buildings')
          .select('*, rooms(*)')
          .eq('owner_id', user.id);

      if (res is List) {
        return res.map((e) {
          final building = Building.fromMap(e as Map<String, dynamic>);
          building.temperature ??= 20;

          for (var r in building.rooms) {
            r.temperature ??= building.temperature! + _randomRoomOffset();
          }
          return building;
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Erreur lors de la récupération des buildings: $e');
      return [];
    }
  }
}
