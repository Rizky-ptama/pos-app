import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/core/providers/theme_provider.dart';
import 'package:pos_app/features/auth/presentation/providers/auth_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          children: [
            // Profile Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingL),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: theme.colorScheme.primary,
                      backgroundImage: user?.photoUrl != null
                          ? NetworkImage(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? Text(
                              user?.name.substring(0, 1).toUpperCase() ?? 'U',
                              style: theme.textTheme.headlineLarge?.copyWith(
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'User',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'user@example.com',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (user?.storeName != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.store,
                              size: 16,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user!.storeName!,
                              style: TextStyle(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Store Info
            if (user?.storeName != null) ...[
              _buildSectionTitle(theme, 'Informasi Usaha'),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.store),
                      title: const Text('Nama Toko'),
                      subtitle: Text(user?.storeName ?? '-'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.category),
                      title: const Text('Jenis Usaha'),
                      subtitle: Text(user?.businessType ?? '-'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text('Nomor HP'),
                      subtitle: Text(user?.phone ?? '-'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.location_on),
                      title: const Text('Alamat'),
                      subtitle: Text(user?.address ?? '-'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Settings
            _buildSectionTitle(theme, 'Pengaturan'),
            const SizedBox(height: 12),

            // Theme Setting
            Card(
              child: ListTile(
                leading: Icon(
                  themeMode == AppThemeMode.dark
                      ? Icons.dark_mode
                      : themeMode == AppThemeMode.light
                          ? Icons.light_mode
                          : Icons.brightness_auto,
                ),
                title: const Text('Tema'),
                subtitle: Text(
                  themeMode == AppThemeMode.dark
                      ? 'Gelap'
                      : themeMode == AppThemeMode.light
                          ? 'Terang'
                          : 'Sistem',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeBottomSheet(context, ref),
              ),
            ),
            const SizedBox(height: 8),

            // Store Settings
            Card(
              child: ListTile(
                leading: const Icon(Icons.store),
                title: const Text('Pengaturan Toko'),
                subtitle: const Text('Ubah data toko Anda'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // TODO: Navigate to store settings
                },
              ),
            ),
            const SizedBox(height: 8),

            // Printer Settings
            Card(
              child: ListTile(
                leading: const Icon(Icons.print),
                title: const Text('Printer'),
                subtitle: const Text('Konfigurasi printer thermal'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // TODO: Navigate to printer settings
                },
              ),
            ),
            const SizedBox(height: 24),

            // Support
            _buildSectionTitle(theme, 'Bantuan'),
            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Bantuan & FAQ'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
            const SizedBox(height: 8),

            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang Aplikasi'),
                subtitle: Text('Versi ${AppConstants.appVersion}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final shouldSignOut = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Keluar'),
                      content:
                          const Text('Apakah Anda yakin ingin keluar dari akun?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  );

                  if (shouldSignOut == true) {
                    await ref.read(authControllerProvider.notifier).signOut();
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(color: theme.colorScheme.error),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  void _showThemeBottomSheet(BuildContext context, WidgetRef ref) {
    final themeMode = ref.read(themeModeProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              'Pilih Tema',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.brightness_auto),
              title: const Text('Ikuti Sistem'),
              trailing: themeMode == AppThemeMode.system
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text('Terang'),
              trailing: themeMode == AppThemeMode.light
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Gelap'),
              trailing: themeMode == AppThemeMode.dark
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
