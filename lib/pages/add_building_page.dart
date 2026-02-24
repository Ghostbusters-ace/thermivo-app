import 'package:flutter/material.dart';
import 'package:thermivo_app/models/building.dart';

import '../services/building_service.dart';

class AddBuildingPage extends StatefulWidget {
  const AddBuildingPage({super.key});

  @override
  State<AddBuildingPage> createState() => _AddBuildingPageState();
}

class _AddBuildingPageState extends State<AddBuildingPage> {
  BuildingType selectedType = BuildingType.house;

  final nameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> save() async {
    if (nameCtrl.text.isEmpty) {
      setState(() => error = 'Nom du bâtiment requis');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      await BuildingService.addBuilding(
        name: nameCtrl.text.trim(),
        address: addressCtrl.text.trim().isEmpty
            ? null
            : addressCtrl.text.trim(),
        type: selectedType.name,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => error = 'Erreur lors de la création');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau bâtiment')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nom du bâtiment'),
            ),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Adresse'),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            DropdownButtonFormField<BuildingType>(
              decoration: const InputDecoration(labelText: 'Type de bâtiment'),
              initialValue: selectedType,
              items: BuildingType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedType = value);
                }
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading ? null : save,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }
}
