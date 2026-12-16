import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/settings_provider.dart';
import '../theme/ergon_theme.dart';
import '../widgets/ergon_brand_art.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final auth = context.watch<app.AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.currentUser;
    final displayName = user?.displayName?.trim();
    final title = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : 'Pengguna';
    final initial = title.characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildProfileCard(title, user?.email ?? '', initial, colors),
          const SectionHeader(label: 'Pengaturan'),
          const SizedBox(height: 6),
          _buildSettingsCard(settings, colors),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context, colors),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.danger,
              backgroundColor: colors.dangerSoft,
              side: BorderSide(color: colors.dangerBorder),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar dari Akun'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
    String name,
    String email,
    String initial,
    ErgonColors colors,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(top: 0, right: 0, child: ErgonCornerTrim()),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.brandSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.brandBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.brand,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.ink,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(SettingsProvider settings, ErgonColors colors) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            title: Text(
              'Mode Gelap',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            subtitle: Text(
              'Tersinkron ke akun',
              style: TextStyle(fontSize: 12, color: colors.inkMuted),
            ),
            secondary: Icon(
              Icons.dark_mode_outlined,
              color: colors.inkSecondary,
            ),
            activeThumbColor: colors.brand,
            value: settings.isDarkMode,
            onChanged: (val) => settings.setDarkMode(val),
          ),
          Divider(height: 1, color: colors.border),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: Icon(Icons.alarm_outlined, color: colors.inkSecondary),
            title: Text(
              'Default Pengingat',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            subtitle: Text(
              'Sebelum deadline',
              style: TextStyle(fontSize: 12, color: colors.inkMuted),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButton<int>(
                value: settings.defaultReminderMinutes,
                underline: const SizedBox(),
                isDense: true,
                style: ErgonTheme.tabular(
                  TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.ink,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 5, child: Text('5 mnt')),
                  DropdownMenuItem(value: 10, child: Text('10 mnt')),
                  DropdownMenuItem(value: 30, child: Text('30 mnt')),
                  DropdownMenuItem(value: 60, child: Text('60 mnt')),
                ],
                onChanged: (val) {
                  if (val != null) settings.setDefaultReminderMinutes(val);
                },
              ),
            ),
          ),
          Divider(height: 1, color: colors.border),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: Icon(
              Icons.notifications_active_outlined,
              color: colors.inkSecondary,
            ),
            title: Text(
              'Status Notifikasi',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            subtitle: Text(
              'Pengingat & deadline aktif',
              style: TextStyle(
                fontSize: 12,
                color: colors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.successSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Aktif',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: colors.success,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, ErgonColors colors) {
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
            style: FilledButton.styleFrom(backgroundColor: colors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
