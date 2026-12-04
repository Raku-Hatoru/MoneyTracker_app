import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../data/analytics_overview_models.dart';

class InsightsFeedSection extends StatelessWidget {
  const InsightsFeedSection({super.key, required this.insights});

  final List<InsightItemEntity> insights;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'INSIGHT OTOMATIS (${insights.length})',
              style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
            ),
            const BauhausBadge(label: 'RULE ENGINE'),
          ],
        ),
        const SizedBox(height: 8),
        if (insights.isEmpty)
          BauhausCard(
            showShadow: false,
            padding: const EdgeInsets.all(16),
            child: Text(
              'Belum cukup riwayat transaksi untuk menghasilkan insight otomatis.',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          ...insights.map((item) {
            final (stripeColor, badgeBg, badgeFg) =
                _styleForSeverity(item.severity, c);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BauhausCard(
                showShadow: false,
                borderWidth: 2,
                leftStripeColor: stripeColor,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.title.toUpperCase(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: c.ink,
                            ),
                          ),
                        ),
                        if (item.relatedMetric.isNotEmpty)
                          BauhausBadge(
                            label: item.relatedMetric,
                            backgroundColor: badgeBg,
                            foregroundColor: badgeFg,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  (Color, Color, Color) _styleForSeverity(String severity, BauhausColors c) {
    return switch (severity) {
      'critical' => (c.primaryRed, c.primaryRed, Colors.white),
      'warning' => (
          c.secondaryYellow,
          c.secondaryYellow,
          c.onSecondaryYellow,
        ),
      'positive' => (
          const Color(0xFF2A7F62),
          const Color(0xFF2A7F62),
          Colors.white,
        ),
      _ => (c.tertiaryBlue, c.tertiaryBlue, Colors.white),
    };
  }
}
