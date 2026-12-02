import 'package:supabase_flutter/supabase_flutter.dart';

/// AUTHENTICATION = "Who are you?"
/// Everything about signing up, logging in and logging out lives here.
class AuthService {
  final _auth = Supabase.instance.client.auth;

  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    await _auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName}, // saved into the profiles table by our trigger
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
