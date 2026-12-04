import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../../core/theme/bauhaus_widgets.dart';
import 'notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final feedAsync = ref.watch(notificationsControllerProvider);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KRONO // ALERTS',
              style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
            ),
            Text(
              'Pusat Notifikasi',
              style: theme.textTheme.headlineSmall?.copyWith(color: c.ink),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsControllerProvider.notifier).markAllRead(),
            child: Text(
              'BACA SEMUA',
              style: theme.textTheme.labelSmall?.copyWith(
                color: c.tertiaryBlue,
              ),
            ),
          ),
        ],
      ),
      body: feedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal memuat: $err')),
        data: (feed) {
          if (feed.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: BauhausCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BauhausPrimitiveIcon(
                        shape: BauhausBadgeShape.circle,
                        color: c.secondaryYellow,
                        borderColor: c.border,
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'BELUM ADA NOTIFIKASI',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Peringatan anggaran (75%/90%/100%) dan pengingat tagihan akan muncul di sini.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(notificationsControllerProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: feed.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = feed.items[index];
                final accent = _accentForType(item.type, c);
                return InkWell(
                  onTap: () {
                    if (!item.isRead) {
                      ref
                          .read(notificationsControllerProvider.notifier)
                          .markRead(item.id);
                    }
                  },
                  child: BauhausCard(
                    showShadow: !item.isRead,
                    leftStripeColor: accent,
                    backgroundColor:
                        item.isRead ? c.surfaceContainer : c.surfaceCard,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            BauhausBadge(
                              label: _labelForType(item.type),
                              backgroundColor: accent,
                              foregroundColor: accent.computeLuminance() > 0.45
                                  ? Colors.black
                                  : Colors.white,
                            ),
                            if (!item.isRead)
                              BauhausBadge(
                                label: 'BARU',
                                backgroundColor: c.ink,
                                foregroundColor: c.surface,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.title,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.body,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Color _accentForType(String type, BauhausColors c) {
    if (type.contains('100')) return c.primaryRed;
    if (type.contains('90')) return const Color(0xFFD95D39);
    if (type.contains('75')) return c.secondaryYellow;
    if (type == 'bill_reminder' || type == 'debt_reminder') return c.tertiaryBlue;
    return c.ink;
  }

  String _labelForType(String type) {
    return switch (type) {
      'budget_warning_75' => 'WASPADA 75%',
      'budget_critical_90' => 'KRITIS 90%',
      'budget_exceeded_100' => 'MELEWATI BATAS',
      'bill_reminder' => 'TAGIHAN',
      'debt_reminder' => 'UTANG/PIUTANG',
      _ => 'INFO',
    };
  }
}
