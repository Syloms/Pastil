import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/connectivity_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final connectivity = ref.watch(connectivityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User info
          Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  authState.currentUser?.name.isNotEmpty == true
                      ? authState.currentUser!.name[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(authState.currentUser?.name ?? 'Unknown'),
              subtitle: Text('Role: ${authState.currentUser?.role.name ?? 'N/A'}'),
            ),
          ),
          const SizedBox(height: 16),

          // Connectivity status
          Card(
            child: ListTile(
              leading: Icon(
                connectivity == AppConnectivity.online
                    ? Icons.cloud_done
                    : connectivity == AppConnectivity.lanOnly
                        ? Icons.wifi
                        : Icons.cloud_off,
                color: connectivity == AppConnectivity.online
                    ? Colors.green
                    : connectivity == AppConnectivity.lanOnly
                        ? Colors.orange
                        : Colors.red,
              ),
              title: const Text('Connection Status'),
              subtitle: Text(
                connectivity == AppConnectivity.online
                    ? 'Online - Syncing with cloud'
                    : connectivity == AppConnectivity.lanOnly
                        ? 'LAN Only - Local network active'
                        : 'Offline - Data saved locally',
              ),
            ),
          ),
          const SizedBox(height: 16),

          // App info
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Pastil POS'),
                  subtitle: Text('Version 1.0.0'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Logout
          ElevatedButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
