import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../data/analytics_overview_models.dart';

class AnomalyListCard extends StatelessWidget {
  const AnomalyListCard({super.key, required this.section});

  final AnomaliesSectionEntity section;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    return BauhausCard(
      showShadow: false,
      borderWidth: 2.5,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DETEKSI ANOMALI Z-SCORE (#12)',
                style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
              ),
              BauhausBadge(
                label: '${section.anomalies.length} TEMUAN',
                backgroundColor: section.anomalies.isNotEmpty
                    ? c.primaryRed
                    : c.surfaceContainer,
                foregroundColor:
                    section.anomalies.isNotEmpty ? Colors.white : c.ink,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (section.anomalies.isEmpty)
            Text(
              section.message ??
                  'Belum ada anomali pengeluaran (> mean + 2 SD).',
              style: theme.textTheme.bodySmall,
            )
          else
            ...section.anomalies.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.surfaceContainer,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.categoryName.toUpperCase()} • ${item.note ?? item.transactionDate}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          BauhausBadge(
                            label: 'Z=${item.zScore.toStringAsFixed(2)}',
                            backgroundColor: c.primaryRed,
                            foregroundColor: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${IdrFormatter.format(item.amount)} (+${item.percentAboveMean.toStringAsFixed(0)}% di atas rata-rata ${IdrFormatter.format(item.categoryMean)})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
