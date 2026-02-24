import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class TemperatureService {
  static final _random = Random();

  /// Génère une température aléatoire pour un building
  static double randomBuildingTemperature({double min = 18, double max = 26}) {
    return min + _random.nextDouble() * (max - min);
  }

  /// Offset aléatoire pour les rooms ±2°C par défaut
  static double randomRoomOffset({double maxOffset = 2}) {
    return _random.nextDouble() * maxOffset * (_random.nextBool() ? 1 : -1);
  }

  /// Modifier température et enregistrer le log
  static Future<void> changeTemperature({
    required String targetId,
    required String targetType,
    required double newValue,
  }) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('Utilisateur non connecté');

    final table = targetType == 'building' ? 'buildings' : 'rooms';
    final res = await client.from(table).select('temperature').eq('id', targetId).single();
    final oldValue = (res['temperature'] as num?)?.toDouble() ?? newValue;

    // Update température
    await client.from(table).update({'temperature': newValue}).eq('id', targetId);

    // Log
    await client.from('temperature_logs').insert({
      'target_id': targetId,
      'target_type': targetType,
      'user_id': userId,
      'old_value': oldValue,
      'new_value': newValue,
      'changed_at': DateTime.now().toIso8601String(),
    });

    // Ajouter notification pour le gestionnaire
    await client.from('notifications').insert({
      'building_id': targetType == 'building' ? targetId : null,
      'room_id': targetType == 'room' ? targetId : null,
      'user_id': userId,
      'message': 'Nouvelle demande de changement de température: ${oldValue.toStringAsFixed(1)} → ${newValue.toStringAsFixed(1)} °C',
      'read': false,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
