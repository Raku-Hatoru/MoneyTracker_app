import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/bauhaus_colors.dart';
import '../../../core/theme/bauhaus_widgets.dart';
import '../../../core/utils/idr_formatter.dart';
import '../data/heatmap_models.dart';
import '../data/heatmap_repository.dart';

class CalendarHeatmapScreen extends ConsumerWidget {
  const CalendarHeatmapScreen({super.key});

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  static const _weekdayHeaders = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final period = ref.watch(heatmapPeriodProvider);
    final heatmapAsync = ref.watch(heatmapProvider);
    final selectedDate = ref.watch(selectedHeatmapDateProvider);
    final dayTxsAsync = ref.watch(dayTransactionsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(heatmapProvider),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Month Switcher
          BauhausCard(
            showShadow: false,
            borderWidth: 2.5,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left, color: c.ink),
                  onPressed: () => _shiftPeriod(ref, -1),
                ),
                Text(
                  'HEATMAP ${_months[period.month - 1]} ${period.year}',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                IconButton(
                  icon: Icon(Icons.chevron_right, color: c.ink),
                  onPressed: () => _shiftPeriod(ref, 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          heatmapAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => BauhausCard(child: Text('Gagal memuat: $err')),
            data: (data) {
              if (data == null) return const SizedBox.shrink();

              final leadingEmpty = data.firstWeekday - 1;
              final totalCells = leadingEmpty + data.days.length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Bauhaus Calendar Heatmap Grid
                  BauhausCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'INTENSITAS HARIAN',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: c.ink,
                              ),
                            ),
                            Text(
                              IdrFormatter.format(data.totalExpense),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: c.primaryRed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: _weekdayHeaders
                              .map((h) => Expanded(
                                    child: Center(
                                      child: Text(
                                        h,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(color: c.inkMuted),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 6),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: totalCells,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                          ),
                          itemBuilder: (context, idx) {
                            if (idx < leadingEmpty) {
                              return const SizedBox.shrink();
                            }
                            final day = data.days[idx - leadingEmpty];
                            final isSelected = selectedDate == day.date;
                            final cellColor = _intensityColor(day.intensity, c);
                            final textColor = day.intensity >= 3
                                ? Colors.white
                                : (day.intensity == 2
                                    ? c.onSecondaryYellow
                                    : c.ink);

                            return GestureDetector(
                              onTap: () {
                                ref
                                    .read(selectedHeatmapDateProvider.notifier)
                                    .state = day.date;
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cellColor,
                                  border: Border.all(
                                    color: isSelected ? c.primaryRed : c.border,
                                    width: isSelected ? 3 : 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${day.day}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: textColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'KETUK TANGGAL UNTUK DETAIL',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: c.inkMuted,
                              ),
                            ),
                            Row(
                              children: List.generate(5, (lvl) {
                                return Container(
                                  width: 14,
                                  height: 14,
                                  margin: const EdgeInsets.only(left: 3),
                                  decoration: BoxDecoration(
                                    color: _intensityColor(lvl, c),
                                    border: Border.all(
                                      color: c.border,
                                      width: 1,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Selected Day Drill-down
                  if (selectedDate != null) ...[
                    const SizedBox(height: 12),
                    BauhausCard(
                      showShadow: false,
                      leftStripeColor: c.secondaryYellow,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'PENGELUARAN TANGGAL $selectedDate',
                                style: theme.textTheme.labelMedium,
                              ),
                              InkWell(
                                onTap: () => ref
                                    .read(selectedHeatmapDateProvider.notifier)
                                    .state = null,
                                child: Icon(Icons.close, size: 18, color: c.ink),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          dayTxsAsync.when(
                            loading: () => const LinearProgressIndicator(),
                            error: (e, _) => Text('Gagal memuat: $e'),
                            data: (txs) {
                              if (txs.isEmpty) {
                                return Text(
                                  'Tidak ada pengeluaran pada tanggal ini.',
                                  style: theme.textTheme.bodySmall,
                                );
                              }
                              return Column(
                                children: txs
                                    .map((tx) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 4),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${tx.category?.name ?? "-"} ${tx.note != null ? "• ${tx.note}" : ""}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                ),
                                              ),
                                              Text(
                                                IdrFormatter.format(tx.amount),
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: c.primaryRed,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ))
                                    .toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // 2. Weekday Pattern Bar Chart (Mon-Sun)
                  _WeekdayBarCard(
                    patterns: data.weekdayPatterns,
                    highestDay: data.highestSpendDay,
                  ),
                  const SizedBox(height: 14),

                  // 3. Weekend vs Weekday Comparison
                  Row(
                    children: [
                      Expanded(
                        child: BauhausCard(
                          showShadow: false,
                          leftStripeColor: c.tertiaryBlue,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RATA2 HARI KERJA',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                IdrFormatter.format(data.weekdayAvg),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              Text('Sen – Jum', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BauhausCard(
                          showShadow: false,
                          leftStripeColor: c.primaryRed,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RATA2 AKHIR PEKAN',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                IdrFormatter.format(data.weekendAvg),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              Text('Sab – Min', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4. Month Phase Breakdown (Awal / Tengah / Akhir)
                  BauhausCard(
                    showShadow: false,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'POLA FASE TANGGAL BULAN',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PhaseRow(
                          phase: data.earlyPhase,
                          color: c.secondaryYellow,
                        ),
                        const SizedBox(height: 8),
                        _PhaseRow(
                          phase: data.midPhase,
                          color: c.tertiaryBlue,
                        ),
                        const SizedBox(height: 8),
                        _PhaseRow(
                          phase: data.latePhase,
                          color: c.primaryRed,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _shiftPeriod(WidgetRef ref, int deltaMonths) {
    final p = ref.read(heatmapPeriodProvider);
    final dt = DateTime(p.year, p.month + deltaMonths);
    ref.read(selectedHeatmapDateProvider.notifier).state = null;
    ref.read(heatmapPeriodProvider.notifier).state =
        (month: dt.month, year: dt.year);
  }

  Color _intensityColor(int intensity, BauhausColors c) {
    return switch (intensity) {
      1 => c.focusHighlight,
      2 => c.secondaryYellow,
      3 => c.tertiaryBlue,
      4 => c.primaryRed,
      _ => c.surfaceContainer,
    };
  }
}

class _WeekdayBarCard extends StatelessWidget {
  const _WeekdayBarCard({
    required this.patterns,
    this.highestDay,
  });

  final List<WeekdayPatternEntity> patterns;
  final WeekdayPatternEntity? highestDay;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    var maxY = 50000.0;
    for (final p in patterns) {
      if (p.averageAmount > maxY) maxY = p.averageAmount.toDouble();
    }

    return BauhausCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RATA-RATA PER HARI',
                style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
              ),
              if (highestDay != null)
                BauhausBadge(
                  label: 'TERBOROS: ${highestDay!.label.toUpperCase()}',
                  backgroundColor: c.primaryRed,
                  foregroundColor: Colors.white,
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 155,
            child: BarChart(
              BarChartData(
                maxY: maxY * 1.18,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: c.border, width: 2),
                    left: BorderSide(color: c.border, width: 2),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= patterns.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            patterns[idx].label.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9,
                              color: c.ink,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(patterns.length, (i) {
                  final p = patterns[i];
                  final isHighest = highestDay?.dayOfWeek == p.dayOfWeek;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: p.averageAmount.toDouble(),
                        color: isHighest ? c.primaryRed : c.tertiaryBlue,
                        width: 18,
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: c.border, width: 1.5),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.phase, required this.color});

  final MonthPhaseEntity phase;
  final Color color;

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
            Text(phase.label.toUpperCase(), style: theme.textTheme.labelSmall),
            Text(
              '${IdrFormatter.format(phase.totalAmount)} (${phase.percentage.toStringAsFixed(0)}%)',
              style: theme.textTheme.labelSmall,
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
            widthFactor: (phase.percentage / 100).clamp(0.0, 1.0),
            child: Container(color: color),
          ),
        ),
      ],
    );
  }
}
