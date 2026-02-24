import 'package:flutter/material.dart';
import 'package:thermivo_app/pages/auth_page.dart';
import 'package:thermivo_app/services/auth_service.dart';
import '../models/building.dart';
import '../services/building_service.dart';
import 'add_building_page.dart';
import 'rooms_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Building>? buildings;

  @override
  void initState() {
    super.initState();
    loadBuildings();
  }

  Future<void> loadBuildings() async {
    final data = await BuildingService.fetchMyBuildings();
    setState(() => buildings = data);
  }

  IconData getIcon(BuildingType type) {
    switch (type) {
      case BuildingType.house:
        return Icons.home;
      //case BuildingType.public: return Icons.apartment;
      case BuildingType.hotel:
        return Icons.hotel;
      case BuildingType.public:
        return Icons.account_balance;
      case BuildingType.office:
        return Icons.business;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Propriétés Thermivo'),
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
      body: buildings == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: ListView.builder(
                itemCount: buildings?.length ?? 0,
                itemBuilder: (context, index) {
                  final building = buildings?[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: Icon(
                        getIcon(building!.type),
                        size: 40,
                        color: (building.type == BuildingType.house || building.type == BuildingType.hotel)
                          ? Color(0xff3b5fc0)
                          : Color(0xff60a5fa),
                      ),
                      title: Text(
                        building.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text('${building.rooms.length} pièces'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RoomsPage(building: building),
                          ),
                        );
                        if (updated == true) {
                          setState(() {});
                        }
                      },
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBuildingPage()),
          );
        },
        backgroundColor: const Color(0xff3b5fc0),
        child: const Icon(Icons.add),
      ),
    );
  }
}
