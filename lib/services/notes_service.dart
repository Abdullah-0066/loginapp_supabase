import 'package:supabase_flutter/supabase_flutter.dart';

/// Our simple "API".
/// Each call becomes an HTTP request to Supabase's auto-generated REST API:
///   getNotes   ->  GET    /rest/v1/notes
///   addNote    ->  POST   /rest/v1/notes
///   deleteNote ->  DELETE /rest/v1/notes?id=eq.5
/// The logged-in user's token is sent automatically with every request.
class NotesService {
  final _db = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getNotes() async {
    // Notice: no ".eq('user_id', ...)" filter here.
    // RLS on the database decides which rows each user can see.
    return await _db
        .from('notes')
        .select()
        .order('created_at', ascending: false);
  }

  Future<void> addNote(String title) async {
    await _db.from('notes').insert({'title': title});
  }

  Future<void> deleteNote(int id) async {
    await _db.from('notes').delete().eq('id', id);
  }
}
