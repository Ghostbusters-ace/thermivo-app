import 'room.dart';

enum BuildingType { house, public, hotel, office }

class Building {
  final String id;
  final String name;
  final String? address;
  final BuildingType type;
   double? temperature;
  final List<Room> rooms;

  Building({
    required this.id,
    required this.name,
    this.address,
    required this.type,
    this.temperature,
    this.rooms = const [],
  });

  // 🔁 Supabase → Flutter
  factory Building.fromMap(Map<String, dynamic> map) {
    return Building(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      type: BuildingType.values.firstWhere(
            (e) => e.name == map['type'],
        orElse: () => BuildingType.house,
      ),
      temperature: map['temperature'] != null
          ? double.tryParse(map['temperature'].toString())
          : null,
      rooms: map['rooms'] != null
          ? List<Map<String, dynamic>>.from(map['rooms'])
          .map((r) => Room.fromMap(r))
          .toList()
          : [],
    );
  }

  // 🔁 Flutter → Supabase
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'type': type.name,
      'temperature': temperature,
    };
  }
}
