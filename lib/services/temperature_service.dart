import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mqtt_service.dart';

class TemperatureService extends ChangeNotifier {
  final MqttService _mqttService;
  final SupabaseClient _supabaseClient;
  final String _roomId;

  double _currentTemperature;
  double _targetTemperature;

  Timer? _debounce;

  TemperatureService({
    required MqttService mqttService,
    required SupabaseClient supabaseClient,
    required String roomId,
    required double initialTemperature,
  })  : _mqttService = mqttService,
        _supabaseClient = supabaseClient,
        _roomId = roomId,
        _currentTemperature = initialTemperature,
        _targetTemperature = initialTemperature {
    _subscribeToRoomTemperature();
  }

  // --- Getters pour l'UI ---
  double get currentTemperature => _currentTemperature;
  double get targetTemperature => _targetTemperature;

  // --- Logique d'abonnement et de mise à jour --- 

  void _subscribeToRoomTemperature() {
    // CORRECTION : On utilise le même format de topic que toi
    final topic = 'thermivo/room/$_roomId/temperature';
    _mqttService.subscribe(topic, (payload) {
      try {
        final data = jsonDecode(payload);
        final newTemp = (data['value'] as num?)?.toDouble();
        if (newTemp != null) {
          _currentTemperature = newTemp;
          _targetTemperature = newTemp;
          notifyListeners(); // Prévient l'UI de se redessiner
        }
      } catch (e) {
        print('Erreur de parsing du payload MQTT: $e');
      }
    });
  }

  // --- Actions depuis l'UI ---

  void setTargetTemperature(double newTarget) {
    _targetTemperature = newTarget;
    notifyListeners();

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _publishAndLogTemperatureChange();
    });
  }

  Future<void> _publishAndLogTemperatureChange() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    // Publier sur MQTT

    if

    final topic = 'thermivo/room/$_roomId/temperature';
    final payload = '{"value": $_targetTemperature}';
    _mqttService.publish(topic, payload);

    await _supabaseClient.from('temperature_logs').insert({
      'target_id': _roomId,
      'target_type': 'room',
      'user_id': userId,
      'old_value': _currentTemperature,
      'new_value': _targetTemperature,
      'changed_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
