import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/room.dart';

class RoomService {
  static final _client = Supabase.instance.client;
  static final _random = Random();

  /// Génère un offset aléatoire pour la température d'une room
  static double randomRoomOffset({double maxOffset = 2}) {
    return _random.nextDouble() * maxOffset * (_random.nextBool() ? 1 : -1);
  }

  /// Ajoute une room dans la BDD et initialise sa température selon la température du building
  static Future<Room> addRoomWithTemp({
    required String buildingId,
    required String name,
    required double buildingTemp,
  }) async {
    final temp = buildingTemp + randomRoomOffset();

    final res = await _client.from('rooms').insert({
      'name': name,
      'building_id': buildingId,
      'temperature': temp,
    }).select().single();

    return Room.fromMap(res);
  }

  /// Optionnel : récupérer toutes les rooms d'un building
  static Future<List<Room>> fetchRooms(String buildingId) async {
    final res = await _client
        .from('rooms')
        .select()
        .eq('building_id', buildingId)
        .order('name');

    if (res is List) {
      return res.map((e) => Room.fromMap(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// Modifier nom et photo
  static Future<void> updateRoom({
    required String roomId,
    String? newName,
    String? photoUrl,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Utilisateur non connecté');

    Map<String, dynamic> updates = {};
    if (newName != null) updates['name'] = newName;
    if (photoUrl != null) updates['photo_url'] = photoUrl;

    if (updates.isEmpty) return;

    await _client.from('rooms').update(updates).eq('id', roomId);
  }
}
