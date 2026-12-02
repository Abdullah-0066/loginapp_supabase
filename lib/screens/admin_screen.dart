import 'package:flutter/material.dart';

import '../services/profile_service.dart';

/// Only admins reach this screen from the UI.
/// But the REAL protection is in the database (RLS):
/// even if a normal user opened this screen, they would only see their own row.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<Map<String, dynamic>>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = ProfileService().getAllProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin: all users')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final users = snapshot.data ?? [];
          return ListView.separated(
            itemCount: users.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final u = users[i];
              final isAdmin = u['role'] == 'admin';
              return ListTile(
                leading: Icon(isAdmin ? Icons.shield : Icons.person),
                title: Text(u['full_name'] ?? '(no name)'),
                subtitle: Text(u['email'] ?? ''),
                trailing: Chip(label: Text((u['role'] as String).toUpperCase())),
              );
            },
          );
        },
      ),
    );
  }
}
