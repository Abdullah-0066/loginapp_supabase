import 'package:supabase_flutter/supabase_flutter.dart';

/// AUTHORIZATION = "What are you allowed to do?"
/// We read the user's role ('user' or 'admin') from the profiles table.
class ProfileService {
  final _db = Supabase.instance.client;

  Future<String> getMyRole() async {
    final userId = _db.auth.currentUser!.id;
    final row = await _db
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .single();
    return row['role'] as String;
  }

  /// Admin only. A normal user calling this gets back ONLY their own row,
  /// because the database (RLS) blocks the rest - not the Flutter code.
  Future<List<Map<String, dynamic>>> getAllProfiles() async {
    return await _db.from('profiles').select().order('created_at');
  }
}
