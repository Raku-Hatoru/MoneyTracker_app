import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../../core/theme/bauhaus_widgets.dart';
import '../data/analytics_repository.dart';
import 'widgets/anomaly_list_card.dart';
import 'widgets/cashflow_projection_card.dart';
import 'widgets/health_score_card.dart';
import 'widgets/insights_feed_section.dart';
import 'widgets/latte_factor_card.dart';
import 'widgets/subscription_detector_card.dart';

class AnalyticsOverviewScreen extends ConsumerWidget {
  const AnalyticsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final overviewAsync = ref.watch(analyticsOverviewControllerProvider);

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(analyticsOverviewControllerProvider.notifier).refresh(),
      child: overviewAsync.when(
        loading: () => ListView(
          children: const [
            Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
        error: (err, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            BauhausCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ANALITIK BELUM TERSEDIA',
                      style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(err.toString(), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  BauhausButton(
                    label: 'COBA LAGI',
                    onPressed: () => ref
                        .read(analyticsOverviewControllerProvider.notifier)
                        .refresh(),
                  ),
                ],
              ),
            ),
          ],
        ),
        data: (payload) {
          if (payload == null) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                BauhausCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      BauhausPrimitiveIcon(
                        shape: BauhausBadgeShape.triangle,
                        color: c.secondaryYellow,
                        borderColor: c.border,
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'DATA ANALITIK KOSONG',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mulai catat pemasukan dan pengeluaran untuk melihat proyeksi, skor kesehatan, serta insight otomatis.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              HealthScoreCard(health: payload.healthScore),
              const SizedBox(height: 16),
              InsightsFeedSection(insights: payload.insights),
              const SizedBox(height: 16),
              CashflowProjectionCard(projection: payload.cashflowProjection),
              const SizedBox(height: 14),
              AnomalyListCard(section: payload.anomalies),
              const SizedBox(height: 14),
              LatteFactorCard(section: payload.smallExpenses),
              const SizedBox(height: 14),
              SubscriptionDetectorCard(section: payload.subscriptions),
            ],
          );
        },
      ),
    );
  }
}
