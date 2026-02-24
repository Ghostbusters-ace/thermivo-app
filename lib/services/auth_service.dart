import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_manager.dart';

class AuthService {
  static final _client = SupabaseManager.client;

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<AuthResponse> register({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  static Future<void> logout() async {
    await _client.auth.signOut();
  }

  static User? get currentUser => _client.auth.currentUser;
}