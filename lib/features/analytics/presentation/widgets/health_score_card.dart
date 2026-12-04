import 'package:flutter/material.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../data/analytics_overview_models.dart';

class HealthScoreCard extends StatelessWidget {
  const HealthScoreCard({super.key, required this.health});

  final HealthScoreEntity health;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final scoreColor = switch (health.totalScore) {
      >= 80 => c.tertiaryBlue,
      >= 65 => const Color(0xFF2A7F62),
      >= 45 => c.secondaryYellow,
      _ => c.primaryRed,
    };

    return BauhausCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Bauhaus geometric 0-100 Score Block
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: scoreColor,
                  border: Border.all(color: c.border, width: 3),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${health.totalScore}',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: scoreColor.computeLuminance() > 0.45
                            ? Colors.black
                            : Colors.white,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '/ 100',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scoreColor.computeLuminance() > 0.45
                            ? Colors.black
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SKOR KESEHATAN KEUANGAN',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      health.predicate.toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    BauhausBadge(
                      label:
                          'DANA DARURAT: ${health.emergencyFundMonths.toStringAsFixed(1)} BLN',
                      backgroundColor: c.surfaceContainer,
                      foregroundColor: c.ink,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4 Pillar Breakdown Bars (30/25/25/20)
          ...health.pillars.map((p) {
            final ratio =
                p.maxScore > 0 ? (p.score / p.maxScore).clamp(0.0, 1.0) : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${p.label.toUpperCase()} (${p.actualDisplay})',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.ink,
                          ),
                        ),
                      ),
                      Text(
                        '${p.score.toStringAsFixed(1)} / ${p.maxScore}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: c.surfaceContainer,
                      border: Border.all(color: c.border, width: 1.5),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: ratio,
                      child: Container(color: scoreColor),
                    ),
                  ),
                ],
              ),
            );
          }),

          if (health.factorsBoosting.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'FAKTOR PENAMBAH SKOR',
              style: theme.textTheme.labelSmall?.copyWith(
                color: c.tertiaryBlue,
              ),
            ),
            const SizedBox(height: 4),
            ...health.factorsBoosting.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('▲ $f', style: theme.textTheme.bodySmall),
                )),
          ],
          if (health.factorsDragging.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'FAKTOR PENURUN SKOR',
              style: theme.textTheme.labelSmall?.copyWith(
                color: c.primaryRed,
              ),
            ),
            const SizedBox(height: 4),
            ...health.factorsDragging.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('▼ $f', style: theme.textTheme.bodySmall),
                )),
          ],
        ],
      ),
    );
  }
}
