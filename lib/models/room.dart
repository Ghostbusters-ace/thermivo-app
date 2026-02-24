class Room {
  final String id;
  final String name;
  final double? area;
  final int? floor;
  double? temperature;
  String? photoUrl;
  double? fanPercent;

  Room({
    required this.id,
    required this.name,
    this.area,
    this.floor,
    this.temperature,
    this.photoUrl,
    this.fanPercent
  });

  // 🔹 Topic MQTT correspondant à cette room
  String get mqttTopic {
    // Transforme "Chambre 1" → "room_1" pour le dashboard
    final numberMatch = RegExp(r'\d+').firstMatch(name);
    final number = numberMatch?.group(0) ?? id; // fallback sur id si pas de numéro
    return 'thermivo/room/room_$number/temperature';
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'],
      name: map['name'],
      area: map['area'] != null
          ? double.tryParse(map['area'].toString())
          : null,
      floor: map['floor'] != null
          ? int.tryParse(map['floor'].toString())
          : null,
      temperature: map['temperature'] != null
          ? double.tryParse(map['temperature'].toString())
          : null,
      photoUrl: map['photo_url'],
      fanPercent: map['fan_percent'] != null
          ? double.tryParse(map['fan_percent'].toString())
          : 0, // valeur par défaut 0 si absent
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'area': area,
      'floor': floor,
      'temperature': temperature,
      'photo_url': photoUrl,
      'fan_percent': fanPercent
  };
  }
}
