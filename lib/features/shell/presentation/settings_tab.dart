import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_theme.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../wallets/presentation/wallets_provider.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key, required this.session});

  final AuthSessionEntity session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final wallets = ref.watch(walletsProvider);

    final bankBalance =
        wallets.where((w) => w.isBank).firstOrNull?.currentBalance ?? 0;
    final cashBalance =
        wallets.where((w) => w.isCash).firstOrNull?.currentBalance ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // User Profile Header Card matching profile_settings/screen.png
        BauhausCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -4,
                      left: -4,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: c.secondaryYellow,
                          border: Border.all(color: c.border, width: 2),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -2,
                      right: -2,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: c.primaryRed,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.border, width: 2),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            color: c.tertiaryBlue,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border, width: 2.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _initials(session.user.name),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: c.onTertiaryBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KRONO ID // ${session.user.id.toString().padLeft(4, '0')}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.user.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session.user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    BauhausBadge(
                      label: session.user.isActive ? 'AKUN AKTIF' : 'NONAKTIF',
                      backgroundColor: c.tertiaryBlue,
                      foregroundColor: c.onTertiaryBlue,
                      shape: BauhausBadgeShape.circle,
                      shapeColor: c.secondaryYellow,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Theme Switcher (Light / Dark Mode)
        InkWell(
          onTap: () => ref.read(themeModeProvider.notifier).toggle(),
          child: BauhausCard(
            showShadow: false,
            borderWidth: 2.5,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: c.ink,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: c.surface,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MODE TAMPILAN (LIGHT / DARK)',
                        style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isDark
                            ? 'Bauhaus Dark Mode Aktif'
                            : 'Bauhaus Light Mode Aktif',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 50,
                  height: 28,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? c.secondaryYellow : c.surfaceContainer,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  alignment:
                      isDark ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 18,
                    height: 18,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Custom Categories & Subcategories Manager (Feature #2)
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CategoriesScreen(),
              ),
            );
          },
          child: BauhausCard(
            showShadow: false,
            borderWidth: 2.5,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: c.tertiaryBlue,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.category_outlined,
                    color: c.onTertiaryBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KATEGORI & SUBKATEGORI',
                        style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kustomisasi nama, ikon, & warna kategori',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: c.ink),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Linked Wallets (Bank & Tunai)
        BauhausCard(
          showShadow: false,
          borderWidth: 2.5,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.primaryRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border, width: 2),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.account_balance_wallet,
                  color: c.onPrimaryRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DOMPET TERHUBUNG',
                      style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bank: ${IdrFormatter.format(bankBalance)} • Tunai: ${IdrFormatter.format(cashBalance)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Currency Lock Info
        BauhausCard(
          showShadow: false,
          borderWidth: 2.5,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                width: 42,
                height: 42,
                child: Center(
                  child: BauhausPrimitiveIcon(
                    shape: BauhausBadgeShape.triangle,
                    color: c.secondaryYellow,
                    borderColor: c.border,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MATA UANG & FORMAT (IDR)',
                      style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rupiah Indonesia tanpa desimal (Rp 50.000)',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Sign Out Button
        BauhausButton(
          label: 'SIGN OUT',
          leadingIcon: Icons.logout,
          variant: BauhausButtonVariant.primary,
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).logout();
          },
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
