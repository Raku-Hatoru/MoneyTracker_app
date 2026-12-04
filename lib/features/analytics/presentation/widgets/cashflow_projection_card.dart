import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../data/analytics_overview_models.dart';

class CashflowProjectionCard extends StatelessWidget {
  const CashflowProjectionCard({super.key, required this.projection});

  final CashflowProjectionEntity projection;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    final (statusLabel, statusBg, statusFg) = switch (projection.status) {
      'deficit' => ('DEFISIT', c.primaryRed, Colors.white),
      'tight' => ('MENIPIS', c.secondaryYellow, c.onSecondaryYellow),
      _ => ('SURPLUS', c.tertiaryBlue, Colors.white),
    };

    return BauhausCard(
      leftStripeColor: statusBg,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROYEKSI AKHIR BULAN (#11)',
                style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
              ),
              BauhausBadge(
                label: statusLabel,
                backgroundColor: statusBg,
                foregroundColor: statusFg,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            IdrFormatter.format(projection.projectedEndBalance),
            style: theme.textTheme.displayLarge?.copyWith(color: c.ink),
          ),
          const SizedBox(height: 4),
          Text(
            projection.message,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          _BreakdownRow(
            label: 'Saldo Aktual (Bank + Tunai)',
            value: IdrFormatter.format(projection.currentBalance),
          ),
          _BreakdownRow(
            label: 'Sisa Pemasukan Berulang',
            value: IdrFormatter.format(
              projection.expectedRemainingIncome,
              showPlusSign: true,
            ),
          ),
          _BreakdownRow(
            label: 'Sisa Tagihan Berulang',
            value: '-${IdrFormatter.format(projection.expectedRemainingRecurringExpense)}',
          ),
          _BreakdownRow(
            label:
                'Estimasi Variabel (${projection.remainingDays} hari × ${IdrFormatter.format(projection.dailyVariableAvg)})',
            value: '-${IdrFormatter.format(projection.estimatedVariableExpense)}',
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
