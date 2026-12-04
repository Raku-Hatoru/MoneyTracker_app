import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../data/analytics_overview_models.dart';
import '../../data/analytics_repository.dart';

class SubscriptionDetectorCard extends ConsumerWidget {
  const SubscriptionDetectorCard({super.key, required this.section});

  final SubscriptionsSectionEntity section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              Expanded(
                child: Text(
                  'DETEKSI LANGGANAN OTOMATIS (#15)',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
              ),
              BauhausBadge(
                label:
                    '${IdrFormatter.format(section.totalEstimatedMonthlyCost)}/BLN',
                backgroundColor: c.tertiaryBlue,
                foregroundColor: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Langganan aktif: ${IdrFormatter.format(section.activeMonthlyCost)}/bln',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          if (section.candidates.isEmpty)
            Text(
              section.message ??
                  'Tidak ada kandidat langganan baru yang terdeteksi.',
              style: theme.textTheme.bodySmall,
            )
          else
            ...section.candidates.map((cand) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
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
                              cand.title.toUpperCase(),
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                          BauhausBadge(
                            label: cand.interval.toUpperCase(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${IdrFormatter.format(cand.estimatedAmount)} • ${cand.occurrences}x muncul • Berikutnya: ${cand.nextExpectedDate}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: BauhausButton(
                              label: 'JADIKAN BERULANG',
                              variant: BauhausButtonVariant.tertiary,
                              onPressed: () => ref
                                  .read(analyticsOverviewControllerProvider
                                      .notifier)
                                  .confirmSubscription(cand),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BauhausButton(
                              label: 'ABAIKAN',
                              variant: BauhausButtonVariant.outline,
                              onPressed: () => ref
                                  .read(analyticsOverviewControllerProvider
                                      .notifier)
                                  .dismissSubscription(cand.signature),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
