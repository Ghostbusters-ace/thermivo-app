import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool loading = false;
  String? error;

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains('invalid login credentials') || msg.contains('400')) {
      return "Email ou mot de passe incorrect";
    }
    if (msg.contains('already registered')) {
      return "Cet email est déjà utilisé";
    }

    return "Une erreur est survenue, veuillez réessayer";
  }

  Future<void> login() async {
    if (emailCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      setState(() => error = 'Email et mot de passe requis');
      return;
    }
    
    setState(() {
      loading = true;
      error = null;
    });

    try {
      await AuthService.login(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage()),
      );
    } catch (e) {
      setState(() => error = _friendlyError(e));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> register() async {
    if (emailCtrl.text.isEmpty || passwordCtrl.text.isEmpty || nameCtrl.text.isEmpty) {
      setState(() => error = 'Veuillez remplir tous les champs');
      return;
    }

    setState(() => loading = true);
    setState(() => error = null);

    try {
      await AuthService.register(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(),
        ),
      );
    } catch (e) {
      setState(() => error = _friendlyError(e));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo_thermivo.png',
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 16),
            const Text('Thermivo', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            if (!isLogin)
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom / Raison sociale',
                ),
              ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mot de passe'),
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading
                  ? null
                  : () {
                if (isLogin) {
                  login();
                } else {
                  register();
                }
              },
              child: loading
                  ? const CircularProgressIndicator()
                  : Text(isLogin ? 'Connexion' : 'Créer un compte'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: loading
                  ? null
                  : () {
                setState(() {
                  isLogin = !isLogin;
                  error = null;
                });
              },
              child: Text(
                isLogin
                    ? "Pas encore de compte ? S'inscrire"
                    : "Déjà un compte ? Se connecter",
              ),
            ),

          ],
        ),
      ),
    );
  }
}
