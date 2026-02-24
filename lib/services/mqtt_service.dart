import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  late MqttServerClient client;
  final Map<String, void Function(String)> _topicCallbacks = {};

  Future<void> connect() async {
    client = MqttServerClient(
      'broker.mqtt-dashboard.com',
      'thermivo_${DateTime.now().millisecondsSinceEpoch}',
    );

    client.port = 1883;
    client.keepAlivePeriod = 30;
    client.logging(on: false);

    client.onDisconnected = () {
      print('❌ MQTT déconnecté');
    };

    final connMess = MqttConnectMessage()
        .withClientIdentifier(client.clientIdentifier!)
        .startClean();

    client.connectionMessage = connMess;

    await client.connect();
    print('✅ MQTT connecté');

    // On met en place UN SEUL écouteur pour tous les messages
    client.updates?.listen((List<MqttReceivedMessage<MqttMessage>> c) {
      final recMess = c[0].payload as MqttPublishMessage;
      final topic = c[0].topic;
      final payload =
          MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      // On vérifie s'il y a une fonction enregistrée pour ce topic et on l'appelle
      if (_topicCallbacks.containsKey(topic)) {
        _topicCallbacks[topic]!(payload);
      }
    });
  }

  void subscribe(String topic, void Function(String) callback) {
    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      // On enregistre la fonction à appeler pour ce topic
      _topicCallbacks[topic] = callback;
      client.subscribe(topic, MqttQos.atLeastOnce);
      print('✅ Souscrit au topic: $topic');
    } else {
      print('❌ MQTT client not connected, cannot subscribe to $topic');
    }
  }

  void publish(String topic, String payload) {
    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      final message = MqttClientPayloadBuilder();
      message.addString(payload);
      client.publishMessage(topic, MqttQos.atLeastOnce, message.payload!);
    }
  }

  void disconnect() {
    _topicCallbacks.clear(); // On nettoie les callbacks en se déconnectant
    client.disconnect();
  }
}
