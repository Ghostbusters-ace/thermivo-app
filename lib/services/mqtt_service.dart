import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  late MqttServerClient client;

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
  }

  void subscribe(String topic, void Function(String) callback) {
    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      client.updates?.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        final recMess = c[0].payload as MqttPublishMessage;
        final payload =
        MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        callback(payload);
      });
      client.subscribe(topic, MqttQos.atLeastOnce);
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
    client.disconnect();
  }
}
