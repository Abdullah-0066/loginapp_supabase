import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../services/profile_service.dart';
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _profileService = ProfileService();
  final _notesService = NotesService();
  final _noteCtrl = TextEditingController();

  String _role = '...';
  List<Map<String, dynamic>> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEverything();
  }

  Future<void> _loadEverything() async {
    try {
      final role = await _profileService.getMyRole();
      final notes = await _notesService.getNotes();
      if (!mounted) return;
      setState(() {
        _role = role;
        _notes = notes;
        _loading = false;
      });
    } catch (e) {
      _showError('Could not load data: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addNote() async {
    final text = _noteCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      await _notesService.addNote(text);
      _noteCtrl.clear();
      await _loadEverything();
    } catch (e) {
      _showError('Could not add note: $e');
    }
  }

  Future<void> _deleteNote(int id) async {
    try {
      await _notesService.deleteNote(id);
      await _loadEverything();
    } catch (e) {
      _showError('Could not delete note: $e');
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final isAdmin = _role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          // AUTHORIZATION in the UI: only admins see this button.
          if (isAdmin)
            IconButton(
              tooltip: 'Admin panel',
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminScreen()),
              ),
            ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _authService.signOut(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Who is logged in + their role
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user?.email ?? ''),
                  subtitle: const Text('Logged in'),
                  trailing: Chip(
                    label: Text(_role.toUpperCase()),
                    backgroundColor:
                        isAdmin ? Colors.orange.shade100 : Colors.teal.shade50,
                  ),
                ),
                const Divider(),
                // Add a note
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Write a note...',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _addNote(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(onPressed: _addNote, child: const Text('Add')),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // List of notes
                Expanded(
                  child: _notes.isEmpty
                      ? const Center(child: Text('No notes yet'))
                      : RefreshIndicator(
                          onRefresh: _loadEverything,
                          child: ListView.builder(
                            itemCount: _notes.length,
                            itemBuilder: (context, i) {
                              final note = _notes[i];
                              final isMine = note['user_id'] == user?.id;
                              return ListTile(
                                leading: Icon(
                                  isMine ? Icons.note : Icons.note_outlined,
                                ),
                                title: Text(note['title'] ?? ''),
                                subtitle: Text(
                                  isMine ? 'My note' : 'Another user\'s note',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteNote(note['id'] as int),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
