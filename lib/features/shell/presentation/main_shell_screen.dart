import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/fcm_service.dart';
import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_theme.dart';
import '../../analytics/presentation/analytics_hub_tab.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../dashboard/presentation/dashboard_tab.dart';
import '../../notifications/presentation/notifications_provider.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../planning/presentation/planning_tab.dart';
import '../../transactions/presentation/quick_add_transaction_sheet.dart';
import '../../transactions/presentation/transactions_tab.dart';
import 'settings_tab.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _selectedIndex = 0;

  static const List<({String label, String title, IconData icon})> _tabs = [
    (label: 'DASHBOARD', title: 'Dashboard Home', icon: Icons.home_outlined),
    (
      label: 'TRANSAKSI',
      title: 'Riwayat Transaksi',
      icon: Icons.receipt_long_outlined
    ),
    (label: 'RENCANA', title: 'Perencanaan', icon: Icons.pie_chart_outline),
    (
      label: 'ANALITIK',
      title: 'Laporan & Analitik',
      icon: Icons.bar_chart_outlined
    ),
    (label: 'ATUR', title: 'Pengaturan', icon: Icons.tune_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final session = authState.valueOrNull;

    if (session == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentTab = _tabs[_selectedIndex];
    final themeMode = ref.watch(themeModeProvider);
    final unreadCount =
        ref.watch(notificationsControllerProvider).valueOrNull?.unreadCount ??
            0;

    ref.listen<FcmBannerPayload?>(fcmForegroundMessageProvider, (prev, next) {
      if (next != null && next != prev && mounted) {
        ref.invalidate(notificationsControllerProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: c.secondaryYellow,
            behavior: SnackBarBehavior.floating,
            shape: Border.all(color: c.border, width: 2.5),
            content: Text(
              '${next.title}: ${next.body}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: c.onSecondaryYellow,
              ),
            ),
            action: SnackBarAction(
              label: 'LIHAT',
              textColor: c.primaryRed,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.primaryRed,
                border: Border.all(color: c.border, width: 2.5),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: c.secondaryYellow,
                  border: Border.all(color: c.border, width: 1.5),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KRONO',
                    style:
                        theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                  ),
                  Text(
                    currentTab.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: c.ink,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pusat Notifikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: c.surfaceCard,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    size: 18,
                    color: c.ink,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: c.primaryRed,
                        border: Border.all(color: c.border, width: 1.5),
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Kelola Kategori',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoriesScreen(),
                ),
              );
            },
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.surfaceCard,
                border: Border.all(color: c.border, width: 2),
              ),
              child: Icon(Icons.category_outlined, size: 18, color: c.ink),
            ),
          ),
          IconButton(
            tooltip: 'Ganti Tema Light/Dark',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.surfaceCard,
                border: Border.all(color: c.border, width: 2),
              ),
              child: Icon(
                themeMode == ThemeMode.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
                size: 18,
                color: c.ink,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedIndex = 4),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.tertiaryBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  session.user.name.isNotEmpty
                      ? session.user.name[0].toUpperCase()
                      : 'U',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: c.onTertiaryBlue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: () => showQuickAddTransactionSheet(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.primaryRed,
            border: Border.all(color: c.border, width: 3),
            boxShadow: [
              BoxShadow(color: c.shadow, offset: const Offset(4, 4)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: c.onPrimaryRed, size: 22),
              const SizedBox(width: 6),
              Text(
                'CATAT',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: c.onPrimaryRed,
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardTab(
            session: session,
            onViewAllTransactions: () => setState(() => _selectedIndex = 1),
            onOpenPlanning: () => setState(() => _selectedIndex = 2),
          ),
          const TransactionsTab(),
          const PlanningTab(),
          const AnalyticsHubTab(),
          SettingsTab(session: session),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surfaceCard,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 74,
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final item = _tabs[index];
                final active = _selectedIndex == index;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedIndex = index),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active ? c.secondaryYellow : Colors.transparent,
                          border: active
                              ? Border.all(color: c.border, width: 2)
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.icon,
                              size: 22,
                              color: active ? c.onSecondaryYellow : c.inkMuted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: active ? c.onSecondaryYellow : c.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
