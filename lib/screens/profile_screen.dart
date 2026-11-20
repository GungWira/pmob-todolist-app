import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/settings_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<app.AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.currentUser;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.displayName ?? 'Pengguna',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              'Pengaturan',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Mode Gelap'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.isDarkMode,
            onChanged: (val) => settings.setDarkMode(val),
          ),
          ListTile(
            leading: const Icon(Icons.alarm_outlined),
            title: const Text('Default Pengingat'),
            subtitle: Text(
              '${settings.defaultReminderMinutes} menit sebelum deadline',
            ),
            trailing: DropdownButton<int>(
              value: settings.defaultReminderMinutes,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 5, child: Text('5 mnt')),
                DropdownMenuItem(value: 10, child: Text('10 mnt')),
                DropdownMenuItem(value: 30, child: Text('30 mnt')),
                DropdownMenuItem(value: 60, child: Text('60 mnt')),
              ],
              onChanged: (val) {
                if (val != null) {
                  settings.setDefaultReminderMinutes(val);
                }
              },
            ),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_active_outlined),
            title: Text('Status Notifikasi'),
            subtitle: Text('Pengingat dan deadline aktif'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () => _confirmSignOut(context),
            style: FilledButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              backgroundColor: theme.colorScheme.errorContainer,
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Akun'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<app.AuthProvider>().signOut();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
