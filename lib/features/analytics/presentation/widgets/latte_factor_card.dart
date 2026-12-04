import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../data/analytics_overview_models.dart';

class LatteFactorCard extends StatelessWidget {
  const LatteFactorCard({super.key, required this.section});

  final SmallExpensesSectionEntity section;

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
              Expanded(
                child: Text(
                  'PENGELUARAN KECIL / LATTE FACTOR (#13)',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
              ),
              BauhausBadge(
                label: 'Q1 <= ${IdrFormatter.format(section.q1Threshold)}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (section.insufficientData || section.items.isEmpty)
            Text(
              section.message ??
                  'Belum ada pengeluaran kecil berulang di bawah ambang Q1.',
              style: theme.textTheme.bodySmall,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.secondaryYellow,
                      border: Border.all(color: c.border, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL 30 HARI',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.onSecondaryYellow,
                          ),
                        ),
                        Text(
                          IdrFormatter.format(section.monthlyGrandTotal),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: c.onSecondaryYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.primaryRed,
                      border: Border.all(color: c.border, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PROYEKSI / TAHUN',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          IdrFormatter.format(
                            section.annualProjectedGrandTotal,
                          ),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...section.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.label} (${item.frequency}x @ ${IdrFormatter.format(item.averageAmount)})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: c.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${IdrFormatter.format(item.monthlyTotal)}/bln',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.primaryRed,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
