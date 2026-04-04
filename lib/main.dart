import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/local_database.dart';
import 'core/providers/auth_provider.dart';
import 'core/models/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the local database and seed default owner if needed
  final db = LocalDatabase();
  await _seedDefaultOwner(db);

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
      ],
      child: const PastilPosApp(),
    ),
  );
}

/// Seeds default accounts if no users exist.
/// Owner PIN: 1234, Cashier PIN: 5678, Kitchen PIN: 9012
Future<void> _seedDefaultOwner(LocalDatabase db) async {
  final users = await db.getAllUsers();
  if (users.isEmpty) {
    final notifier = AuthNotifier(db);
    await notifier.createUser(
      name: 'Owner',
      pin: '1234',
      role: UserRole.owner,
    );
    await notifier.createUser(
      name: 'Cashier',
      pin: '5678',
      role: UserRole.cashier,
    );
    await notifier.createUser(
      name: 'Kitchen',
      pin: '9012',
      role: UserRole.kitchen,
    );
  }
}
