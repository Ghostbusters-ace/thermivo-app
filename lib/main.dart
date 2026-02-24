import 'package:flutter/material.dart';
import 'package:thermivo_app/pages/auth_page.dart';
import 'package:thermivo_app/pages/home_page.dart';
import 'package:thermivo_app/services/mqtt_service.dart';
import 'package:thermivo_app/services/supabase_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseManager.init();
  await MqttService().connect();

  runApp(const ThermivoApp());
}

class ThermivoApp extends StatelessWidget {
  const ThermivoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Thermivo MVP',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: session == null
          ? const AuthPage()
          : HomePage(),
    );
  }
}
